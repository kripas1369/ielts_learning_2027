import 'package:flutter/material.dart';

import '../../../../core/presentation/ui_status.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/practice_view_state.dart';

/// Practice hub: one strong recommendation, then every other way in.
class PracticeHubScreen extends StatelessWidget {
  const PracticeHubScreen({
    super.key,
    required this.state,
    required this.onSmartPractice,
    required this.onResume,
    required this.onQuickSession,
    required this.onOpenTopics,
    required this.onOpenTopic,
    required this.onOpenMistakes,
    required this.onOpenSaved,
    required this.onRandomPractice,
    required this.onDifficultPractice,
    required this.onOpenSearch,
    required this.onOpenStudyGuide,
    required this.onOpenPaywall,
  });

  final PracticeHubViewState state;
  final VoidCallback onSmartPractice;
  final VoidCallback onResume;
  final VoidCallback onQuickSession;
  final VoidCallback onOpenTopics;
  final ValueChanged<String> onOpenTopic;
  final VoidCallback onOpenMistakes;
  final VoidCallback onOpenSaved;
  final VoidCallback onRandomPractice;
  final VoidCallback onDifficultPractice;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenStudyGuide;
  final VoidCallback onOpenPaywall;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      title: l.practiceHubTitle,
      largeTitle: true,
      showBanner: false,
      actions: [
        IconActionButton(
          icon: Icons.search_rounded,
          semanticLabel: l.actionSearch,
          onPressed: onOpenSearch,
        ),
      ],
      child: state.status == UiStatus.loading
          ? const SingleChildScrollView(child: SkeletonList())
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpace.xxl),
              children: [
                InlineNotice(
                  text: l.disclaimerBanner,
                  icon: Icons.info_outline_rounded,
                  tone: AppBadgeToneLike.info,
                ),
                const Gap.m(),
                if (state.resumeTitle != null) ...[
                  HeroActionCard(
                    title: l.homeContinuePractice,
                    subtitle: state.resumeTitle!,
                    actionLabel: l.actionContinue,
                    progress: state.resumeProgress,
                    onTap: onResume,
                  ),
                  const Gap.m(),
                  QuickActionTile(
                    label: l.practiceSmart,
                    icon: Icons.auto_awesome_outlined,
                    detail: l.practiceSmartSub,
                    onTap: state.isPremium ? onSmartPractice : onOpenPaywall,
                  ),
                ] else
                  HeroActionCard(
                    title: l.practiceSmart,
                    subtitle: l.practiceSmartSub,
                    actionLabel: l.actionStart,
                    icon: Icons.auto_awesome_outlined,
                    onTap: state.isPremium ? onSmartPractice : onOpenPaywall,
                  ),
                if (state.adVisible)
                  const AdBannerSlot(
                    visible: true,
                    compact: true,
                    margin: EdgeInsets.only(top: AppSpace.m),
                  ),
                AppSection(
                  child: InsetGroup(
                    children: [
                      InsetRow(
                        title: l.practiceByTopic,
                        subtitle: l.practiceByTopicSub,
                        icon: Icons.list_alt_rounded,
                        onTap: onOpenTopics,
                      ),
                      InsetRow(
                        title: l.practiceQuick,
                        subtitle: l.practiceQuickSub(
                          state.quickSessionSize,
                        ),
                        icon: Icons.bolt_outlined,
                        onTap: onQuickSession,
                      ),
                      InsetRow(
                        title: l.practiceRandom,
                        subtitle: l.practiceRandomSub,
                        icon: Icons.shuffle_rounded,
                        onTap: onRandomPractice,
                      ),
                      InsetRow(
                        title: l.practiceDifficult,
                        subtitle: l.practiceDifficultSub,
                        icon: Icons.trending_down_rounded,
                        locked: !state.isPremium,
                        lockLabel: l.lockedPremium,
                        onTap: state.isPremium
                            ? onDifficultPractice
                            : onOpenPaywall,
                      ),
                    ],
                  ),
                ),
                AppSection(
                  child: InsetGroup(
                    children: [
                      InsetRow(
                        title: l.practiceMistakes,
                        subtitle: l.practiceMistakesSub(state.mistakeCount),
                        icon: Icons.replay_rounded,
                        onTap: onOpenMistakes,
                      ),
                      InsetRow(
                        title: l.practiceSaved,
                        subtitle: l.practiceSavedSub(state.savedCount),
                        icon: Icons.bookmark_border_rounded,
                        onTap: onOpenSaved,
                      ),
                      InsetRow(
                        title: l.studyGuideTitle,
                        subtitle: l.homeStudyGuide,
                        icon: Icons.menu_book_outlined,
                        onTap: onOpenStudyGuide,
                      ),
                    ],
                  ),
                ),
                AppSection(
                  title: l.practiceAllTopics,
                  trailing: TextButton(
                    onPressed: onOpenTopics,
                    child: Text(l.actionSeeAll),
                  ),
                  child: InsetGroup(
                    children: [
                      for (final topic in state.topics.take(3))
                        TopicRow(
                          title: topic.title,
                          detail: l.topicQuestionCount(topic.questionCount),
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
                ),
              ],
            ),
    );
  }
}
