import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mashrafi_editorial_portfolio/contact_form_service.dart';
import 'package:mashrafi_editorial_portfolio/portfolio_app.dart';
import 'package:mashrafi_editorial_portfolio/portfolio_data.dart';

Future<void> pumpAt(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const MashrafiPortfolioApp());
  await tester.pumpAndSettle(const Duration(seconds: 4));
}

Future<void> scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    500,
    scrollable: find.descendant(
      of: find.byKey(const Key('page-scroll')),
      matching: find.byType(Scrollable),
    ),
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
    );
    expect(project.imagePath, isNull);
    expect(project.hasLinks, isFalse);
    expect(project.stages, isEmpty);
  });

  test('registry matches the CV and never links private repos', () {
    final Map<String, PortfolioProject> byTitle = <String, PortfolioProject>{
      for (final PortfolioProject p in PortfolioData.projects) p.title: p,
    };
    expect(byTitle['CoTwin']!.repoUrl, isNull);
    expect(byTitle['GovUI: myGov redesign']!.repoUrl, isNull);
    expect(byTitle['GovUI: myGov redesign']!.note, contains('not an official'));
    expect(byTitle['DoctorDesk Mobile']!.description, contains('6,700'));
    expect(byTitle['CityCascade AI']!.liveUrl, isNull);

    final Set<String> numbers =
        PortfolioData.projects.map((PortfolioProject p) => p.number).toSet();
    expect(numbers.length, PortfolioData.projects.length);

    for (final PortfolioProject p in PortfolioData.projects) {
      expect(p.stages, isNotEmpty, reason: p.title);
      for (final String? url in <String?>[p.liveUrl, p.repoUrl]) {
        if (url != null) expect(url, startsWith('https://'), reason: p.title);
      }
    }
    expect(PortfolioData.experience.single.org, contains('Kloud'));
    expect(PortfolioData.cvUrl, 'cv/Mashrafi-Elahi-CV.pdf');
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

  testWidgets('build run finishes every stage on load', (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    expect(find.text('Mashrafi'), findsOneWidget);
    expect(find.byKey(const Key('view-cv-button')), findsOneWidget);
    for (int i = 0; i < 5; i++) {
      expect(
        find.descendant(
          of: find.byKey(Key('stage-node-$i')),
          matching: find.byIcon(Icons.check_rounded),
        ),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('on phones the run waits until it scrolls into view',
      (tester) async {
    await pumpAt(tester, const Size(375, 812));
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    await scrollTo(tester, find.byKey(const Key('stage-node-0')));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(5));
  });

  testWidgets('reduced motion shows the finished run on the first frame',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const MashrafiPortfolioApp());
    await tester.pump();
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(5));
  });

  testWidgets('project details show only the links each project owns',
      (tester) async {
    await pumpAt(tester, const Size(1440, 1000));

    Future<void> open(String number) async {
      final Finder row = find.byKey(Key('project-open-$number'));
      await scrollTo(tester, row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('project-preview-dialog')), findsOneWidget);
    }

    Future<void> close() async {
      await tester.tap(find.byTooltip('Close project details'));
      await tester.pumpAndSettle();
    }

    await open('01');
    expect(find.byKey(const Key('project-repo-01')), findsNothing);
    expect(find.byKey(const Key('project-live-01')), findsNothing);
    expect(find.byKey(const Key('project-note-01')), findsOneWidget);
    await close();

    await open('02');
    expect(find.byKey(const Key('project-live-02')), findsOneWidget);
    expect(find.byKey(const Key('project-repo-02')), findsOneWidget);
    await close();

    await open('07');
    expect(find.textContaining('not an official government'), findsOneWidget);
    await close();
  });

  testWidgets('message form validates and reports an unconnected inbox',
      (tester) async {
    await pumpAt(tester, const Size(1440, 1000));
    final Finder button = find.byKey(const Key('mail-me-button'));
    await scrollTo(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('contact-form-dialog')), findsOneWidget);

    await tester.tap(find.byKey(const Key('contact-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email so I can reply.'), findsOneWidget);

    await tester.enterText(
        find.byKey(const Key('contact-email')), 'visitor@example.com');
    await tester.enterText(
        find.byKey(const Key('contact-topic')), 'Portfolio collaboration');
    await tester.enterText(find.byKey(const Key('contact-details')),
        'I would like to discuss a useful Flutter product collaboration.');
    await tester.tap(find.byKey(const Key('contact-submit')));
    await tester.pumpAndSettle();
    expect(find.textContaining('private inbox is not connected yet'),
        findsOneWidget);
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
      if (size.width < 860) {
        await tester.tap(find.byTooltip('Open navigation'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Projects').last);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('project-open-01')), findsOneWidget);
      }
    });
  }
}
