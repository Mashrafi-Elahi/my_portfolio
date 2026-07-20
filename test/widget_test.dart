import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mashrafi_editorial_portfolio/contact_form_service.dart';
import 'package:mashrafi_editorial_portfolio/portfolio_app.dart';
import 'package:mashrafi_editorial_portfolio/portfolio_data.dart';

void main() {
  test('project template keeps deployment and image fields optional', () {
    final PortfolioProject project = projectPreview(
      number: 'T01',
      title: 'Preview-only build',
      description: 'A local project without a deployment.',
      stack: <String>['Flutter'],
      year: 'WIP',
      status: 'Updating',
    );

    expect(project.imagePath, isNull);
    expect(project.liveUrl, isNull);
    expect(project.repoUrl, isNull);
    expect(project.hasLinks, isFalse);
    final Uri modes = Uri.parse(
      'https://portfolio.test/?theme=midnight&view=glass',
    );
    expect(initialVisualMode(modes), VisualMode.midnight);
    expect(initialGlassEnabled(modes), isTrue);
    final Uri paperGlass = Uri.parse(
      'https://portfolio.test/?theme=paper&view=glass',
    );
    expect(initialVisualMode(paperGlass), VisualMode.paper);
    expect(initialGlassEnabled(paperGlass), isTrue);
    expect(
      initialVisualMode(Uri.parse('https://portfolio.test/?mode=glass')),
      VisualMode.midnight,
    );
    expect(
      initialVisualMode(Uri.parse('https://portfolio.test/?mode=paper')),
      VisualMode.paper,
    );

    final PortfolioPalette glassOverPaper = PortfolioPalette.forMode(
      VisualMode.paper,
      glassEnabled: true,
    );
    expect(glassOverPaper.background, const Color(0xFFE8D9BF));
    expect(glassOverPaper.isDark, isFalse);
    expect(glassOverPaper.isGlass, isTrue);

    expect(
      PortfolioData.projects.map((PortfolioProject item) => item.title),
      isNot(contains('CVHere')),
    );
    expect(PortfolioData.identityLines.join(' '), isNot(contains('Xerzen')));
    expect(PortfolioData.cvUrl, 'https://github.com/Mashrafi-Elahi');
    expect(
      PortfolioData.experience
          .map((Map<String, String> item) => item.values.join(' '))
          .join(' '),
      isNot(contains('Xerzen')),
    );
    expect(PortfolioData.currentSignals.length, 4);
    expect(PortfolioData.currentSignals.first.title, 'CVHere');
    expect(PortfolioData.currentSignals.first.kind, 'BUILD / PRODUCT');
    expect(
      PortfolioData.currentSignals.first.url,
      'https://github.com/Mashrafi-Elahi/cvhere',
    );
    final PortfolioSignal cvSignal = PortfolioData.currentSignals.firstWhere(
      (PortfolioSignal signal) => signal.title == 'See CV',
    );
    expect(cvSignal.kind, 'PROFILE / RESUME');
    expect(cvSignal.actionLabel, 'VIEW CV');
    expect(cvSignal.url, 'https://github.com/Mashrafi-Elahi');
    final String currentSignalCopy = PortfolioData.currentSignals
        .map(
          (PortfolioSignal signal) =>
              '${signal.title} ${signal.summary} ${signal.period}',
        )
        .join(' ');
    expect(currentSignalCopy, isNot(contains('GPN CTF')));
    expect(currentSignalCopy, isNot(contains('2027')));
    expect(
      PortfolioData.currentSignals
          .map((PortfolioSignal signal) => signal.kind)
          .join(' '),
      isNot(contains('BLOG')),
    );
  });

  test(
    'contact forwarding sends visitor fields without a recipient address',
    () async {
      late http.Request captured;
      final MockClient client = MockClient((http.Request request) async {
        captured = request;
        return http.Response(
          jsonEncode(<String, Object>{
            'success': true,
            'message': 'Email sent successfully!',
          }),
          200,
        );
      });
      final ContactFormService service = ContactFormService(
        client: client,
        accessKey: 'public-form-key',
        endpoint: 'https://forms.test/submit',
      );

      final ContactFormResult result = await service.send(
        senderEmail: 'visitor@example.com',
        topic: 'Flutter collaboration',
        details: 'I would like to discuss a product collaboration next week.',
      );
      final Map<String, dynamic> body =
          jsonDecode(captured.body) as Map<String, dynamic>;

      expect(result.sent, isTrue);
      expect(captured.url, Uri.parse('https://forms.test/submit'));
      expect(body['access_key'], 'public-form-key');
      expect(body['email'], 'visitor@example.com');
      expect(body['subject'], '[Portfolio] Flutter collaboration');
      expect(body['message'], contains('product collaboration'));
      expect(body, isNot(contains('recipient_email')));
      service.close();
    },
  );

  testWidgets(
    'Glass gates a site-wide organic Cyber ripple over Paper or Night',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MashrafiPortfolioApp());
      await tester.pumpAndSettle(const Duration(milliseconds: 1200));

      double rippleTarget([String region = 'hero']) {
        final TweenAnimationBuilder<double> reveal =
            tester.widget<TweenAnimationBuilder<double>>(
          find.byKey(
            Key('cyber-ripple-progress-$region'),
            skipOffstage: false,
          ),
        );
        return reveal.tween.end ?? -1;
      }

      Offset ripplePosition([String region = 'hero']) {
        final TweenAnimationBuilder<Offset> position =
            tester.widget<TweenAnimationBuilder<Offset>>(
          find.byKey(
            Key('cyber-ripple-position-$region'),
            skipOffstage: false,
          ),
        );
        return position.tween.end ?? Offset.zero;
      }

      expect(find.text('MASHRAFI\nELAHI'), findsWidgets);
      expect(find.byKey(const Key('identity-scramble')), findsOneWidget);
      expect(find.byKey(const Key('view-cv-button')), findsOneWidget);
      expect(find.byKey(const Key('cyber-ambient-painter')), findsOneWidget);
      expect(find.byKey(const Key('portrait-base-casual')), findsOneWidget);
      expect(find.byKey(const Key('portrait-cyber-formal')), findsNothing);
      expect(
        find.byKey(const Key('portrait-cyber-formal'), skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byKey(const Key('portrait-mode-switch')), findsNothing);
      expect(find.textContaining('DRAG / REVEAL'), findsNothing);
      expect(rippleTarget(), 0);
      expect(rippleTarget('header'), 0);
      expect(
        tester
            .widget<SizedBox>(find.byKey(const Key('hero-name-gap-base')))
            .height,
        34,
      );
      expect(
        tester
            .widget<SizedBox>(
              find.byKey(const Key('hero-name-gap-cyber'), skipOffstage: false),
            )
            .height,
        34,
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('hero-actions-base'))),
        tester.getTopLeft(
          find.byKey(const Key('hero-actions-cyber'), skipOffstage: false),
        ),
      );

      await tester.tap(find.byKey(const Key('glass-toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('portrait-base-casual')), findsOneWidget);
      expect(find.byKey(const Key('portrait-cyber-formal')), findsOneWidget);
      expect(rippleTarget(), 0);
      expect(find.byKey(const Key('terminal-dialog')), findsNothing);
      final BuildContext paperGlassContext = tester.element(
        find.byKey(const Key('sitewide-cyber-tracker')),
      );
      final PortfolioPalette paperGlassPalette = Theme.of(
        paperGlassContext,
      ).extension<PortfolioPalette>()!;
      expect(paperGlassPalette.isGlass, isTrue);
      expect(paperGlassPalette.isDark, isFalse);
      expect(paperGlassPalette.background, const Color(0xFFE8D9BF));

      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: const Offset(720, 500));
      await tester.pumpAndSettle();
      expect(rippleTarget(), 1);
      expect(rippleTarget('header'), 1);
      expect(find.byKey(const Key('portrait-base-casual')), findsOneWidget);
      expect(find.byKey(const Key('portrait-cyber-formal')), findsOneWidget);
      expect(find.byKey(const Key('terminal-dialog')), findsNothing);
      final Offset firstPosition = ripplePosition();
      await mouse.moveTo(const Offset(900, 610));
      await tester.pump(const Duration(milliseconds: 120));
      expect(ripplePosition(), isNot(firstPosition));
      final PortfolioPalette cyberPalette = Theme.of(
        tester.element(find.byKey(const Key('portrait-cyber-formal'))),
      ).extension<PortfolioPalette>()!;
      expect(cyberPalette.background, const Color(0xFF02060A));
      expect(cyberPalette.ink, const Color(0xFF4EFF96));
      expect(cyberPalette.accent, const Color(0xFFFFEA00));
      expect(cyberPalette.secondary, const Color(0xFFFF10F0));

      final Finder mainScrollable = find.byType(Scrollable).first;
      final Finder capabilitiesRipple = find.byKey(
        const Key('cyber-ripple-progress-capabilities'),
        skipOffstage: false,
      );
      for (int index = 0;
          index < 8 && capabilitiesRipple.evaluate().isEmpty;
          index++) {
        await tester.drag(mainScrollable, const Offset(0, -700));
        await tester.pumpAndSettle();
      }
      expect(capabilitiesRipple, findsOneWidget);
      await mouse.moveTo(const Offset(720, 520));
      await tester.pumpAndSettle();
      expect(rippleTarget('capabilities'), 1);

      await mouse.moveTo(const Offset(-20, -20));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('portrait-base-casual')), findsOneWidget);
      expect(rippleTarget(), 0);
      expect(rippleTarget('capabilities'), 0);
      expect(find.byKey(const Key('terminal-dialog')), findsNothing);
      await mouse.removePointer();

      tester.state<ScrollableState>(mainScrollable).position.jumpTo(0);
      await tester.pumpAndSettle();
      final TestGesture touch = await tester.createGesture(
        kind: PointerDeviceKind.touch,
      );
      await touch.down(const Offset(720, 500));
      await tester.pumpAndSettle();
      expect(rippleTarget(), 1);
      expect(find.byKey(const Key('terminal-dialog')), findsNothing);
      await touch.moveTo(const Offset(820, 560));
      await tester.pump(const Duration(milliseconds: 120));
      expect(ripplePosition(), isNot(firstPosition));
      await touch.up();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('portrait-base-casual')), findsOneWidget);
      expect(rippleTarget(), 0);

      await tester.tap(find.byKey(const Key('mode-midnight')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('portrait-base-casual')), findsOneWidget);
      final PortfolioPalette nightGlassPalette = Theme.of(
        tester.element(find.byKey(const Key('sitewide-cyber-tracker'))),
      ).extension<PortfolioPalette>()!;
      expect(nightGlassPalette.isGlass, isTrue);
      expect(nightGlassPalette.isDark, isTrue);
      expect(nightGlassPalette.background, const Color(0xFF080B0B));

      await tester.tap(find.byKey(const Key('terminal-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('terminal-dialog')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('terminal-input')), 'help');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.textContaining('projects   jump'), findsOneWidget);

      await tester.tap(find.byTooltip('Close terminal'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('glass-toggle')));
      await tester.pumpAndSettle();
      final PortfolioPalette nightWithoutGlass = Theme.of(
        tester.element(find.byKey(const Key('sitewide-cyber-tracker'))),
      ).extension<PortfolioPalette>()!;
      expect(nightWithoutGlass.isGlass, isFalse);
      expect(nightWithoutGlass.isDark, isTrue);
      expect(nightWithoutGlass.background, const Color(0xFF080B0B));

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('real tool SVGs render and NSI stays inside the team card', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1200));

    await tester.scrollUntilVisible(
      find.byKey(const Key('tool-icon-react')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tool-icon-react')), findsOneWidget);
    expect(find.byKey(const Key('tool-icon-vscode')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('nsi-team-link')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final Finder nsiLogo = find.byWidgetPredicate(
      (Widget widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/nsi_team_logo.png',
    );
    expect(nsiLogo, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('nsi-team-link')),
        matching: nsiLogo,
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('capabilities are prominent and Current signals moves sideways', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1200));

    await tester.scrollUntilVisible(
      find.text('WHAT I BRING / 03'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final Text capabilityLabel = tester.widget<Text>(
      find.text('WHAT I BRING / 03'),
    );
    final Text capabilityTitle = tester.widget<Text>(
      find.text('Product engineering'),
    );
    expect(capabilityLabel.style?.fontSize, 12);
    expect(capabilityTitle.style?.fontSize, 30);

    final Finder nextButton = find.byKey(const Key('signals-next'));
    await tester.scrollUntilVisible(
      nextButton,
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(nextButton);
    await tester.pumpAndSettle();
    expect(find.text('What is moving now.'), findsOneWidget);
    expect(find.text('CVHere'), findsOneWidget);
    expect(find.text('See CV'), findsOneWidget);
    expect(find.text('CSE Undergraduate at BUP'), findsWidgets);
    expect(find.textContaining('2027'), findsNothing);
    expect(find.text('CityCascade AI'), findsWidgets);

    final Finder rail = find.byKey(const Key('current-signals-rail'));
    final ScrollableState railState = tester.state<ScrollableState>(
      find.descendant(of: rail, matching: find.byType(Scrollable)),
    );
    final double before = railState.position.pixels;
    await tester.tap(nextButton);
    await tester.pumpAndSettle();
    expect(railState.position.pixels, greaterThan(before));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('project previews expose only the links each project owns', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1200));

    Future<void> openProject(String number) async {
      final Finder trigger = find.byKey(Key('project-open-$number'));
      await tester.scrollUntilVisible(
        trigger,
        420,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(trigger);
      await tester.pumpAndSettle();
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('project-preview-dialog')), findsOneWidget);
    }

    Future<void> closeProject() async {
      await tester.tap(find.byTooltip('Close project preview'));
      await tester.pumpAndSettle();
    }

    await openProject('01');
    expect(find.text('OPEN CASE STUDY'), findsOneWidget);
    expect(find.byKey(const Key('project-repo-01')), findsOneWidget);
    await closeProject();

    await openProject('02');
    expect(find.byKey(const Key('project-live-02')), findsOneWidget);
    expect(find.byKey(const Key('project-repo-02')), findsOneWidget);
    await closeProject();

    expect(find.byKey(const Key('project-open-03')), findsNothing);
    expect(find.text('CVHere'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Mail me collects visitor email, topic, and details privately', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1200));

    final Finder mailButton = find.byKey(const Key('mail-me-button'));
    await tester.scrollUntilVisible(
      mailButton,
      700,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(mailButton);
    await tester.pumpAndSettle();
    await tester.tap(mailButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contact-form-dialog')), findsOneWidget);
    expect(find.byKey(const Key('contact-email')), findsOneWidget);
    expect(find.byKey(const Key('contact-topic')), findsOneWidget);
    expect(find.byKey(const Key('contact-details')), findsOneWidget);
    expect(
      find.textContaining('recipient address is never shown'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('contact-email')),
      'visitor@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('contact-topic')),
      'Portfolio collaboration',
    );
    await tester.enterText(
      find.byKey(const Key('contact-details')),
      'I would like to discuss a useful Flutter product collaboration.',
    );
    await tester.tap(find.byKey(const Key('contact-submit')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('private inbox is not connected yet'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('mobile hero renders without layout overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('MASHRAFI\nELAHI'), findsWidgets);
    expect(find.byTooltip('Open navigation'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    expect(find.text('CV'), findsOneWidget);
    await tester.tap(find.text('CV'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('glass-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('portrait-base-casual')), findsOneWidget);
    await tester.tapAt(const Offset(12, 12));
    await tester.pumpAndSettle();

    final TestGesture touch = await tester.createGesture(
      kind: PointerDeviceKind.touch,
    );
    await touch.down(const Offset(195, 500));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TweenAnimationBuilder<double>>(
            find.byKey(const Key('cyber-ripple-progress-hero')),
          )
          .tween
          .end,
      1,
    );
    expect(find.byKey(const Key('terminal-dialog')), findsNothing);
    await touch.moveTo(const Offset(240, 560));
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      tester
          .widget<TweenAnimationBuilder<Offset>>(
            find.byKey(const Key('cyber-ripple-position-hero')),
          )
          .tween
          .end,
      isNot(Offset.zero),
    );
    await touch.up();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TweenAnimationBuilder<double>>(
            find.byKey(const Key('cyber-ripple-progress-hero')),
          )
          .tween
          .end,
      0,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tablet hero keeps the portrait beside aligned Cyber actions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(861, 870);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 1200));

    expect(find.byKey(const Key('hero-layout-base-row')), findsOneWidget);
    expect(
      find.byKey(const Key('hero-layout-cyber-row'), skipOffstage: false),
      findsOneWidget,
    );

    final Offset baseActions =
        tester.getTopLeft(find.byKey(const Key('hero-actions-base')));
    final Offset cyberActions = tester.getTopLeft(
      find.byKey(const Key('hero-actions-cyber'), skipOffstage: false),
    );
    final Offset casualPortrait =
        tester.getTopLeft(find.byKey(const Key('portrait-base-casual')));
    final Offset formalPortrait = tester.getTopLeft(
      find.byKey(const Key('portrait-cyber-formal'), skipOffstage: false),
    );

    expect(cyberActions.dy, baseActions.dy);
    expect(casualPortrait.dx, greaterThan(baseActions.dx));
    expect(formalPortrait.dx, lessThan(casualPortrait.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion makes lower-page entrances immediate', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pump();
    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -1200),
    );
    await tester.pumpAndSettle();

    final TweenAnimationBuilder<double> entrance =
        tester.widget<TweenAnimationBuilder<double>>(
      // The base and Cyber reveal layers share this keyed animation.
      // The first match is the interactive Paper/Night layer.
      find.byKey(const Key('fade-slide-animation-0')).first,
    );
    expect(entrance.duration, Duration.zero);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark contact footer stays compact on phone and desktop', (
    WidgetTester tester,
  ) async {
    for (final Size size in <Size>[
      const Size(390, 844),
      const Size(1440, 1000),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(const MashrafiPortfolioApp());
      await tester.pump(const Duration(milliseconds: 1200));
      final Finder footer = find.byKey(const Key('portfolio-footer'));
      await tester.scrollUntilVisible(
        footer,
        700,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(footer);
      await tester.pumpAndSettle();

      expect(footer, findsOneWidget);
      expect(find.text('© 2026 MASHRAFI ELAHI'), findsOneWidget);
      expect(find.textContaining('DHAKA / UTC+6'), findsOneWidget);
      expect(find.textContaining('NO PAID SERVICES'), findsNothing);
      expect(
        tester.takeException(),
        isNull,
        reason: 'Footer overflowed at ${size.width.toInt()}px',
      );

      await tester.pumpWidget(const SizedBox.shrink());
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
