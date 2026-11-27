import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import '../../../l10n/app_localizations.dart';
import '../application/practice_list_provider.dart';
import 'screens/question_list_screen.dart';

class SavedQuestionsPage extends ConsumerWidget {
  const SavedQuestionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final items = ref.watch(practiceListProvider).saved();

    return QuestionListScreen(
      title: l.practiceSaved,
      items: items,
      emptyTitle: l.emptySavedTitle,
      emptyBody: l.emptySavedBody,
      emptyIcon: Icons.bookmark_border_rounded,
      practiceAllLabel: l.actionStart,
      onPracticeAll: items.isEmpty
          ? null
          : () => startSessionAndGo(
              ref,
              context,
              kind: SessionKind.saved,
              resume: false,
            ),
      onOpenQuestion: (id) => context.push('${AppRoutes.questionDetail}/$id'),
    );
  }
}
