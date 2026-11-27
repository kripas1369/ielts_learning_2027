import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_flags.dart';
import '../../../core/config/app_info.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/app_review_service.dart';
import '../../../core/routing/app_routes.dart';
import '../application/settings_controller.dart';
import 'screens/settings_screen.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return SettingsScreen(
      state: state,
      onUiLanguageChanged: controller.setUiLanguage,
      onQuestionLanguageChanged: controller.setQuestionLanguage,
      onThemeChanged: controller.setThemeMode,
      onDailyGoalChanged: controller.setDailyGoal,
      onToggleBilingual: controller.setBilingual,
      onToggleFastMode: controller.setFastMode,
      onToggleReminders: controller.setRemindersEnabled,
      onOpenNotifications: () => context.push(AppRoutes.settingsNotifications),
      onOpenBackup: () => context.push(AppRoutes.settingsBackup),
      onToggleSounds: controller.setSounds,
      onToggleHaptics: controller.setHaptics,
      onToggleAutoplay: controller.setAutoplay,
      onOpenTargetDate: () => context.push(AppRoutes.homeCountdown),
      onOpenPaywall: () => context.push(AppRoutes.premium),
      onRestorePurchase: controller.restorePremium,
      onReset: () => controller.resetProgress(),
      onOpenAbout: () => context.push(AppRoutes.settingsAbout),
      onOpenSources: () => context.push(AppRoutes.settingsSources),
      onOpenPrivacy: () => context.push(AppRoutes.settingsPrivacy),
      onOpenAdChoices: AppFlags.adsEnabled
          ? () => ref.read(adServiceProvider).showPrivacyOptionsIfRequired()
          : null,
      onOpenTerms: () => context.push(AppRoutes.settingsTerms),
      onRateApp: () => AppReviewService.showRateAppSheet(context),
      onOpenSupport: () async {
        final uri = Uri(
          scheme: 'mailto',
          path: AppInfo.supportEmail,
          queryParameters: const {
            'subject': 'IELTS Learning 2027 app support',
          },
        );
        final launched = await launchUrl(uri);
        if (!launched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(uri.toString())),
          );
        }
      },
    );
  }
}
