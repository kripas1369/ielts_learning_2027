import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/stats_provider.dart';
import 'screens/history_screen.dart';
import 'screens/stats_screen.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statsViewProvider);

    return SessionHistoryScreen(
      items: state.history,
      onOpenSession: (_) {},
    );
  }
}

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statsViewProvider);

    return AchievementsScreen(achievements: state.achievements);
  }
}
