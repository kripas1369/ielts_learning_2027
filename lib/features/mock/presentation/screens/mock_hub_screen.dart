import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../domain/content/content_models.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/mock_view_state.dart';

/// Mock exam hub. Scores are stated plainly, never dressed up.
class MockHubScreen extends StatelessWidget {
  const MockHubScreen({
    super.key,
    required this.state,
    required this.onOpenMock,
    required this.onOpenSimulator,
    required this.onOpenExamDayMode,
    required this.onUnlockContent,
  });

  final MockHubViewState state;
  final ValueChanged<String> onOpenMock;
  final VoidCallback onOpenSimulator;
  final VoidCallback onOpenExamDayMode;

  /// Called with mock id or exam-simulator content id when locked.
  final void Function(String contentId, String title) onUnlockContent;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final first = state.mocks.first;

    return AppScaffold(
      title: l.mockHubTitle,
      largeTitle: true,
      showBanner: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          HeroActionCard(
            title: first.title,
            subtitle:
                '${l.mockIntroQuestions(first.questionCount)} · '
                '${l.mockIntroDuration(first.minutes)}',
            actionLabel: l.mockStart,
            badge: AppBadge(label: l.mockFreeLabel, tone: AppBadgeTone.neutral),
            onTap: () => onOpenMock(first.id),
          ),
          if (state.hasHistory)
            AppSection(
              child: Row(
                children: [
                  Expanded(
                    child: MetricTile(
                      value: '${state.bestScorePercent ?? 0}%',
                      label: l.mockBestScore,
                      tone: c.success,
                    ),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: MetricTile(
                      value: '${state.averageScorePercent ?? 0}%',
                      label: l.mockAverageScore,
                    ),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: MetricTile(
                      value: '${state.completedCount}',
                      label: l.mockCompletedCount,
                    ),
                  ),
                ],
              ),
            )
          else
            AppSection(
              child: EmptyState(
                icon: Icons.timer_outlined,
                title: l.emptyMockTitle,
                body: l.emptyMockBody,
              ),
            ),
          for (final group in _groupByLevel(state.mocks).entries)
            AppSection(
              title: l.mockLevelSection(group.key),
              child: InsetGroup(
                children: [
                  for (final mock in group.value)
                    InsetRow(
                      title: mock.title,
                      subtitle:
                          '${l.mockIntroQuestions(mock.questionCount)} · '
                          '${l.mockIntroDuration(mock.minutes)}',
                      value: mock.lastScorePercent == null
                          ? null
                          : l.mockLastScore(mock.lastScorePercent!),
                      locked: mock.locked,
                      lockLabel: l.lockedWatchAd,
                      onTap: mock.locked
                          ? () => onUnlockContent(mock.id, mock.title)
                          : () => onOpenMock(mock.id),
                    ),
                ],
              ),
            ),
          AppSection(
            child: InsetGroup(
              children: [
                InsetRow(
                  title: l.examSimulator,
                  subtitle: l.examSimulatorSub,
                  icon: Icons.school_outlined,
                  locked: state.simulatorLocked,
                  lockLabel: l.lockedWatchAd,
                  onTap: state.simulatorLocked
                      ? () => onUnlockContent('exam_simulator', l.examSimulator)
                      : onOpenSimulator,
                ),
                InsetRow(
                  title: l.examDayMode,
                  subtitle: l.examDayModeSub,
                  icon: Icons.event_available_outlined,
                  locked: state.examDayLocked,
                  lockLabel: l.lockedWatchAd,
                  onTap: state.examDayLocked
                      ? () => onUnlockContent('exam_day_mode', l.examDayMode)
                      : onOpenExamDayMode,
                ),
              ],
            ),
          ),
          if (state.adVisible)
            const AdBannerSlot(
              visible: true,
              compact: true,
              margin: EdgeInsets.only(top: AppSpace.base),
            ),
          const Gap.base(),
          Text(
            l.readinessDisclaimer,
            style: context.text.caption.copyWith(color: c.textTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Mocks in their list order, grouped by band-range label (Band 4–5 … Band 7–8).
Map<String, List<MockItemViewState>> _groupByLevel(
  List<MockItemViewState> mocks,
) {
  final groups = <String, List<MockItemViewState>>{};
  for (final mock in mocks) {
    groups.putIfAbsent(mock.levelCode ?? CefrLevel.a1.code, () => []).add(mock);
  }
  return groups;
}
