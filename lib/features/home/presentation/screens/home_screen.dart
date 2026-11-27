import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/indicators.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/providers/providers.dart';
import '../../../books/presentation/books_page.dart';
import '../state/home_view_state.dart';

/// Home answers one question: what should I do right now?
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onStartDailyChallenge,
    required this.onContinueSession,
    required this.onOpenMock,
    required this.onOpenSkills,
    required this.onOpenTopic,
    required this.onOpenTopics,
    required this.onOpenStudyGuide,
    required this.onOpenSaved,
    required this.onOpenMistakes,
    required this.onOpenCountdown,
    required this.onOpenStats,
    required this.onOpenSearch,
    this.onOpenListening,
    this.onOpenWriting,
    this.onOpenSpeaking,
    this.onOpenBooks,
    this.onOpenBook,
  });

  final HomeViewState state;
  final VoidCallback onStartDailyChallenge;
  final VoidCallback onContinueSession;
  final VoidCallback onOpenMock;
  final VoidCallback onOpenSkills;
  final ValueChanged<String> onOpenTopic;
  final VoidCallback onOpenTopics;
  final VoidCallback onOpenStudyGuide;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenMistakes;
  final VoidCallback onOpenCountdown;
  final VoidCallback onOpenStats;
  final VoidCallback onOpenSearch;
  final VoidCallback? onOpenListening;
  final VoidCallback? onOpenWriting;
  final VoidCallback? onOpenSpeaking;
  final VoidCallback? onOpenBooks;
  final ValueChanged<IeltsBook>? onOpenBook;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      showBanner: false,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.s,
          bottom: AppSpace.xxl,
        ),
        children: [
          BrandHeader(
            examName: l.examName,
            year: l.examYear,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.streakDays > 0) ...[
                  StreakPill(
                    days: state.streakDays,
                    label: l.streakDays(state.streakDays),
                    justIncremented: state.streakJustIncremented,
                    compact: true,
                  ),
                  const SizedBox(width: AppSpace.xs),
                ],
                IconActionButton(
                  icon: Icons.search_rounded,
                  semanticLabel: l.actionSearch,
                  onPressed: onOpenSearch,
                ),
              ],
            ),
          ),
          const Gap.l(),
          Semantics(
            header: true,
            child: Text(_headline(l), style: context.text.titleXL),
          ),
          const Gap.base(),
          // Design: no zero progress bars for brand-new users.
          if (!state.isFirstRun) ...[
            TodayStrip(
              title: l.homeTodayTitle,
              citizenshipLabel: l.homeTodayCitizenship,
              citizenshipDone: state.citizenshipDone,
              citizenshipGoal: state.citizenshipGoal,
              languageLabel: state.skillsGoal == null
                  ? null
                  : l.homeTodaySkills,
              languageDone: state.skillsDone,
              languageGoal: state.skillsGoal,
            ),
            const Gap.base(),
          ],
          _primaryAction(context, l),
          const Gap.l(),
          AppSection(
            title: 'IELTS 4 Core Skills',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _IeltsModuleCard(
                        title: 'Listening',
                        subtitle: '4 parts · Audio',
                        icon: Icons.headphones_rounded,
                        onTap: onOpenListening ?? onOpenSkills,
                      ),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: _IeltsModuleCard(
                        title: 'Reading',
                        subtitle: 'Passages · Band 7+',
                        icon: Icons.menu_book_rounded,
                        onTap: onOpenTopics,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.m),
                Row(
                  children: [
                    Expanded(
                      child: _IeltsModuleCard(
                        title: 'Writing',
                        subtitle: 'Task 1 & Task 2',
                        icon: Icons.edit_note_rounded,
                        onTap: onOpenWriting ?? onOpenSkills,
                      ),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: _IeltsModuleCard(
                        title: 'Speaking',
                        subtitle: 'Parts 1–3 · Cue cards',
                        icon: Icons.record_voice_over_rounded,
                        onTap: onOpenSpeaking ?? onOpenSkills,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Gap.m(),
          Row(
            children: [
              Expanded(
                child: QuickActionTile(
                  label: l.homeMockExam,
                  icon: Icons.assignment_outlined,
                  onTap: onOpenMock,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: QuickActionTile(
                  label: l.homeSkillsBasics,
                  icon: Icons.translate_rounded,
                  onTap: onOpenSkills,
                ),
              ),
            ],
          ),
          if (state.adVisible)
            const AdBannerSlot(
              visible: true,
              compact: true,
              margin: EdgeInsets.only(top: AppSpace.base),
            ),
          if (onOpenBook != null)
            AppSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('IELTS Study Books', style: context.text.title),
                      if (onOpenBooks != null)
                        TextButton(
                          onPressed: onOpenBooks,
                          child: const Text('See all'),
                        ),
                    ],
                  ),
                  const Gap.s(),
                  SizedBox(
                    height: 240,
                    child: Consumer(
                      builder: (context, ref, _) {
                        ref.watch(adUnlockEpochProvider);
                        return ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: kAllIeltsBooks.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: AppSpace.m),
                          itemBuilder: (context, index) {
                            final book = kAllIeltsBooks[index];
                            return SizedBox(
                              width: 152,
                              child: BookCoverCard(
                                book: book,
                                locked: isIeltsBookLocked(ref, book),
                                onTap: () => onOpenBook!(book),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          AppSection(
            child: InsetGroup(
              children: [
                InsetRow(
                  title: l.homeStudyGuide,
                  subtitle: l.studyGuideNote,
                  icon: Icons.auto_stories_outlined,
                  onTap: onOpenStudyGuide,
                ),
              ],
            ),
          ),
          if (state.isFirstRun)
            AppSection(
              child: AppButton.secondary(
                label: l.homeBrowseTopics,
                onPressed: onOpenTopics,
                expand: true,
              ),
            ),
          if (state.recommendation != null)
            AppSection(
              child: _RecommendationCard(
                recommendation: state.recommendation!,
                onTap: () => onOpenTopic(state.recommendation!.topicId),
              ),
            ),
          if (state.readiness != null)
            AppSection(
              title: l.homeYourPreparation,
              child: ReadinessMeter(
                percent: state.readiness!.percent,
                band: state.readiness!.band,
                title: l.readinessTitle,
                bandLabel: switch (state.readiness!.band) {
                  ReadinessBand.strong => l.readinessStrong,
                  ReadinessBand.keepPracticing => l.readinessKeepPracticing,
                  ReadinessBand.morePractice => l.readinessMorePractice,
                },
                disclaimer: l.readinessDisclaimer,
                onTap: onOpenStats,
              ),
            ),
          if (state.mistakeCount > 0 || state.savedCount > 0)
            AppSection(
              child: Row(
                children: [
                  if (state.mistakeCount > 0)
                    Expanded(
                      child: QuickActionTile(
                        label: l.practiceMistakes,
                        icon: Icons.replay_rounded,
                        detail: l.practiceMistakesSub(state.mistakeCount),
                        onTap: onOpenMistakes,
                      ),
                    ),
                  if (state.mistakeCount > 0 && state.savedCount > 0)
                    const SizedBox(width: AppSpace.m),
                  if (state.savedCount > 0)
                    Expanded(
                      child: QuickActionTile(
                        label: l.practiceSaved,
                        icon: Icons.bookmark_border_rounded,
                        detail: l.practiceSavedSub(state.savedCount),
                        onTap: onOpenSaved,
                      ),
                    ),
                ],
              ),
            ),
          if (state.daysUntilExam != null)
            AppSection(
              child: _CountdownRow(
                days: state.daysUntilExam!,
                label: l.countdownDaysLabel,
                onTap: onOpenCountdown,
              ),
            ),
        ],
      ),
    );
  }

  Widget _primaryAction(BuildContext context, AppL10n l) {
    if (state.isFirstRun) {
      return HeroActionCard(
        title: l.homeStartFirst,
        subtitle: l.homeStartFirstBody,
        actionLabel: l.actionStart,
        onTap: onStartDailyChallenge,
      );
    }

    final resume = state.continueSession;
    if (resume != null) {
      String subtitle;
      if (resume.isMock) {
        final min = resume.minutesRemaining ?? 0;
        subtitle = resume.isPaused
            ? '${resume.title} · ${l.mockPausedTitle} · $min min left'
            : '${resume.title} · ${resume.answered}/${resume.total} · $min min left';
      } else {
        subtitle = resume.title;
      }
      return HeroActionCard(
        title: resume.isPaused ? l.actionResume : l.homeContinuePractice,
        subtitle: subtitle,
        actionLabel: resume.isPaused ? l.actionResume : l.actionContinue,
        progress: resume.progress,
        onTap: onContinueSession,
      );
    }

    final daily = state.dailyChallenge;
    if (daily != null && !daily.completed) {
      return HeroActionCard(
        title: l.homeTodaysChallenge,
        subtitle: l.homeTodaysChallengeSub(
          daily.questionCount,
          daily.estimatedMinutes,
        ),
        actionLabel: l.actionStart,
        onTap: onStartDailyChallenge,
      );
    }

    return HeroActionCard(
      title: l.homeQuickPractice,
      subtitle: l.practiceQuickSub(5),
      actionLabel: l.actionStart,
      onTap: onStartDailyChallenge,
    );
  }

  String _headline(AppL10n l) {
    if (state.isFirstRun) return l.homeHeadlineFirst;
    if (state.goalMet) return l.homeHeadlineTodayDone;
    final readiness = state.readiness;
    if (readiness != null && readiness.band == ReadinessBand.strong) {
      return l.homeHeadlineStrong(readiness.percent);
    }
    final rec = state.recommendation;
    if (rec != null) return l.homeHeadlineWeakTopic(rec.topicTitle);
    return l.homeHeadlineTodayReady;
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.recommendation,
    required this.onTap,
  });

  final RecommendationViewState recommendation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    return Semantics(
      button: true,
      label: l.homeRecommendation(recommendation.topicTitle),
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          borderRadius: AppRadius.lgAll,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.lgAll,
            child: Container(
              padding: const EdgeInsets.all(AppSpace.base),
              decoration: BoxDecoration(
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: c.separator),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.warningSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.center_focus_strong_rounded,
                      size: 20,
                      color: c.warning,
                    ),
                  ),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.homeRecommendation(recommendation.topicTitle),
                          style: context.text.bodyStrong,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          l.homeRecommendationReason(
                            recommendation.accuracyPercent,
                          ),
                          style: context.text.caption.copyWith(
                            color: c.textTertiary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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

class _CountdownRow extends StatelessWidget {
  const _CountdownRow({
    required this.days,
    required this.label,
    required this.onTap,
  });

  final int days;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: '$days $label',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.event_outlined,
                  size: 16,
                  color: c.textTertiary,
                ),
                const SizedBox(width: AppSpace.s),
                Text(
                  '$days $label',
                  style: context.text.caption.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IeltsModuleCard extends StatelessWidget {
  const _IeltsModuleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.lgAll,
            side: BorderSide(color: c.separator),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: AppRadius.mdAll,
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, size: 22, color: c.primary),
                  ),
                  const Gap.m(),
                  Text(
                    title,
                    style: context.text.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap.xs(),
                  Text(
                    subtitle,
                    style: context.text.caption.copyWith(
                      color: c.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
