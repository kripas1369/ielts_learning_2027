import 'package:ielts_learning_2027/core/routing/app_router.dart';
import 'package:ielts_learning_2027/data/repositories/settings_repository.dart';
import 'package:ielts_learning_2027/domain/settings/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../helpers/app_test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await initTestHive();
  });

  tearDown(() async {
    await Hive.close();
  });

  test('router provider builds when onboarding is complete', () async {
    final settings = SettingsRepository();
    await settings.save(const AppSettings(onboardingComplete: true));

    final container = await createTestAppContainer();
    addTearDown(container.dispose);

    final router = container.read(routerProvider);
    expect(router.configuration.routes, isNotEmpty);
  });

  test('router provider builds when onboarding is incomplete', () async {
    final settings = SettingsRepository();
    await settings.save(const AppSettings(onboardingComplete: false));

    final container = await createTestAppContainer();
    addTearDown(container.dispose);

    final router = container.read(routerProvider);
    expect(router.configuration.routes, isNotEmpty);
  });
}
