import 'dart:io';

import 'package:ielts_learning_2027/core/config/app_flags.dart';
import 'package:ielts_learning_2027/core/services/premium_service.dart';
import 'package:ielts_learning_2027/data/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../helpers/hive_test_helper.dart';

void main() {
  late Directory tempDir;
  late SettingsRepository settings;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('finland_premium_');
    Hive.init(tempDir.path);
    await openTestHiveBoxes();
    settings = SettingsRepository();
    await settings.save(settings.load().copyWith(isPremium: false));
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('setPremium persists in settings', () async {
    final service = PremiumService(settings);
    await service.setPremium(true);
    expect(settings.load().isPremium, isTrue);
  });

  test('isPremium respects settings when not in full-free mode', () {
    if (AppFlags.fullFreeForTesting) {
      expect(PremiumService(settings).isPremium, isTrue);
      return;
    }
    final service = PremiumService(settings);
    expect(service.isPremium, isFalse);
  });

  test('showAds uses purchasedPremium, not full-free unlock', () async {
    final service = PremiumService(settings);
    // Ads still show for free users even when fullFree unlocks content.
    if (AppFlags.adsEnabled) {
      expect(service.showAds(), isTrue);
      expect(service.purchasedPremium, isFalse);
    }
    await service.setPremium(true);
    expect(service.showAds(), isFalse);
  });
}
