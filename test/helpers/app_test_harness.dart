import 'dart:io';

import 'package:ielts_learning_2027/app.dart';
import 'package:ielts_learning_2027/core/providers/providers.dart';
import 'package:ielts_learning_2027/core/routing/app_router.dart';
import 'package:ielts_learning_2027/core/services/notification_service.dart';
import 'package:ielts_learning_2027/core/services/premium_service.dart';
import 'package:ielts_learning_2027/data/sources/content_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'hive_test_helper.dart';

ContentLoader? _sharedContentLoader;
Directory? _hiveTempDir;

/// One-time setup for widget tests.
///
/// [ContentLoader.load] deadlocks when awaited inside [testWidgets], so content
/// and Hive must be initialized here before any widget test runs.
Future<void> initBootstrapWidgetTests() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  _hiveTempDir = await Directory.systemTemp.createTemp('finland_widget_test_');
  Hive.init(_hiveTempDir!.path);
  await openTestHiveBoxes();

  _sharedContentLoader = ContentLoader();
  await _sharedContentLoader!.load();
}

Future<void> disposeBootstrapWidgetTests() async {
  _hiveTempDir = null;
  _sharedContentLoader = null;
}

void registerBootstrapWidgetCleanup(
  WidgetTester tester,
  ProviderContainer container,
) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    container.dispose();
  });
}

/// Boots the real app stack (storage, content, providers) for tests.
Future<ProviderContainer> createTestAppContainer() async {
  ContentLoader contentLoader;
  if (_sharedContentLoader != null) {
    contentLoader = _sharedContentLoader!;
  } else {
    contentLoader = ContentLoader();
    await contentLoader.load();
  }

  final notifications = NotificationService();

  return ProviderContainer(
    overrides: [
      contentLoaderProvider.overrideWithValue(contentLoader),
      notificationServiceProvider.overrideWithValue(notifications),
      premiumServiceProvider.overrideWith(
        (ref) => PremiumService(
          ref.watch(settingsRepositoryProvider),
          productId: 'test_product',
        ),
      ),
    ],
  );
}

Future<ProviderContainer> pumpBootstrapApp(WidgetTester tester) async {
  final container = await createTestAppContainer();
  registerBootstrapWidgetCleanup(tester, container);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: IeltsLearningApp(
        routerConfig: container.read(routerProvider),
        themeMode: ThemeMode.light,
        locale: const Locale('en'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return container;
}

Future<void> initTestHive() async {
  final tempDir = await Directory.systemTemp.createTemp('finland_test_');
  Hive.init(tempDir.path);
  await openTestHiveBoxes();
}
