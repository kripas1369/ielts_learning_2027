import 'package:flutter/material.dart';

import '../../../../core/presentation/ui_status.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/skills_view_state.dart';
import '../state/mastery_labels.dart';

/// Skills Basics: a real language module, not a bolt-on word list.
class SkillsDashboardScreen extends StatelessWidget {
  const SkillsDashboardScreen({
    super.key,
    required this.state,
    required this.onPlayAudio,
    required this.onOpenWord,
    required this.onToggleSaveWord,
    required this.onStartMode,
    required this.onOpenCategory,
    required this.onOpenAllCategories,
    required this.onOpenSearch,
    required this.onOpenPaywall,
    this.onOpenCourses,
    this.onOpenArticles,
    this.onOpenBuilder,
    this.onOpenListening,
    this.onOpenWriting,
    this.onOpenSpeaking,
    this.onOpenUnit,
    this.onStartRevision,
  });

  final SkillsDashboardViewState state;
  final ValueChanged<String> onPlayAudio;
  final ValueChanged<String> onOpenWord;
  final ValueChanged<String> onToggleSaveWord;
  final ValueChanged<SkillsMode> onStartMode;
  final ValueChanged<String> onOpenCategory;
  final VoidCallback onOpenAllCategories;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenPaywall;

  /// Phase 2 entry points. Hidden when not supplied (e.g. in the demo app).
  final VoidCallback? onOpenCourses;
  final VoidCallback? onOpenArticles;
  final VoidCallback? onOpenBuilder;
  final VoidCallback? onOpenListening;
  final VoidCallback? onOpenWriting;
  final VoidCallback? onOpenSpeaking;

  /// Opens a course unit by id (the today card's Continue action).
  final ValueChanged<String>? onOpenUnit;
  final VoidCallback? onStartRevision;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final word = state.wordOfDay;

    if (state.status == UiStatus.loading) {
      return AppScaffold(
        title: l.skillsModuleTitle,
        largeTitle: true,
        child: const SingleChildScrollView(child: SkeletonList(count: 7)),
      );
    }

    return AppScaffold(
      title: l.skillsModuleTitle,
      largeTitle: true,
      showBanner: false,
      actions: [
        IconActionButton(
          icon: Icons.search_rounded,
          semanticLabel: l.actionSearch,
          onPressed: onOpenSearch,
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: MiniProgress(
                  label: l.skillsTodayTitle,
                  done: state.todayDone,
                  goal: state.todayGoal,
                  color: c.success,
                ),
              ),
              const SizedBox(width: AppSpace.base),
              Flexible(
                child: Text(
                  l.skillsWordsOf(state.learnedWords, state.totalWords),
                  style: context.text.caption.copyWith(color: c.textTertiary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const Gap.base(),
          _TodayCard(
            state: state,
            onOpenUnit: onOpenUnit,
            onStartRevision: onStartRevision,
            onOpenPaywall: onOpenPaywall,
          ),
          const Gap.base(),
          VocabHeroCard(
            term: word.term,
            gloss: word.gloss,
            audioAvailable: word.audioAvailable,
            audioPlaying: false,
            listenLabel: l.wordListen,
            onPlayAudio: () => onPlayAudio(word.id),
            pronunciation: word.pronunciation,
            pronunciationLabel: l.wordPronunciation,
            plural: word.plural,
            levelBadge: word.cefrLevel,
            exampleTerm: word.exampleTerm,
            exampleGloss: word.exampleGloss,
            exampleEn: word.exampleEn,
            exampleLabel: l.wordExample,
            masteryLabel: masteryLabel(l, word.mastery),
            masteryValue: word.mastery.fraction,
            saved: word.saved,
            saveLabel: word.saved ? l.wordSaved : l.wordSave,
            onToggleSave: () => onToggleSaveWord(word.id),
          ),
          const Gap.m(),
          AppButton.secondary(
            label: l.wordPractice,
            icon: Icons.school_outlined,
            onPressed: () => onOpenWord(word.id),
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
                  title: l.modeFlashcards,
                  subtitle: l.modeFlashcardsSub,
                  icon: Icons.style_outlined,
                  onTap: () => onStartMode(SkillsMode.flashcards),
                ),
                InsetRow(
                  title: l.modeQuiz,
                  subtitle: l.modeQuizSub,
                  icon: Icons.quiz_outlined,
                  onTap: () => onStartMode(SkillsMode.quiz),
                ),
                InsetRow(
                  title: l.modeListening,
                  subtitle: l.modeListeningSub,
                  icon: Icons.hearing_outlined,
                  onTap: () => onStartMode(SkillsMode.listening),
                ),
                InsetRow(
                  title: l.modeSpelling,
                  subtitle: l.modeSpellingSub,
                  icon: Icons.keyboard_outlined,
                  locked: state.spellingLocked,
                  lockLabel: l.lockedWatchAd,
                  onTap: () => onStartMode(SkillsMode.spelling),
                ),
                InsetRow(
                  title: l.modePhrases,
                  subtitle: l.modePhrasesSub,
                  icon: Icons.chat_bubble_outline_rounded,
                  onTap: () => onStartMode(SkillsMode.phrases),
                ),
              ],
            ),
          ),
          if (onOpenCourses != null ||
              onOpenArticles != null ||
              onOpenBuilder != null ||
              onOpenListening != null ||
              onOpenWriting != null ||
              onOpenSpeaking != null)
            AppSection(
              child: InsetGroup(
                children: [
                  if (onOpenCourses != null)
                    InsetRow(
                      title: l.hubCourses,
                      subtitle: l.hubCoursesSub,
                      icon: Icons.menu_book_outlined,
                      onTap: onOpenCourses,
                    ),
                  if (onOpenArticles != null)
                    InsetRow(
                      title: l.hubArticles,
                      subtitle: l.hubArticlesSub,
                      icon: Icons.article_outlined,
                      onTap: onOpenArticles,
                    ),
                  if (onOpenBuilder != null)
                    InsetRow(
                      title: l.hubBuilder,
                      subtitle: l.hubBuilderSub,
                      icon: Icons.swap_horiz_rounded,
                      onTap: onOpenBuilder,
                    ),
                  if (onOpenListening != null)
                    InsetRow(
                      title: l.hubListening,
                      subtitle: l.hubListeningSub,
                      icon: Icons.headphones_rounded,
                      onTap: onOpenListening,
                    ),
                  if (onOpenWriting != null)
                    InsetRow(
                      title: l.hubWriting,
                      subtitle: l.hubWritingSub,
                      icon: Icons.edit_note_rounded,
                      onTap: onOpenWriting,
                    ),
                  if (onOpenSpeaking != null)
                    InsetRow(
                      title: l.hubSpeaking,
                      subtitle: l.hubSpeakingSub,
                      icon: Icons.record_voice_over_outlined,
                      onTap: onOpenSpeaking,
                    ),
                ],
              ),
            ),
          AppSection(
            child: InsetGroup(
              children: [
                InsetRow(
                  title: l.modeSmartReview,
                  subtitle: l.modeSmartReviewSub,
                  icon: Icons.autorenew_rounded,
                  value: '${state.dueForReview}',
                  locked: state.smartReviewLocked,
                  lockLabel: l.lockedWatchAd,
                  onTap: () => onStartMode(SkillsMode.smartReview),
                ),
                InsetRow(
                  title: l.modeMyWords,
                  icon: Icons.bookmark_border_rounded,
                  value: '${state.savedWords}',
                  onTap: () => onStartMode(SkillsMode.myWords),
                ),
                InsetRow(
                  title: l.modeDifficult,
                  icon: Icons.trending_down_rounded,
                  value: '${state.difficultWords}',
                  onTap: () => onStartMode(SkillsMode.difficult),
                ),
              ],
            ),
          ),
          AppSection(
            title: l.skillsCategories,
            trailing: TextButton(
              onPressed: onOpenAllCategories,
              child: Text(l.actionSeeAll),
            ),
            child: InsetGroup(
              children: [
                for (final category in state.categories.take(4))
                  TopicRow(
                    title: category.title,
                    detail: '${category.learnedCount}/${category.wordCount}',
                    progress: category.progress,
                    locked: category.locked,
                    lockLabel: l.lockedPremium,
                    onTap: category.locked
                        ? onOpenPaywall
                        : () => onOpenCategory(category.id),
                  ),
              ],
            ),
          ),
          const Gap.l(),
          Text(
            l.pronunciationCaveat,
            style: context.text.caption.copyWith(color: c.textTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

enum SkillsMode {
  flashcards,
  quiz,
  listening,
  spelling,
  phrases,
  smartReview,
  myWords,
  difficult,
}

/// Today: current CEFR level, where to continue, and the daily revision.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.state,
    required this.onOpenUnit,
    required this.onStartRevision,
    required this.onOpenPaywall,
  });

  final SkillsDashboardViewState state;
  final ValueChanged<String>? onOpenUnit;
  final VoidCallback? onStartRevision;
  final VoidCallback onOpenPaywall;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final level = state.cefrLevel ?? 'Band 4–5';
    final unitId = state.continueUnitId;
    final hasRevision = state.revisionToday > 0;

    return AppSection(
      title: l.todayTitle,
      padTop: false,
      child: InsetGroup(
        children: [
          InsetRow(
            title: l.todayLevel(level),
            subtitle: unitId == null
                ? l.todayAllUnitsDone
                : l.todayContinue(state.continueUnitTitle ?? ''),
            icon: Icons.flag_outlined,
            trailing: AppBadge(label: level, tone: AppBadgeTone.primary),
            onTap: unitId == null || onOpenUnit == null
                ? null
                : () => onOpenUnit!(unitId),
          ),
          InsetRow(
            title: hasRevision
                ? l.todayRevisionDue(state.revisionToday)
                : l.todayRevisionNone,
            subtitle: hasRevision ? l.todayStartRevision : null,
            icon: Icons.autorenew_rounded,
            value: state.dueForReview > 0 ? '${state.dueForReview}' : null,
            locked: hasRevision && state.smartReviewLocked,
            lockLabel: l.lockedWatchAd,
            onTap: !hasRevision ? null : onStartRevision,
          ),
        ],
      ),
    );
  }
}
