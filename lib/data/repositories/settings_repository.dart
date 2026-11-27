import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/storage/storage_service.dart';
import '../../domain/settings/app_settings.dart';

class SettingsRepository {
  static const _settingsKey = 'app_settings';

  AppSettings load() {
    try {
      if (!Hive.isBoxOpen(HiveBoxes.settings)) {
        return const AppSettings();
      }
      final raw = StorageService.settings.get(_settingsKey);
      if (raw is Map) {
        return AppSettings.fromJson(Map<String, dynamic>.from(raw));
      }
    } catch (error, stack) {
      debugPrint('SettingsRepository.load failed: $error\n$stack');
    }
    return const AppSettings();
  }

  Future<void> save(AppSettings settings) async {
    try {
      if (!Hive.isBoxOpen(HiveBoxes.settings)) return;
      await StorageService.settings.put(_settingsKey, settings.toJson());
    } catch (error, stack) {
      debugPrint('SettingsRepository.save failed: $error\n$stack');
    }
  }
}
