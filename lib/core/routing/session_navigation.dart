import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/providers.dart';
import '../../domain/session/session_models.dart';
import '../../features/session/application/session_controller.dart';
import '../../l10n/app_localizations.dart';

/// Starts a session and navigates to the question player.
Future<void> startSessionAndGo(
  WidgetRef ref,
  BuildContext context, {
  required SessionKind kind,
  String? topicId,
  int? count,
  bool resume = true,
  String? customTitle,
  int? examDurationMinutes,
  String? mockId,
}) async {
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppL10n.of(context);

  // Topic cadence interstitial (every 3rd open) before the session.
  if (kind == SessionKind.topic && ref.read(premiumServiceProvider).showAds()) {
    await ref.read(adServiceProvider).maybeShowTopicAd();
    if (!context.mounted) return;
  }

  final started = await ref
      .read(sessionControllerProvider.notifier)
      .start(
        kind: kind,
        topicId: topicId,
        count: count,
        resume: resume,
        customTitle: customTitle,
        examDurationMinutes: examDurationMinutes,
        mockId: mockId,
      );
  if (!started) {
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          '${l10n.sessionEmptyDeckTitle}. ${l10n.sessionEmptyDeckBody}',
        ),
      ),
    );
    return;
  }
  router.push('/session');
}
