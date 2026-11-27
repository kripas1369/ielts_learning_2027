import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../skills/presentation/screens/skills_dashboard_screen.dart';
import '../application/stats_provider.dart';
import 'screens/stats_screen.dart';

class VocabProgressPage extends ConsumerWidget {
  const VocabProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vocabProgressProvider);

    return VocabularyProgressScreen(
      state: state,
      onPracticeCategory: (categoryId) => context.push(
        '${AppRoutes.skillsSession}/${SkillsMode.flashcards.name}'
        '?category=$categoryId',
      ),
    );
  }
}
