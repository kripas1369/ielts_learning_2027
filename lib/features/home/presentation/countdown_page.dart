import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import '../../settings/application/settings_controller.dart';
import '../../countdown/presentation/screens/countdown_screen.dart';

class CountdownPage extends ConsumerWidget {
  const CountdownPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressRepositoryProvider);
    final target = settings.targetDate;

    int? daysRemaining;
    String? targetLabel;
    if (target != null) {
      daysRemaining = target.difference(DateTime.now()).inDays;
      if (daysRemaining < 0) daysRemaining = 0;
      targetLabel = DateFormat.yMMMMd().format(target);
    }

    final totalQuestions = content.getAllQuestions().length;
    final answered = progress.allProgress().values.fold<int>(
      0,
      (sum, p) => sum + p.answered,
    );
    final remaining = (totalQuestions - answered).clamp(0, totalQuestions);
    final questionsPerDay = daysRemaining != null && daysRemaining > 0
        ? (remaining / daysRemaining).ceil()
        : null;

    final controller = ref.read(settingsControllerProvider.notifier);

    return CountdownScreen(
      daysRemaining: daysRemaining,
      officialDateConfirmed: false,
      targetDateLabel: targetLabel,
      questionsPerDay: questionsPerDay,
      questionsRemaining: remaining,
      onSetTargetDate: () async {
        final picked = await showDatePicker(
          context: context,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
          initialDate: target ?? DateTime.now().add(const Duration(days: 90)),
        );
        if (picked != null) await controller.setTargetDate(picked);
      },
      onStartPractice: () {
        context.pop();
        startSessionAndGo(
          ref,
          context,
          kind: SessionKind.quick,
          count: content.config.quickSessionSize,
          resume: false,
        );
      },
    );
  }
}
