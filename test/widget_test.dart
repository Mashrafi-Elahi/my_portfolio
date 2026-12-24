import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mashrafi_editorial_portfolio/contact_form_service.dart';
import 'package:mashrafi_editorial_portfolio/portfolio_app.dart';
import 'package:mashrafi_editorial_portfolio/portfolio_data.dart';
import 'package:mashrafi_editorial_portfolio/ui/about_page.dart';
import 'package:mashrafi_editorial_portfolio/ui/agents.dart';
import 'package:mashrafi_editorial_portfolio/ui/binary_portrait.dart';
import 'package:mashrafi_editorial_portfolio/ui/common.dart';
import 'package:mashrafi_editorial_portfolio/ui/contact_dialog.dart';
import 'package:mashrafi_editorial_portfolio/ui/portrait_grid.dart';
import 'package:mashrafi_editorial_portfolio/ui/tokens.dart' show buildTheme;

Future<void> pumpAt(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const MashrafiPortfolioApp());
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

Future<void> scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    500,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('page-scroll')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  test('project template keeps links, stages and image optional', () {
    final PortfolioProject project = projectPreview(
      number: 'T01',
      title: 'Preview-only build',
      description: 'A local project without a deployment.',
      stack: <String>['Flutter'],
      year: '2026',
      status: 'In development',
      group: ProjectGroup.own,
    );
    expect(project.imagePath, isNull);
    expect(project.hasLinks, isFalse);
    expect(project.points, isEmpty);
  });

  test('registry matches the CV and never links private repos', () {
    final Map<String, PortfolioProject> byTitle = <String, PortfolioProject>{
      for (final PortfolioProject p in PortfolioData.projects) p.title: p,
    };
    expect(byTitle['CoTwin']!.repoUrl, isNull);
    expect(byTitle['GovUI: myGov redesign']!.repoUrl, isNull);
    expect(byTitle['GovUI: myGov redesign']!.note, contains('not an official'));
    final PortfolioProject featured = PortfolioData.latestProject;
    expect(featured.title, 'DoctorDesk Mobile');
    expect(featured.repoUrl, endsWith('/doctordesk_mobile'));
    expect(featured.roles.map((RoleShot r) => r.role),
        <String>['Patient', 'Doctor', 'Desk operator', 'Admin']);
    for (final RoleShot r in featured.roles) {
      expect(File(r.imagePath).existsSync(), isTrue, reason: r.imagePath);
    }
    for (final ProjectGroup g in ProjectGroup.values) {
      expect(PortfolioData.projects.any((PortfolioProject p) => p.group == g),
          isTrue,
          reason: g.label);
    }
    expect(byTitle['DoctorDesk Web']!.repoUrl, isNull);
    expect(byTitle['CityCascade AI']!.liveUrl, isNull);

    final Set<String> numbers =
        PortfolioData.projects.map((PortfolioProject p) => p.number).toSet();
    expect(numbers.length, PortfolioData.projects.length);

    for (final PortfolioProject p in PortfolioData.projects) {
      expect(p.points, isNotEmpty, reason: p.title);
      for (final String? url in <String?>[p.liveUrl, p.repoUrl]) {
        if (url != null) expect(url, startsWith('https://'), reason: p.title);
      }
    }
    expect(PortfolioData.experience.single.org, contains('Kloud'));
    expect(PortfolioData.cvUrl, 'cv/Mashrafi-Elahi-CV.pdf');
    for (final PortfolioProject p in PortfolioData.projects) {
      if (p.imagePath != null) {
        expect(File(p.imagePath!).existsSync(), isTrue, reason: p.imagePath);
      }
      expect(p.imagePath != null || p.sample != null, isTrue, reason: p.title);
    }
  });

  test('theme query pins light or dark, otherwise follows the system', () {
    expect(initialThemeMode(Uri.parse('https://x.test/?theme=dark')),
        ThemeMode.dark);
    expect(initialThemeMode(Uri.parse('https://x.test/?theme=paper')),
        ThemeMode.light);
    expect(initialThemeMode(Uri.parse('https://x.test/')), ThemeMode.system);
  });

  test('contact forwarding sends visitor fields without a recipient address',
      () async {
    late http.Request captured;
    final MockClient client = MockClient((http.Request request) async {
      captured = request;
      return http.Response(
        jsonEncode(<String, Object>{'success': true, 'message': 'ok'}),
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
    expect(body['email'], 'visitor@example.com');
    expect(body['subject'], '[Portfolio] Flutter collaboration');
    expect(body, isNot(contains('recipient_email')));
    service.close();
  });

  test('a message without a reply address leaves the field out', () async {
    late Map<String, dynamic> body;
    final ContactFormService service = ContactFormService(
      client: MockClient((http.Request request) async {
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response('{"success": true}', 200);
      }),
      accessKey: 'public-form-key',
    );
    final ContactFormResult result =
        await service.send(senderEmail: ' ', topic: 'Hello', details: 'Hi');
    expect(result.sent, isTrue);
    expect(body, isNot(contains('email')));
    service.close();
  });

  test('the page source never shows an email address', () {
    final RegExp address = RegExp(r'[\w.]+@gmail\.com');
    for (final String path in <String>[
      'lib/portfolio_data.dart',
      'lib/ui/contact_dialog.dart',
      'lib/ui/sections.dart',
      'web/index.html',
    ]) {
      expect(File(path).readAsStringSync(), isNot(matches(address)),
          reason: path);
    }
  });

  test('portrait grid is a full rectangle of levels', () {
    expect(portraitGrid, hasLength(74));
    for (final String row in portraitGrid) {
      expect(row, matches(RegExp(r'^[ 1-9]{108}$')));
    }
  });

  test('link preview tags point at a card LinkedIn accepts', () {
    final String html = File('web/index.html').readAsStringSync();
    for (final String tag in <String>['title', 'description', 'image', 'url']) {
      expect(html, contains('property="og:$tag"'));
    }
    final List<int> png = File('web/social-card.png').readAsBytesSync();
    int size(int at) =>
        png.sublist(at, at + 4).fold(0, (int n, int b) => n << 8 | b);
    expect(size(16), 1200);
    expect(size(20), 627);
    expect(png.length, lessThan(5 * 1024 * 1024));
  });

  testWidgets('one header icon stops the agents and plays them again',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 2300));
    expect(find.byKey(const Key('agent-cursor-coder')), findsOneWidget);
    expect(find.byTooltip('Stop the agents'), findsOneWidget);
    await tester.tap(find.byKey(const Key('agents-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('agent-cursor-coder')), findsNothing);
    expect(find.byTooltip('Watch the agents build again'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('portfolio-footer')));
    expect(find.byIcon(Icons.play_circle_outline_rounded), findsOneWidget);
    await tester.tap(find.byKey(const Key('agents-toggle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byTooltip('Stop the agents'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('blocks are built when they scroll into view', (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    await tester.scrollUntilVisible(
      find.byKey(const Key('ai-projects')),
      400,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('AI did all of it'), findsOneWidget);
    expect(find.text('This portfolio'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion shows the finished hero at once', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const MashrafiPortfolioApp());
    expect(find.text('Mashrafi'), findsOneWidget);
    expect(find.byKey(const Key('view-cv-button')), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  for (final Size size in <Size>[
    const Size(1440, 1000),
    const Size(360, 780)
  ]) {
    testWidgets('security opens as its own page at ${size.width}px',
        (tester) async {
      await pumpAt(tester, size);
      final Finder open = find.byKey(const Key('open-security'));
      await scrollTo(tester, open);
      await tester.ensureVisible(open);
      await tester.pumpAndSettle();
      await tester.tap(open);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('security-page')), findsOneWidget);
      if (size.width >= 980) {
        expect(find.byKey(const Key('binary-portrait')), findsOneWidget);
      }
      await tester.dragUntilVisible(
        find.byKey(const Key('security-contact')),
        find.byKey(const Key('security-scroll')),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Insecure data storage'), findsOneWidget);
      await tester.tap(find.byKey(const Key('security-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('security-page')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('hero photo shows only with room beside it, ${size.width}px',
        (tester) async {
      await pumpAt(tester, size);
      expect(
        find.descendant(
          of: find.byKey(const Key('hero')),
          matching: find.byType(BinaryPortrait),
        ),
        size.width >= 980 ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('featured project comes first and its shots enlarge',
      (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    await scrollTo(tester, find.byKey(const Key('featured-repo')));
    await scrollTo(tester, find.byKey(const Key('featured-shot-0')));
    await tester.tap(find.byKey(const Key('featured-shot-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('project-shot-dialog')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final Size size in <Size>[
    const Size(1440, 1000),
    const Size(390, 844)
  ]) {
    testWidgets('no block stays hidden after scrolling, ${size.width}px',
        (tester) async {
      await pumpAt(tester, size);
      final ScrollableState page = tester.state<ScrollableState>(find
          .descendant(
            of: find.byKey(const Key('page-scroll')),
            matching: find.byType(Scrollable),
          )
          .first);
      while (page.position.pixels < page.position.maxScrollExtent) {
        page.position.jumpTo((page.position.pixels + 500)
            .clamp(0, page.position.maxScrollExtent));
        await tester.pumpAndSettle(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      final Iterable<Opacity> blocks = tester.widgetList<Opacity>(
        find.descendant(
          of: find.byType(AgentBuilt),
          matching: find.byType(Opacity),
        ),
      );
      expect(blocks.length, greaterThan(14));
      expect(blocks.where((Opacity o) => o.opacity < 1), isEmpty);
      expect(find.byTooltip('Watch the agents build again'), findsOneWidget);
    });
  }

  testWidgets('project cards expand with only real links', (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    Future<void> toggle(String number) async {
      final Finder card = find.byKey(Key('project-open-$number'));
      await scrollTo(tester, card);
      await tester.tap(card);
      await tester.pumpAndSettle();
    }

    await toggle('02');
    expect(find.byKey(const Key('project-live-02')), findsOneWidget);
    expect(find.byKey(const Key('project-repo-02')), findsOneWidget);
    await toggle('02');
    expect(find.byKey(const Key('project-log-02')), findsNothing);

    await toggle('03');
    expect(find.byKey(const Key('project-repo-03')), findsNothing);
    expect(find.byKey(const Key('project-live-03')), findsNothing);

    expect(find.byKey(const Key('project-open-07')), findsNothing);
    for (final String group in <String>['hackathon', 'academic']) {
      final Finder more = find.byKey(Key('more-$group'));
      await scrollTo(tester, more);
      await tester.tap(more);
      await tester.pumpAndSettle();
    }
    await toggle('07');
    expect(find.textContaining('not an official government'), findsOneWidget);
    await toggle('09');
    expect(find.byKey(const Key('project-repo-09')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Enter and Space both press a focused button', (tester) async {
    int pressed = 0;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Palette.light),
      home: ActionButton(label: 'Go', onTap: () => pressed++),
    ));
    final BuildContext inside = tester.element(find.text('Go'));
    Actions.invoke(inside, const ButtonActivateIntent());
    expect(pressed, 1);
    Actions.invoke(inside, const ActivateIntent());
    expect(pressed, 2);
  });

  testWidgets('the name in the header goes back to the top', (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    await scrollTo(tester, find.byKey(const Key('portfolio-footer')));
    final ScrollableState page = tester.state<ScrollableState>(find
        .descendant(
          of: find.byKey(const Key('page-scroll')),
          matching: find.byType(Scrollable),
        )
        .first);
    expect(page.position.pixels, greaterThan(1000));
    await tester.tap(find.byKey(const Key('home-name')));
    await tester.pumpAndSettle();
    expect(page.position.pixels, 0);
  });

  testWidgets('hackathons show three, then all of them', (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    final Finder more = find.byKey(const Key('more-results'));
    await scrollTo(tester, more);
    expect(find.text('Solvio AI Hackathon'), findsNothing);
    await tester.tap(more);
    await tester.pumpAndSettle();
    for (final ResultEntry r in PortfolioData.results) {
      expect(find.text(r.title), findsWidgets, reason: r.title);
    }
    expect(tester.takeException(), isNull);
  });

  for (final Size size in <Size>[
    const Size(1440, 1000),
    const Size(360, 780)
  ]) {
    testWidgets('about opens as its own page at ${size.width}px',
        (tester) async {
      await pumpAt(tester, size);
      if (size.width < 980) {
        await tester.tap(find.byTooltip('Open navigation'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('about-page')), findsOneWidget);
      expect(find.byType(BinaryPortrait), findsNothing);
      await tester.dragUntilVisible(
        find.byKey(const Key('notes')),
        find.byKey(const Key('about-scroll')),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('Coming soon'), findsOneWidget);
      await tester.tap(find.byKey(const Key('home-name')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('about-page')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a note without a link opens on this site', (tester) async {
    const Note here = Note(
      slug: 'first',
      title: 'First note',
      summary: 'Short',
      date: 'Jan 2027',
      paragraphs: <String>['The whole note.'],
    );
    String? opened;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Palette.light),
      home: AboutPage(onContact: (_) {}, notes: const <Note>[here]),
      onGenerateRoute: (RouteSettings s) {
        opened = s.name;
        return MaterialPageRoute<void>(
          builder: (_) => const NotePage(note: here),
        );
      },
    ));
    await tester.pumpAndSettle();
    final Finder row = find.byKey(const Key('note-first'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(opened, '/notes/first');
    expect(find.text('The whole note.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('note-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('about-page')), findsOneWidget);
  });

  testWidgets('without a key, contact points to LinkedIn and asks nothing',
      (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    final Finder contact = find.byKey(const Key('hero-message-button'));
    await tester.ensureVisible(contact);
    await tester.pumpAndSettle();
    await tester.tap(contact);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('contact-form-dialog')), findsOneWidget);
    expect(find.textContaining('@gmail.com'), findsNothing);
    expect(find.byKey(const Key('contact-linkedin')), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('with a key, contact checks the message and sends it once',
      (tester) async {
    int sent = 0;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Palette.light),
      home: ContactFormDialog(
        service: ContactFormService(
          client: MockClient((http.Request request) async {
            sent++;
            return http.Response('{"success": true}', 200);
          }),
          accessKey: 'public-form-key',
        ),
      ),
    ));
    Future<void> submit() async {
      final Finder button = find.byKey(const Key('contact-submit'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await submit();
    expect(find.textContaining('at least 3 characters'), findsOneWidget);
    expect(sent, 0);
    Future<void> fill() async {
      await tester.enterText(
          find.byKey(const Key('contact-topic')), 'Portfolio collaboration');
      await tester.enterText(find.byKey(const Key('contact-details')),
          'I would like to discuss a useful Flutter product collaboration.');
    }

    await fill();
    await submit();
    expect(sent, 1);
    expect(find.textContaining('Message sent.'), findsOneWidget);
    await fill();
    await submit();
    expect(sent, 1);
    expect(find.textContaining('Wait a minute'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme toggle switches light and dark', (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    Brightness brightness() =>
        Theme.of(tester.element(find.byKey(const Key('hero')))).brightness;
    final Brightness before = brightness();
    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();
    expect(brightness(), isNot(before));
  });

  for (final Size size in <Size>[
    const Size(360, 780),
    const Size(390, 844),
    const Size(820, 1180),
    const Size(1440, 1000),
  ]) {
    testWidgets('whole page lays out without overflow at ${size.width}px',
        (tester) async {
      await pumpAt(tester, size);
      await scrollTo(tester, find.byKey(const Key('portfolio-footer')));
      expect(tester.takeException(), isNull);
      if (size.width < 980) {
        await tester.tap(find.byTooltip('Open navigation'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Projects').last);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('featured-project')), findsOneWidget);
      }
    });
  }
}
