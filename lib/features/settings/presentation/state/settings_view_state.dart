import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../../../../core/config/app_info.dart';

enum ReminderFrequency { daily, weekdays, custom, off }

@immutable
class SettingsViewState {
  const SettingsViewState({
    required this.uiLanguageCode,
    required this.questionLanguageCode,
    required this.themeMode,
    required this.dailyGoal,
    required this.recommendedGoal,
    this.targetDateLabel,
    this.bilingualQuestions = false,
    this.fastMode = false,
    this.remindersOn = true,
    this.reminderTimeLabel = '19:00',
    this.frequency = ReminderFrequency.daily,
    this.customWeekdays = const {1, 2, 3, 4, 5},
    this.soundsOn = true,
    this.hapticsOn = true,
    this.autoplayAudio = false,
    this.isPremium = false,
    this.appVersion = AppInfo.versionLabel,
    this.contentVersion = AppInfo.contentVersion,
  });

  final String uiLanguageCode;
  final String questionLanguageCode;
  final ThemeMode themeMode;
  final int dailyGoal;
  final int recommendedGoal;

  /// Preformatted by the engine to keep this layer locale-agnostic.
  final String? targetDateLabel;
  final bool bilingualQuestions;
  final bool fastMode;
  final bool remindersOn;
  final String reminderTimeLabel;
  final ReminderFrequency frequency;
  final Set<int> customWeekdays;
  final bool soundsOn;
  final bool hapticsOn;
  final bool autoplayAudio;
  final bool isPremium;
  final String appVersion;
  final String contentVersion;
}

abstract final class SettingsFixtures {
  static const SettingsViewState free = SettingsViewState(
    uiLanguageCode: 'en',
    questionLanguageCode: 'en',
    themeMode: ThemeMode.system,
    dailyGoal: 10,
    recommendedGoal: 15,
    targetDateLabel: '12 December 2027',
  );

  static const SettingsViewState premium = SettingsViewState(
    uiLanguageCode: 'en',
    questionLanguageCode: 'fi', // Nepali explanations (promptFi field)
    themeMode: ThemeMode.dark,
    dailyGoal: 20,
    recommendedGoal: 15,
    bilingualQuestions: true,
    isPremium: true,
  );
}
