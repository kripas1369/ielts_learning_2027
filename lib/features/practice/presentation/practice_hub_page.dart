import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import '../application/practice_hub_provider.dart';
import 'screens/practice_hub_screen.dart';

class PracticeHubPage extends ConsumerWidget {
  const PracticeHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(practiceHubProvider);

    return PracticeHubScreen(
      state: state,
      onSmartPractice: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.smart,
        resume: false,
      ),
      onResume: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.continueSession,
      ),
      onQuickSession: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.quick,
        count: state.quickSessionSize,
        resume: false,
      ),
      onOpenTopics: () => context.push(AppRoutes.practiceTopics),
      onOpenTopic: (topicId) => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.topic,
        topicId: topicId,
        resume: false,
      ),
      onOpenMistakes: () => context.push(AppRoutes.practiceMistakes),
      onOpenSaved: () => context.push(AppRoutes.practiceSaved),
      onRandomPractice: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.random,
        resume: false,
      ),
      onDifficultPractice: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.difficult,
        resume: false,
      ),
      onOpenSearch: () => context.push(AppRoutes.practiceSearch),
      onOpenStudyGuide: () => context.push(AppRoutes.studyGuide),
      onOpenPaywall: () => context.push(AppRoutes.premium),
    );
  }
}
