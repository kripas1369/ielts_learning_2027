import 'package:flutter/material.dart';

import '../../../../core/presentation/ui_status.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/stats_view_state.dart';

/// Statistics that inform rather than flatter.
class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.state,
    required this.onOpenTopic,
    required this.onOpenAchievements,
    required this.onOpenHistory,
    required this.onOpenSummary,
    required this.onOpenPaywall,
    required this.onStartPractice,
    this.onOpenVocabulary,
    this.progressSection,
  });

  final StatsViewState state;
  final ValueChanged<String> onOpenTopic;
  final VoidCallback onOpenAchievements;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenSummary;
  final VoidCallback onOpenPaywall;
  final VoidCallback onStartPractice;
  final VoidCallback? onOpenVocabulary;

  /// Extra progress block (band tiers and next steps), shown first.
  final Widget? progressSection;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    if (state.status == UiStatus.loading) {
      return AppScaffold(
        title: l.statsTitle,
        largeTitle: true,
        child: const SingleChildScrollView(child: SkeletonList(count: 6)),
      );
    }

    if (!state.hasData) {
      return AppScaffold(
        title: l.statsTitle,
        largeTitle: true,
        child: EmptyState(
          icon: Icons.insights_outlined,
          title: l.emptyStatsTitle,
          body: l.emptyStatsBody,
          actionLabel: l.actionStart,
          onAction: onStartPractice,
        ),
      );
    }

    final unlocked = state.achievements.where((a) => a.unlocked).length;

    return AppScaffold(
      title: l.statsTitle,
      largeTitle: true,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          ?progressSection,
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '${state.overallAccuracy}%',
                  label: l.statsOverallAccuracy,
                  tone: state.overallAccuracy >= 70 ? c.success : c.warning,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${state.questionsAnswered}',
                  label: l.statsQuestionsAnswered,
                ),
              ),
            ],
          ),
          const Gap.m(),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '${state.currentStreak}',
                  label: l.statsCurrentStreak,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${state.studyDays}',
                  label: l.statsStudyDays,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${state.mockCount}',
                  label: l.statsMockExams,
                ),
              ),
            ],
          ),
          AppSection(
            title: l.statsTopicPerformance,
            child: Column(
              children: [
                for (final topic in state.topics)
                  StatBar(
                    label: topic.title,
                    percent: topic.percent,
                    weak: topic.weak,
                    onTap: () => onOpenTopic(topic.title),
                  ),
              ],
            ),
          ),
          if (state.vocabTotal > 0)
            AppSection(
              title: l.statsVocabulary,
              child: Material(
                color: c.surface,
                borderRadius: AppRadius.lgAll,
                child: InkWell(
                  borderRadius: AppRadius.lgAll,
                  onTap: onOpenVocabulary,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpace.base),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.lgAll,
                      border: Border.all(color: c.separator),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.skillsWordsOf(
                                  state.vocabLearned,
                                  state.vocabTotal,
                                ),
                                style: context.text.bodyStrong,
                              ),
                            ),
                            if (onOpenVocabulary != null)
                              Icon(
                                Icons.chevron_right_rounded,
                                color: c.textTertiary,
                              ),
                          ],
                        ),
                        const Gap.m(),
                        AppProgressBar(
                          value: state.vocabLearned / state.vocabTotal,
                          color: c.success,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          AppSection(
            child: InsetGroup(
              children: [
                InsetRow(
                  title: l.statsAchievements,
                  icon: Icons.emoji_events_outlined,
                  value: '$unlocked/${state.achievements.length}',
                  onTap: onOpenAchievements,
                ),
                InsetRow(
                  title: l.weeklySummaryTitle,
                  icon: Icons.calendar_view_week_outlined,
                  onTap: onOpenSummary,
                ),
                InsetRow(
                  title: l.statsHistory,
                  icon: Icons.history_rounded,
                  onTap: onOpenHistory,
                ),
              ],
            ),
          ),
          if (!state.isPremium)
            AppSection(
              child: InlineNotice(
                text: l.statsAdvancedLocked,
                icon: Icons.lock_outline,
                tone: AppBadgeToneLike.info,
              ),
            ),
        ],
      ),
    );
  }
}

/// F3 — vocabulary progress by category with focus recommendation.
class VocabularyProgressScreen extends StatelessWidget {
  const VocabularyProgressScreen({
    super.key,
    required this.state,
    required this.onPracticeCategory,
  });

  final VocabProgressDetailViewState state;
  final ValueChanged<String> onPracticeCategory;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    if (state.status == UiStatus.loading) {
      return AppScaffold(
        title: l.statsVocabDetailTitle,
        child: const SingleChildScrollView(child: SkeletonList(count: 8)),
      );
    }

    return AppScaffold(
      title: l.statsVocabDetailTitle,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '${state.learned}',
                  label: l.statsVocabLearned,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${state.mastered}',
                  label: l.statsVocabMastered,
                  tone: c.success,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${state.learning}',
                  label: l.statsVocabLearning,
                ),
              ),
            ],
          ),
          const Gap.m(),
          MetricTile(
            value: '${state.accuracyPercent}%',
            label: l.statsVocabAccuracy,
          ),
          if (state.focusCategoryTitle != null) ...[
            const Gap.l(),
            InlineNotice(
              text: l.statsVocabFocus(state.focusCategoryTitle!),
              icon: Icons.lightbulb_outline_rounded,
              tone: AppBadgeToneLike.info,
            ),
          ],
          AppSection(
            title: l.statsVocabCategories,
            child: Column(
              children: [
                for (final category in state.categories)
                  StatBar(
                    label: category.title,
                    percent: (category.progress * 100).round(),
                    weak: category.progress < 0.4 && category.total > 0,
                    onTap: () => onPracticeCategory(category.id),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Achievement grid. Locked entries stay visible so progress feels honest.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.achievements});

  final List<AchievementViewState> achievements;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      title: l.achievementsTitle,
      child: GridView.builder(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: context.isTablet ? 3 : 2,
          mainAxisSpacing: AppSpace.m,
          crossAxisSpacing: AppSpace.m,
          childAspectRatio: 1.05,
        ),
        itemCount: achievements.length,
        itemBuilder: (context, i) {
          final achievement = achievements[i];
          final (title, description) = _copy(l, achievement.id);
          return AchievementTile(
            title: title,
            description: description,
            icon: _icon(achievement.id),
            unlocked: achievement.unlocked,
            lockedLabel: l.achievementLocked,
          );
        },
      ),
    );
  }

  (String, String) _copy(AppL10n l, AchievementId id) => switch (id) {
    AchievementId.firstPractice => (
      l.achievementFirstPractice,
      l.achievementFirstPracticeDesc,
    ),
    AchievementId.hundredQuestions => (
      l.achievement100Questions,
      l.achievement100QuestionsDesc,
    ),
    AchievementId.fiveHundredQuestions => (
      l.achievement500Questions,
      l.achievement500QuestionsDesc,
    ),
    AchievementId.firstMock => (
      l.achievementFirstMock,
      l.achievementFirstMockDesc,
    ),
    AchievementId.perfectScore => (
      l.achievementPerfectScore,
      l.achievementPerfectScoreDesc,
    ),
    AchievementId.streak7 => (
      l.achievementStreak7,
      l.achievementStreak7Desc,
    ),
    AchievementId.streak30 => (
      l.achievementStreak30,
      l.achievementStreak30Desc,
    ),
    AchievementId.topicMaster => (
      l.achievementTopicMaster,
      l.achievementTopicMasterDesc,
    ),
    AchievementId.examReady => (
      l.achievementExamReady,
      l.achievementExamReadyDesc,
    ),
  };

  IconData _icon(AchievementId id) => switch (id) {
    AchievementId.firstPractice => Icons.flag_outlined,
    AchievementId.hundredQuestions => Icons.filter_1_rounded,
    AchievementId.fiveHundredQuestions => Icons.filter_5_rounded,
    AchievementId.firstMock => Icons.assignment_turned_in_outlined,
    AchievementId.perfectScore => Icons.star_rounded,
    AchievementId.streak7 => Icons.local_fire_department_rounded,
    AchievementId.streak30 => Icons.whatshot_rounded,
    AchievementId.topicMaster => Icons.workspace_premium_outlined,
    AchievementId.examReady => Icons.verified_outlined,
  };
}

/// Weekly and monthly review, written as sentences, not dashboards.
class PeriodSummaryScreen extends StatelessWidget {
  const PeriodSummaryScreen({
    super.key,
    required this.summary,
    required this.onDone,
  });

  final PeriodSummaryViewState summary;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final delta = summary.deltaPercent;

    final sentence = delta == null || delta == 0
        ? l.summarySteady
        : (delta > 0
              ? l.summaryImprovement(delta)
              : l.summaryDecline(delta.abs()));

    return AppScaffold(
      title: summary.title,
      leadingStyle: AppBarLeading.close,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          Text(sentence, style: context.text.titleXL),
          const Gap.xl(),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '${summary.questions}',
                  label: l.summaryQuestions,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${summary.accuracy}%',
                  label: l.statsOverallAccuracy,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${summary.studyDays}',
                  label: l.summaryStudyDays,
                ),
              ),
            ],
          ),
          if (summary.strongTopic != null)
            AppSection(
              title: l.strongTopics,
              child: InsetGroup(
                children: [InsetRow(title: summary.strongTopic!)],
              ),
            ),
          if (summary.weakTopic != null)
            AppSection(
              title: l.weakTopics,
              child: InsetGroup(
                children: [
                  InsetRow(
                    title: summary.weakTopic!,
                    icon: Icons.priority_high_rounded,
                    iconTint: c.warning,
                  ),
                ],
              ),
            ),
          AppSection(
            child: Text(
              l.resultWordsPracticed(summary.wordsLearned),
              style: context.text.caption.copyWith(color: c.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}
