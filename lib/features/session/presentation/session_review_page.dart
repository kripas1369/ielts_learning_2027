import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/inset_list.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';

class SessionReviewPage extends ConsumerWidget {
  const SessionReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(sessionControllerProvider);
    final items = live.reviewItems;
    final l = AppL10n.of(context);
    final c = context.colors;

    if (items.isEmpty) {
      return AppScaffold(
        title: l.actionReview,
        child: Center(child: Text(l.emptySearchTitle)),
      );
    }

    return AppScaffold(
      title: l.actionReview,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          InsetGroup(
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.all(AppSpace.base),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.topicTitle.toUpperCase(),
                        style: context.text.labelSmall.copyWith(
                          color: c.textTertiary,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(item.prompt, style: context.text.body),
                      const SizedBox(height: AppSpace.s),
                      if (item.unanswered)
                        Text(
                          l.resultUnanswered,
                          style: context.text.caption.copyWith(
                            color: c.warning,
                          ),
                        )
                      else
                        Text(
                          item.isCorrect
                              ? l.questionVerdictCorrect
                              : l.questionVerdictIncorrect,
                          style: context.text.label.copyWith(
                            color: item.isCorrect ? c.success : c.error,
                          ),
                        ),
                      if (!item.unanswered && item.selectedOptionText != null)
                        Text(
                          item.selectedOptionText!,
                          style: context.text.caption,
                        ),
                      if (!item.isCorrect || item.unanswered) ...[
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          l.questionCorrectAnswerIs(item.correctOptionText),
                          style: context.text.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                      if (item.explanation != null) ...[
                        const SizedBox(height: AppSpace.s),
                        Text(
                          item.explanation!,
                          style: context.text.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
