import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import '../../../l10n/app_localizations.dart';
import '../application/practice_list_provider.dart';
import 'screens/question_list_screen.dart';

class MistakesPage extends ConsumerWidget {
  const MistakesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final items = ref.watch(practiceListProvider).mistakes();

    return QuestionListScreen(
      title: l.practiceMistakes,
      items: items,
      emptyTitle: l.emptyMistakesTitle,
      emptyBody: l.emptyMistakesBody,
      emptyIcon: Icons.replay_rounded,
      practiceAllLabel: l.actionStart,
      onPracticeAll: items.isEmpty
          ? null
          : () => startSessionAndGo(
              ref,
              context,
              kind: SessionKind.mistakes,
              resume: false,
            ),
      onOpenQuestion: (id) => context.push('${AppRoutes.questionDetail}/$id'),
    );
  }
}
