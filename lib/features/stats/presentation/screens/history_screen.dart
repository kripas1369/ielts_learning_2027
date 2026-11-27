import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/stats_view_state.dart';

/// Completed sessions, newest first. Scores are stated, not graded.
class SessionHistoryScreen extends StatelessWidget {
  const SessionHistoryScreen({
    super.key,
    required this.items,
    required this.onOpenSession,
  });

  final List<SessionHistoryItemViewState> items;
  final ValueChanged<String> onOpenSession;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      title: l.statsHistory,
      child: items.isEmpty
          ? EmptyState(
              icon: Icons.history_rounded,
              title: l.emptyHistoryTitle,
              body: l.emptyHistoryBody,
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpace.xxl),
              children: [
                InsetGroup(
                  children: [
                    for (final item in items)
                      _HistoryRow(
                        item: item,
                        onTap: () => onOpenSession(item.id),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.item, required this.onTap});

  final SessionHistoryItemViewState item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = item.percent >= 80
        ? c.success
        : (item.percent >= 60 ? c.textPrimary : c.warning);
    final badge = _KindBadgeStyle.of(item.kind, c);

    final subtitleParts = <String>[
      badge.label,
      item.dateLabel,
      if (item.total > 0) '${item.correct}/${item.total}',
      if (item.durationLabel != null) item.durationLabel!,
    ];

    return Semantics(
      button: true,
      label:
          '${badge.label}. ${item.title}. ${item.dateLabel}. ${item.percent}%',
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.base,
                vertical: AppSpace.m,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: badge.background,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(badge.icon, size: 20, color: badge.foreground),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.title,
                          style: context.text.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          subtitleParts.join(' · '),
                          style: context.text.caption.copyWith(
                            color: c.textTertiary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Text(
                    '${item.percent}%',
                    style: context.text.numberSmall.copyWith(
                      fontSize: 17,
                      color: tone,
                    ),
                  ),
                  const SizedBox(width: AppSpace.xs),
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

class _KindBadgeStyle {
  const _KindBadgeStyle({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;

  factory _KindBadgeStyle.of(HistoryKindBadge kind, dynamic c) {
    switch (kind) {
      case HistoryKindBadge.mock:
        return _KindBadgeStyle(
          label: 'Mock exam',
          icon: Icons.timer_outlined,
          foreground: c.primary as Color,
          background: c.primarySoft as Color,
        );
      case HistoryKindBadge.daily:
        return _KindBadgeStyle(
          label: 'Daily challenge',
          icon: Icons.today_rounded,
          foreground: c.primary as Color,
          background: c.primarySoft as Color,
        );
      case HistoryKindBadge.smart:
        return _KindBadgeStyle(
          label: 'Smart practice',
          icon: Icons.auto_awesome_outlined,
          foreground: c.primary as Color,
          background: c.primarySoft as Color,
        );
      case HistoryKindBadge.quick:
        return _KindBadgeStyle(
          label: 'Quick session',
          icon: Icons.bolt_outlined,
          foreground: c.primary as Color,
          background: c.primarySoft as Color,
        );
      case HistoryKindBadge.saved:
        return _KindBadgeStyle(
          label: 'Saved',
          icon: Icons.bookmark_outlined,
          foreground: c.primary as Color,
          background: c.primarySoft as Color,
        );
      case HistoryKindBadge.mistakes:
        return _KindBadgeStyle(
          label: 'Mistakes',
          icon: Icons.replay_rounded,
          foreground: c.warning as Color,
          background: c.warningSoft as Color,
        );
      case HistoryKindBadge.random:
        return _KindBadgeStyle(
          label: 'Random',
          icon: Icons.shuffle_rounded,
          foreground: c.primary as Color,
          background: c.primarySoft as Color,
        );
      case HistoryKindBadge.difficult:
        return _KindBadgeStyle(
          label: 'Difficult',
          icon: Icons.trending_down_rounded,
          foreground: c.warning as Color,
          background: c.warningSoft as Color,
        );
      case HistoryKindBadge.continueSession:
        return _KindBadgeStyle(
          label: 'Resumed',
          icon: Icons.play_arrow_rounded,
          foreground: c.primary as Color,
          background: c.primarySoft as Color,
        );
      case HistoryKindBadge.topic:
        return _KindBadgeStyle(
          label: 'Topic',
          icon: Icons.list_alt_rounded,
          foreground: c.primary as Color,
          background: c.primarySoft as Color,
        );
    }
  }
}

/// Everything known about one topic: accuracy, coverage and a way in.
class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.title,
    required this.accuracyPercent,
    required this.answeredCount,
    required this.questionCount,
    required this.mistakeCount,
    required this.onPractice,
    required this.onReviewMistakes,
  });

  final String title;
  final int accuracyPercent;
  final int answeredCount;
  final int questionCount;
  final int mistakeCount;
  final VoidCallback onPractice;
  final VoidCallback onReviewMistakes;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final weak = accuracyPercent < 60;

    return AppScaffold(
      title: title,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          Text(
            '$accuracyPercent%',
            style: context.text.number.copyWith(
              color: weak ? c.warning : c.success,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            l.statsOverallAccuracy,
            style: context.text.body.copyWith(color: c.textSecondary),
            textAlign: TextAlign.center,
          ),
          AppSection(
            child: InsetGroup(
              children: [
                InsetRow(
                  title: l.statsQuestionsAnswered,
                  value: '$answeredCount / $questionCount',
                  icon: Icons.checklist_rounded,
                ),
                InsetRow(
                  title: l.practiceMistakes,
                  value: '$mistakeCount',
                  icon: Icons.replay_rounded,
                  onTap: mistakeCount == 0 ? null : onReviewMistakes,
                ),
              ],
            ),
          ),
          AppSection(
            child: InsetGroup(
              children: [
                InsetRow(
                  title: l.resultPracticeTopic,
                  icon: Icons.play_arrow_rounded,
                  onTap: onPractice,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
