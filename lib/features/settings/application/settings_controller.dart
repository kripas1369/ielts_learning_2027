import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_info.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/notification_strings.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/premium_service.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../domain/settings/app_settings.dart';
import '../presentation/state/settings_view_state.dart';

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) {
      return SettingsController(
        ref.watch(settingsRepositoryProvider),
        ref.watch(notificationServiceProvider),
        ref.watch(premiumServiceProvider),
        ref.watch(progressRepositoryProvider),
      );
    });

final settingsViewProvider = Provider<SettingsViewState>((ref) {
  final settings = ref.watch(settingsControllerProvider);
  final premium = ref.watch(premiumServiceProvider);
  return mapSettingsToViewState(settings, premium.isPremium);
});

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController(
    this._repository,
    this._notifications,
    this._premium,
    this._progress,
  ) : super(_repository.load());

  final SettingsRepository _repository;
  final NotificationService _notifications;
  final PremiumService _premium;
  final ProgressRepository _progress;

  Future<void> _persist(AppSettings next) async {
    state = next;
    await _repository.save(next);
  }

  Future<void> setUiLanguage(String code) => _persist(
    state.copyWith(uiLanguageCode: code),
  );

  Future<void> setQuestionLanguage(String code) => _persist(
    state.copyWith(questionLanguageCode: code),
  );

  Future<void> setThemeMode(ThemeMode mode) => _persist(
    state.copyWith(themeModeIndex: mode.index),
  );

  Future<void> setDailyGoal(int goal) => _persist(
    state.copyWith(dailyGoal: goal),
  );

  Future<void> setBilingual(bool value) => _persist(
    state.copyWith(bilingualQuestions: value),
  );

  Future<void> setFastMode(bool value) => _persist(
    state.copyWith(fastMode: value),
  );

  Future<void> setSounds(bool value) => _persist(
    state.copyWith(soundsOn: value),
  );

  Future<void> setHaptics(bool value) => _persist(
    state.copyWith(hapticsOn: value),
  );

  Future<void> setAutoplay(bool value) => _persist(
    state.copyWith(autoplayAudio: value),
  );

  Future<void> completeOnboarding() => _persist(
    state.copyWith(onboardingComplete: true),
  );

  Future<void> acceptDisclaimer() => _persist(
    state.copyWith(disclaimerAccepted: true),
  );

  Future<void> setTargetDate(DateTime? date) => _persist(
    state.copyWith(
      targetDateMillis: () => date?.millisecondsSinceEpoch,
    ),
  );

  Future<void> _applyNotifications(AppSettings settings) async {
    await _notifications.applySettings(
      settings,
      strings: NotificationStrings.forLanguage(settings.uiLanguageCode),
    );
  }

  Future<bool> enableReminders() async {
    final granted = await _notifications.requestPermission();
    final next = state.copyWith(
      remindersEnabled: granted,
      notificationPermissionGranted: granted,
      reminderFrequency: granted
          ? state.reminderFrequency
          : ReminderFrequency.off,
    );
    await _persist(next);
    if (granted) await _applyNotifications(next);
    return granted;
  }

  Future<void> disableReminders() async {
    final next = state.copyWith(
      remindersEnabled: false,
      reminderFrequency: ReminderFrequency.off,
    );
    await _persist(next);
    await _notifications.cancelAll();
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    if (enabled) {
      await enableReminders();
    } else {
      await disableReminders();
    }
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    final next = state.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    await _persist(next);
    if (next.remindersEnabled) await _applyNotifications(next);
  }

  Future<void> setReminderFrequency(ReminderFrequency frequency) async {
    final next = state.copyWith(
      reminderFrequency: frequency,
      remindersEnabled: frequency != ReminderFrequency.off,
    );
    await _persist(next);
    if (next.remindersEnabled) await _applyNotifications(next);
  }

  Future<void> setCustomWeekdays(Set<int> weekdays) async {
    final next = state.copyWith(customWeekdays: weekdays);
    await _persist(next);
    if (next.remindersEnabled) await _applyNotifications(next);
  }

  Future<void> refreshNotificationPermission() async {
    final granted = await _notifications.checkPermission();
    if (granted == state.notificationPermissionGranted) return;
    final next = state.copyWith(
      notificationPermissionGranted: granted,
      remindersEnabled: granted && state.remindersEnabled,
    );
    await _persist(next);
    await _applyNotifications(next);
  }

  Future<void> restorePremium() async {
    final restored = await _premium.restorePurchases();
    if (restored || _premium.isPremium) {
      await _persist(state.copyWith(isPremium: true));
    }
  }

  Future<void> resetProgress() async {
    await _progress.resetAll();
  }
}

SettingsViewState mapSettingsToViewState(
  AppSettings settings,
  bool isPremium,
) {
  final targetDate = settings.targetDate;
  return SettingsViewState(
    uiLanguageCode: settings.uiLanguageCode,
    questionLanguageCode: settings.questionLanguageCode,
    themeMode: ThemeMode.values[settings.themeModeIndex.clamp(0, 2)],
    dailyGoal: settings.dailyGoal,
    recommendedGoal: 15,
    targetDateLabel: targetDate == null
        ? null
        : DateFormat.yMMMMd().format(targetDate),
    bilingualQuestions: settings.bilingualQuestions,
    fastMode: settings.fastMode,
    remindersOn:
        settings.remindersEnabled && settings.notificationPermissionGranted,
    reminderTimeLabel: settings.reminderTimeLabel,
    frequency: settings.reminderFrequency,
    customWeekdays: settings.customWeekdays,
    soundsOn: settings.soundsOn,
    hapticsOn: settings.hapticsOn,
    autoplayAudio: settings.autoplayAudio,
    isPremium: isPremium,
    appVersion: AppInfo.versionLabel,
    contentVersion: AppInfo.contentVersion,
  );
}
