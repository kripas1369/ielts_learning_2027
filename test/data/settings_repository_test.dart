import 'dart:io';

import 'package:ielts_learning_2027/data/repositories/settings_repository.dart';
import 'package:ielts_learning_2027/domain/settings/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../helpers/hive_test_helper.dart';

void main() {
  late Directory tempDir;
  late SettingsRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('finland_settings_');
    Hive.init(tempDir.path);
    await openTestHiveBoxes();
    repository = SettingsRepository();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('save and load round-trips settings', () async {
    const settings = AppSettings(
      uiLanguageCode: 'fi',
      dailyGoal: 20,
      onboardingComplete: true,
    );
    await repository.save(settings);
    final loaded = repository.load();
    expect(loaded.uiLanguageCode, 'fi');
    expect(loaded.dailyGoal, 20);
    expect(loaded.onboardingComplete, isTrue);
  });
}
