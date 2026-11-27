import 'package:ielts_learning_2027/app.dart';
import 'package:ielts_learning_2027/core/routing/app_router.dart';
import 'package:ielts_learning_2027/data/repositories/settings_repository.dart';
import 'package:ielts_learning_2027/domain/settings/app_settings.dart';
import 'package:ielts_learning_2027/dev/demo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_test_harness.dart';

void main() {
  setUpAll(() async {
    await initBootstrapWidgetTests();
  });

  setUp(() async {
    await SettingsRepository().save(
      const AppSettings(
        onboardingComplete: true,
        disclaimerAccepted: true,
      ),
    );
  });

  tearDownAll(() async {
    await disposeBootstrapWidgetTests();
  });

  testWidgets('bootstrap app renders every tab', (tester) async {
    await pumpBootstrapApp(tester);

    for (final label in [
      'Practice',
      'Mock test',
      'Skills',
      'Statistics',
      'Settings',
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }
  });

  testWidgets('bootstrap app can start a quick practice session', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpBootstrapApp(tester);

    await tester.tap(find.text('Practice').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final quickSession = find.text('5 minutes today');
    await tester.ensureVisible(quickSession.last);
    await tester.tap(quickSession.last);
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Question 1 of'), findsOneWidget);
  });

  testWidgets('demo harness still supports preview flows', (tester) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DemoApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Spelling'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField), 'not the word');
    await tester.tap(find.text('Check'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Correct spelling'), findsOneWidget);
  });

  testWidgets('bootstrap app renders in dark mode at 2x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final container = await createTestAppContainer();
    registerBootstrapWidgetCleanup(tester, container);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MediaQuery(
          data: const MediaQueryData(
            platformBrightness: Brightness.dark,
            textScaler: TextScaler.linear(2),
          ),
          child: IeltsLearningApp(
            routerConfig: container.read(routerProvider),
            themeMode: ThemeMode.dark,
            locale: const Locale('en'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
  });
}
