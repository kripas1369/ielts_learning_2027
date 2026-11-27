import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../application/stats_provider.dart';
import 'progress_section.dart';
import 'screens/stats_screen.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statsViewProvider);
    final content = ref.read(contentRepositoryProvider);

    return StatsScreen(
      state: state,
      onOpenTopic: (topicTitle) {
        final topics = content.getTopics();
        final index = topics.indexWhere((t) => t.title == topicTitle);
        if (index < 0) return;
        context.push('${AppRoutes.stats}/topic/${topics[index].id}');
      },
      onOpenAchievements: () => context.push(AppRoutes.statsAchievements),
      onOpenHistory: () => context.push(AppRoutes.statsHistory),
      onOpenSummary: () {
        final summary = ref.read(weekSummaryProvider);
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => PeriodSummaryScreen(
              summary: summary,
              onDone: () => Navigator.of(context).pop(),
            ),
          ),
        );
      },
      onOpenPaywall: () => context.push(AppRoutes.premium),
      onStartPractice: () => context.go(AppRoutes.practice),
      onOpenVocabulary: () => context.push(AppRoutes.statsVocabulary),
      progressSection: const ProgressSection(),
    );
  }
}
