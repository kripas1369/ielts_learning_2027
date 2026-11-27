import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_info.dart';
import '../storage/storage_service.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../widgets/app_buttons.dart';

/// Prompts learners to rate IELTS Learning 2027 on the App Store / Play Store
/// after they have used the app for a few completed sessions, with a 30-day
/// cooldown so it never feels pushy.
abstract final class AppReviewService {
  static const _sessionsKey = 'review_sessions_count';
  static const _ratedKey = 'review_rated';
  static const _lastPromptedKey = 'review_last_prompted_ms';

  static const int minSessionsBeforePrompt = 3;
  static const Duration promptCooldown = Duration(days: 30);

  static String get storeName {
    if (!kIsWeb && Platform.isIOS) return 'App Store';
    return 'Google Play';
  }

  static Uri get storeUri {
    final url = (!kIsWeb && Platform.isIOS)
        ? AppInfo.iosStoreUrl
        : AppInfo.androidStoreUrl;
    return Uri.parse(url);
  }

  /// Opens the App Store or Google Play listing directly.
  static Future<bool> openStoreListing() async {
    try {
      return await launchUrl(
        storeUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }

  /// Records a completed session and shows the rating sheet if the learner has
  /// reached [minSessionsBeforePrompt] and is outside [promptCooldown].
  static Future<void> recordSessionAndMaybePrompt(BuildContext context) async {
    if (!Hive.isBoxOpen(HiveBoxes.meta)) return;
    final box = Hive.box(HiveBoxes.meta);
    final count = ((box.get(_sessionsKey) as int?) ?? 0) + 1;
    await box.put(_sessionsKey, count);

    final alreadyRated = (box.get(_ratedKey) as bool?) ?? false;
    if (alreadyRated || count < minSessionsBeforePrompt) return;

    final lastMs = box.get(_lastPromptedKey) as int?;
    if (lastMs != null) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - lastMs;
      if (elapsed < promptCooldown.inMilliseconds) return;
    }

    if (!context.mounted) return;
    await box.put(_lastPromptedKey, DateTime.now().millisecondsSinceEpoch);
    if (!context.mounted) return;
    await showRateAppSheet(context);
  }

  /// Displays a clean rating prompt sheet.
  static Future<void> showRateAppSheet(BuildContext context) async {
    final c = context.colors;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xl,
              AppSpace.s,
              AppSpace.xl,
              AppSpace.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (_) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Icon(
                        Icons.star_rounded,
                        size: 32,
                        color: c.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.base),
                Text(
                  'Enjoying IELTS Learning 2027?',
                  style: sheetContext.text.title,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpace.s),
                Text(
                  'Your quick rating on $storeName helps other IELTS learners discover the app.',
                  style: sheetContext.text.body.copyWith(
                    color: c.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpace.xl),
                AppButton.primary(
                  label: 'Rate on $storeName',
                  icon: Icons.star_outline_rounded,
                  onPressed: () async {
                    if (Hive.isBoxOpen(HiveBoxes.meta)) {
                      await Hive.box(HiveBoxes.meta).put(_ratedKey, true);
                    }
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    await openStoreListing();
                  },
                ),
                const SizedBox(height: AppSpace.s),
                AppButton.ghost(
                  label: 'Not now',
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
