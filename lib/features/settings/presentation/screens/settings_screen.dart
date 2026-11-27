import 'package:flutter/material.dart';

import '../../../../core/config/app_flags.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/inputs.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/settings_view_state.dart';

/// Settings that read like a well-made system app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.state,
    required this.onUiLanguageChanged,
    required this.onQuestionLanguageChanged,
    required this.onThemeChanged,
    required this.onDailyGoalChanged,
    required this.onToggleBilingual,
    required this.onToggleFastMode,
    required this.onToggleReminders,
    required this.onOpenNotifications,
    required this.onOpenBackup,
    required this.onToggleSounds,
    required this.onToggleHaptics,
    required this.onToggleAutoplay,
    required this.onOpenTargetDate,
    required this.onOpenPaywall,
    required this.onRestorePurchase,
    required this.onReset,
    required this.onOpenAbout,
    required this.onOpenSources,
    required this.onOpenPrivacy,
    required this.onOpenTerms,
    this.onRateApp,
    required this.onOpenSupport,
    this.onOpenAdChoices,
  });

  final SettingsViewState state;
  final ValueChanged<String> onUiLanguageChanged;
  final ValueChanged<String> onQuestionLanguageChanged;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<int> onDailyGoalChanged;
  final ValueChanged<bool> onToggleBilingual;
  final ValueChanged<bool> onToggleFastMode;
  final ValueChanged<bool> onToggleReminders;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenBackup;
  final ValueChanged<bool> onToggleSounds;
  final ValueChanged<bool> onToggleHaptics;
  final ValueChanged<bool> onToggleAutoplay;
  final VoidCallback onOpenTargetDate;
  final VoidCallback onOpenPaywall;
  final VoidCallback onRestorePurchase;
  final VoidCallback onReset;
  final VoidCallback onOpenAbout;
  final VoidCallback onOpenSources;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onOpenTerms;
  final VoidCallback? onRateApp;
  final VoidCallback onOpenSupport;

  /// UMP privacy options (shown when ads + region require it).
  final VoidCallback? onOpenAdChoices;

  static const Map<String, String> _languageNames = {
    'en': 'English',
    // Locale code `fi` maps to Nepali UI strings for IELTS Learning 2027.
    'fi': 'नेपाली',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppScaffold(
      title: l.settingsTitle,
      largeTitle: true,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          InsetGroup(
            header: l.settingsPreparation,
            children: [
              InsetRow(
                title: l.settingsDailyGoal,
                value: l.dailyGoalQuestions(state.dailyGoal),
                icon: Icons.flag_outlined,
                onTap: () => _pickGoal(context),
              ),
              InsetRow(
                title: l.settingsTargetDate,
                value: state.targetDateLabel ?? l.settingsTargetDateNone,
                icon: Icons.event_outlined,
                onTap: onOpenTargetDate,
              ),
              InsetRow(
                title: l.settingsFastMode,
                subtitle: l.settingsFastModeSub,
                icon: Icons.speed_outlined,
                trailing: Switch(
                  value: state.fastMode,
                  onChanged: onToggleFastMode,
                ),
              ),
            ],
          ),
          const Gap.xl(),
          InsetGroup(
            header: l.settingsLanguageSection,
            children: [
              InsetRow(
                title: l.settingsUiLanguage,
                value: _languageNames[state.uiLanguageCode],
                icon: Icons.language_rounded,
                onTap: () => _pickLanguage(
                  context,
                  title: l.settingsUiLanguage,
                  current: state.uiLanguageCode,
                  onSelect: onUiLanguageChanged,
                  codes: const ['en', 'fi'],
                ),
              ),
              InsetRow(
                title: l.settingsQuestionLanguage,
                value: _languageNames[state.questionLanguageCode] ??
                    state.questionLanguageCode,
                icon: Icons.quiz_outlined,
                onTap: () => _pickLanguage(
                  context,
                  title: l.settingsQuestionLanguage,
                  current: state.questionLanguageCode,
                  onSelect: onQuestionLanguageChanged,
                  // English prompts + Nepali (promptFi) explanations.
                  codes: const ['en', 'fi'],
                ),
              ),
              InsetRow(
                title: l.settingsBilingual,
                icon: Icons.compare_arrows_rounded,
                trailing: Switch(
                  value: state.bilingualQuestions,
                  onChanged: onToggleBilingual,
                ),
              ),
            ],
          ),
          const Gap.xl(),
          InsetGroup(
            header: l.settingsAppearance,
            children: [
              InsetRow(
                title: l.settingsTheme,
                value: switch (state.themeMode) {
                  ThemeMode.system => l.themeSystem,
                  ThemeMode.light => l.themeLight,
                  ThemeMode.dark => l.themeDark,
                },
                icon: Icons.contrast_rounded,
                onTap: () => _pickTheme(context),
              ),
            ],
          ),
          const Gap.xl(),
          InsetGroup(
            header: l.settingsNotifications,
            children: [
              InsetRow(
                title: l.settingsNotificationsOn,
                icon: Icons.notifications_none_rounded,
                trailing: Switch(
                  value: state.remindersOn,
                  onChanged: onToggleReminders,
                ),
              ),
              if (state.remindersOn)
                InsetRow(
                  title: l.settingsNotificationTime,
                  value: state.reminderTimeLabel,
                  icon: Icons.schedule_rounded,
                  onTap: onOpenNotifications,
                ),
            ],
          ),
          const Gap.xl(),
          InsetGroup(
            header: l.settingsSoundFeedback,
            children: [
              InsetRow(
                title: l.settingsSounds,
                icon: Icons.volume_up_outlined,
                trailing: Switch(
                  value: state.soundsOn,
                  onChanged: onToggleSounds,
                ),
              ),
              InsetRow(
                title: l.settingsHaptics,
                icon: Icons.vibration_rounded,
                trailing: Switch(
                  value: state.hapticsOn,
                  onChanged: onToggleHaptics,
                ),
              ),
              InsetRow(
                title: l.settingsAutoplayAudio,
                icon: Icons.play_circle_outline_rounded,
                trailing: Switch(
                  value: state.autoplayAudio,
                  onChanged: onToggleAutoplay,
                ),
              ),
            ],
          ),
          const Gap.xl(),
          InsetGroup(
            header: l.settingsPremiumSection,
            children: [
              InsetRow(
                title: AppFlags.fullFreeForTesting
                    ? l.settingsEarlyAccess
                    : (state.isPremium
                          ? l.settingsPremiumStatusPremium
                          : l.settingsPremiumStatusFree),
                subtitle: AppFlags.fullFreeForTesting
                    ? l.settingsEarlyAccessSub
                    : null,
                icon: state.isPremium || AppFlags.fullFreeForTesting
                    ? Icons.verified_rounded
                    : Icons.lock_open_rounded,
                iconTint: state.isPremium || AppFlags.fullFreeForTesting
                    ? c.success
                    : null,
                onTap: AppFlags.fullFreeForTesting || state.isPremium
                    ? null
                    : onOpenPaywall,
              ),
              if (!AppFlags.fullFreeForTesting && !state.isPremium)
                InsetRow(
                  title: l.settingsRestore,
                  icon: Icons.restore_rounded,
                  onTap: onRestorePurchase,
                ),
            ],
          ),
          const Gap.xl(),
          InsetGroup(
            header: l.settingsData,
            children: [
              InsetRow(
                title: l.backupTitle,
                subtitle: '${l.settingsExport} · ${l.settingsImport}',
                icon: Icons.backup_outlined,
                onTap: onOpenBackup,
              ),
              InsetRow(
                title: l.settingsReset,
                icon: Icons.delete_outline_rounded,
                destructive: true,
                onTap: () => _confirmReset(context),
              ),
            ],
          ),
          const Gap.s(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
            child: Text(
              l.settingsExportNote,
              style: context.text.caption.copyWith(color: c.textTertiary),
            ),
          ),
          const Gap.xl(),
          InsetGroup(
            header: l.settingsAboutSection,
            children: [
              InsetRow(
                title: l.settingsAbout,
                icon: Icons.info_outline_rounded,
                onTap: onOpenAbout,
              ),
              InsetRow(
                title: l.settingsSources,
                icon: Icons.menu_book_outlined,
                onTap: onOpenSources,
              ),
              InsetRow(
                title: l.settingsPrivacy,
                icon: Icons.privacy_tip_outlined,
                onTap: onOpenPrivacy,
              ),
              if (onOpenAdChoices != null && AppFlags.adsEnabled)
                InsetRow(
                  title: l.settingsAdChoices,
                  subtitle: l.settingsAdChoicesSub,
                  icon: Icons.ads_click_outlined,
                  onTap: onOpenAdChoices,
                ),
              InsetRow(
                title: l.settingsTerms,
                icon: Icons.gavel_rounded,
                onTap: onOpenTerms,
              ),
              if (onRateApp != null)
                InsetRow(
                  title: 'Rate IELTS Learning 2027',
                  subtitle: 'App Store & Google Play',
                  icon: Icons.star_outline_rounded,
                  onTap: onRateApp,
                ),
              InsetRow(
                title: l.settingsSupport,
                icon: Icons.support_agent_rounded,
                onTap: onOpenSupport,
              ),
              InsetRow(
                title: l.settingsAppVersion,
                value: state.appVersion,
              ),
              InsetRow(
                title: l.settingsContentVersion,
                value: state.contentVersion,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _pickLanguage(
    BuildContext context, {
    required String title,
    required String current,
    required ValueChanged<String> onSelect,
    List<String>? codes,
  }) {
    final entries = (codes == null
            ? _languageNames.entries
            : _languageNames.entries.where((e) => codes.contains(e.key)))
        .toList();
    showAppSheet<void>(
      context: context,
      title: title,
      child: InsetGroup(
        children: [
          for (final entry in entries)
            ChoiceRow(
              label: entry.value,
              selected: entry.key == current,
              onTap: () {
                Navigator.of(context).pop();
                onSelect(entry.key);
              },
            ),
        ],
      ),
    );
  }

  void _pickTheme(BuildContext context) {
    final l = AppL10n.of(context);
    showAppSheet<void>(
      context: context,
      title: l.settingsTheme,
      child: InsetGroup(
        children: [
          for (final mode in ThemeMode.values)
            ChoiceRow(
              label: switch (mode) {
                ThemeMode.system => l.themeSystem,
                ThemeMode.light => l.themeLight,
                ThemeMode.dark => l.themeDark,
              },
              selected: mode == state.themeMode,
              onTap: () {
                Navigator.of(context).pop();
                onThemeChanged(mode);
              },
            ),
        ],
      ),
    );
  }

  void _pickGoal(BuildContext context) {
    final l = AppL10n.of(context);
    const options = [5, 10, 15, 20, 30];
    showAppSheet<void>(
      context: context,
      title: l.settingsDailyGoal,
      child: InsetGroup(
        children: [
          for (final option in options)
            ChoiceRow(
              label: l.dailyGoalQuestions(option),
              selected: option == state.dailyGoal,
              badge: option == state.recommendedGoal
                  ? l.dailyGoalRecommended
                  : null,
              onTap: () {
                Navigator.of(context).pop();
                onDailyGoalChanged(option);
              },
            ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final l = AppL10n.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l.settingsResetTitle,
      body: l.settingsResetBody,
      confirmLabel: l.settingsReset,
      cancelLabel: l.actionCancel,
      destructive: true,
    );
    if (confirmed) onReset();
  }
}
