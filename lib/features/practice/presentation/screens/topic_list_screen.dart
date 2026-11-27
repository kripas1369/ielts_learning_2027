import 'package:flutter/material.dart';

import '../../../../core/presentation/ui_status.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/inputs.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/practice_view_state.dart';

enum TopicFilter { all, weak, unseen }

/// Every topic, with filters that mean something: weak areas and unseen.
class TopicListScreen extends StatelessWidget {
  const TopicListScreen({
    super.key,
    required this.topics,
    required this.filter,
    required this.onFilterChanged,
    required this.onOpenTopic,
    required this.onOpenPaywall,
    this.status = UiStatus.data,
  });

  final List<TopicItemViewState> topics;
  final TopicFilter filter;
  final ValueChanged<TopicFilter> onFilterChanged;
  final ValueChanged<String> onOpenTopic;
  final VoidCallback onOpenPaywall;
  final UiStatus status;

  List<TopicItemViewState> get _visible => switch (filter) {
    TopicFilter.all => topics,
    TopicFilter.weak => topics.where((t) => t.isWeak && !t.locked).toList(),
    TopicFilter.unseen => topics.where((t) => t.answeredCount == 0).toList(),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final visible = _visible;

    return AppScaffold(
      title: l.practiceByTopic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilterChipRow(
            chips: [
              AppFilterChip(
                id: TopicFilter.all.name,
                label: l.filterAll,
                selected: filter == TopicFilter.all,
              ),
              AppFilterChip(
                id: TopicFilter.weak.name,
                label: l.filterWeak,
                selected: filter == TopicFilter.weak,
              ),
              AppFilterChip(
                id: TopicFilter.unseen.name,
                label: l.filterUnseen,
                selected: filter == TopicFilter.unseen,
              ),
            ],
            onToggle: (id) => onFilterChanged(
              TopicFilter.values.firstWhere((f) => f.name == id),
            ),
          ),
          const Gap.base(),
          Expanded(
            child: status == UiStatus.loading
                ? const SingleChildScrollView(child: SkeletonList())
                : visible.isEmpty
                ? EmptyState(
                    icon: Icons.list_alt_rounded,
                    title: l.emptyTopicsTitle,
                    body: l.emptyTopicsBody,
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: AppSpace.xxl),
                    children: [
                      InsetGroup(
                        children: [
                          for (final topic in visible)
                            TopicRow(
                              title: topic.title,
                              detail: l.topicQuestionCount(
                                topic.questionCount,
                              ),
                              progress: topic.progress,
                              accuracyLabel: topic.accuracyPercent == null
                                  ? null
                                  : l.topicAccuracy(topic.accuracyPercent!),
                              locked: topic.locked,
                              lockLabel: l.lockedPremium,
                              onTap: topic.locked
                                  ? onOpenPaywall
                                  : () => onOpenTopic(topic.id),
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
