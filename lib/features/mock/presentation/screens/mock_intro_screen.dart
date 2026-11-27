import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/mock_view_state.dart';

/// The calm page before the timer starts. Rules stated once, clearly.
class MockIntroScreen extends StatelessWidget {
  const MockIntroScreen({
    super.key,
    required this.mock,
    required this.onStart,
    required this.onCancel,
  });

  final MockItemViewState mock;
  final VoidCallback onStart;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppScaffold(
      title: mock.title,
      leadingStyle: AppBarLeading.close,
      bottom: StickyActionBar(
        child: AppButton.primary(label: l.mockStart, onPressed: onStart),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: AppSpace.l, bottom: AppSpace.xxl),
        children: [
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '${mock.questionCount}',
                  label: l.mockIntroQuestions(mock.questionCount),
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${mock.minutes}',
                  label: l.mockIntroDuration(mock.minutes),
                ),
              ),
            ],
          ),
          const Gap.xl(),
          for (final rule in [
            l.mockIntroRule1,
            l.mockIntroRule2,
            l.mockIntroRule3,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.m),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nudge the tiny bullet down so it sits with the text's
                  // first-line optical baseline instead of hugging the top.
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s),
                    child: Icon(Icons.circle, size: 6, color: c.textTertiary),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: Text(
                      rule,
                      style: context.text.body.copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          const Gap.l(),
          Text(
            l.practiceContentNotice,
            style: context.text.caption.copyWith(color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// Grid of every exam question, so nothing is left unanswered by accident.
class MockQuestionGridSheet extends StatelessWidget {
  const MockQuestionGridSheet({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<GridItemViewState> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppSheetFrame(
      title: l.mockQuestionGrid,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpace.base),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          mainAxisSpacing: AppSpace.s,
          crossAxisSpacing: AppSpace.s,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          final isCurrent = item.index == currentIndex;
          return Semantics(
            button: true,
            selected: isCurrent,
            label: l.questionProgress(item.index + 1, items.length),
            child: ExcludeSemantics(
              child: Material(
                color: item.answered ? c.primarySoft : c.surfaceAlt,
                borderRadius: AppRadius.mdAll,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelect(item.index);
                  },
                  borderRadius: AppRadius.mdAll,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.mdAll,
                      border: Border.all(
                        color: isCurrent ? c.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      '${item.index + 1}',
                      style: context.text.label.copyWith(
                        color: item.answered ? c.primary : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
