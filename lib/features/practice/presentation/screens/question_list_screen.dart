import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/practice_view_state.dart';

/// Shared list used by the mistake bank, saved questions and search results.
class QuestionListScreen extends StatelessWidget {
  const QuestionListScreen({
    super.key,
    required this.title,
    required this.items,
    required this.emptyTitle,
    required this.emptyBody,
    required this.emptyIcon,
    required this.onOpenQuestion,
    this.practiceAllLabel,
    this.onPracticeAll,
    this.header,
    this.loading = false,
  });

  final String title;
  final List<QuestionListItemViewState> items;
  final String emptyTitle;
  final String emptyBody;
  final IconData emptyIcon;
  final ValueChanged<String> onOpenQuestion;
  final String? practiceAllLabel;
  final VoidCallback? onPracticeAll;
  final Widget? header;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final showAction =
        items.isNotEmpty && onPracticeAll != null && practiceAllLabel != null;

    return AppScaffold(
      title: title,
      bottom: showAction
          ? StickyActionBar(
              child: AppButton.primary(
                label: practiceAllLabel!,
                onPressed: onPracticeAll,
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[header!, const Gap.base()],
          Expanded(
            child: loading
                ? const SingleChildScrollView(child: SkeletonList())
                : items.isEmpty
                ? EmptyState(
                    icon: emptyIcon,
                    title: emptyTitle,
                    body: emptyBody,
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: AppSpace.xxl),
                    children: [
                      InsetGroup(
                        children: [
                          for (final item in items)
                            _QuestionRow(
                              item: item,
                              wrongLabel: l.resultIncorrect,
                              onTap: () => onOpenQuestion(item.id),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.item,
    required this.wrongLabel,
    required this.onTap,
  });

  final QuestionListItemViewState item;
  final String wrongLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: '${item.prompt}. ${item.topicTitle}',
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.base),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.prompt,
                          style: context.text.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.topicTitle,
                                style: context.text.caption.copyWith(
                                  color: c.textTertiary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.wrongCount != null) ...[
                              const SizedBox(width: AppSpace.s),
                              AppBadge(
                                label: '$wrongLabel ${item.wrongCount}',
                                tone: AppBadgeTone.warning,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: c.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
