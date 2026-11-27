import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/config/premium_access.dart';
import '../../../core/presentation/content_ui_status.dart';
import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../domain/cefr/cefr_progress.dart';
import '../../../domain/courses/course_progress.dart';
import '../../../domain/revision/daily_revision.dart';
import '../../../domain/vocab/vocab_mastery.dart';
import '../../../l10n/app_localizations.dart';
import '../../ads/presentation/unlock_ad_sheet.dart';
import '../application/skills_session_controller.dart';
import '../application/skills_audio.dart';
import 'screens/skills_dashboard_screen.dart';
import 'screens/word_detail_sheet.dart';
import 'state/skills_view_state.dart';

class SkillsHubPage extends ConsumerWidget {
  const SkillsHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(skillsHubProvider);
    final controller = ref.read(skillsSessionControllerProvider.notifier);

    return SkillsDashboardScreen(
      state: state,
      onPlayAudio: (id) {
        final word = ref.read(contentRepositoryProvider).getVocabWord(id);
        if (word != null) playTerm(ref, word.term);
      },
      onOpenWord: (id) => _openWord(context, ref, id),
      onToggleSaveWord: (id) => controller.toggleSaveWord(id),
      onStartMode: (mode) => _startMode(context, ref, mode),
      onOpenCategory: (id) =>
          context.push('${AppRoutes.skillsWords}?category=$id'),
      onOpenAllCategories: () => context.push(AppRoutes.skillsWords),
      onOpenSearch: () => context.push(AppRoutes.skillsPhrases),
      onOpenPaywall: () => context.push(AppRoutes.premium),
      onOpenCourses: () => context.push(AppRoutes.skillsCourses),
      onOpenListening: () => context.push(AppRoutes.skillsListening),
      onOpenWriting: () => context.push(AppRoutes.skillsWriting),
      onOpenSpeaking: () => context.push(AppRoutes.skillsSpeaking),
      onOpenUnit: (id) => context.push('${AppRoutes.skillsCourses}/$id'),
      onStartRevision: () => _startMode(context, ref, SkillsMode.smartReview),
    );
  }

  Future<void> _startMode(
    BuildContext context,
    WidgetRef ref,
    SkillsMode mode,
  ) async {
    if (mode == SkillsMode.phrases) {
      context.push(AppRoutes.skillsPhrases);
      return;
    }
    final ads = ref.read(adServiceProvider);
    final purchased = ref.read(premiumServiceProvider).purchasedPremium;
    final l = AppL10n.of(context);
    if (mode == SkillsMode.spelling &&
        ads.isSpellingLocked(purchasedPremium: purchased)) {
      final ok = await showAdUnlockSheet(
        context: context,
        ref: ref,
        contentId: AdConfig.spellingId,
        contentTitle: l.modeSpelling,
      );
      if (!ok || !context.mounted) return;
    } else if (mode == SkillsMode.smartReview &&
        ads.isSmartReviewLocked(purchasedPremium: purchased)) {
      final ok = await showAdUnlockSheet(
        context: context,
        ref: ref,
        contentId: AdConfig.smartReviewId,
        contentTitle: l.modeSmartReview,
      );
      if (!ok || !context.mounted) return;
    }
    context.push('${AppRoutes.skillsSession}/${mode.name}');
  }

  Future<void> _openWord(BuildContext context, WidgetRef ref, String id) async {
    final content = ref.read(contentRepositoryProvider);
    final progress = ref.read(progressRepositoryProvider);
    final word = content.getVocabWord(id);
    if (word == null) return;
    final category = content
        .getVocabCategories()
        .where((c) => c.id == word.categoryId)
        .firstOrNull;
    final p = progress.getVocabProgress(word.id);
    await showWordDetailSheet(
      context: context,
      word: VocabWordViewState(
        id: word.id,
        term: word.term,
        gloss: word.gloss,
        mastery: masteryFor(p),
        pronunciation: word.pronunciation,
        plural: word.plural,
        cefrLevel: word.level.code,
        nepaliMeaning: word.resolvedNepali,
        englishMeaning: word.resolvedEnglish,
        exampleTerm: word.exampleTerm,
        exampleGloss: word.exampleGloss,
        exampleEn: word.exampleEn,
        categoryTitle: category?.title,
        saved: p.saved,
      ),
      onToggleSave: () => ref
          .read(skillsSessionControllerProvider.notifier)
          .toggleSaveWord(id),
      onPlayAudio: () => playTerm(ref, word.term),
      onPractice: () => context.push(
        '${AppRoutes.skillsSession}/${SkillsMode.flashcards.name}',
      ),
    );
  }
}

final skillsHubProvider = Provider<SkillsDashboardViewState>((ref) {
  final content = ref.watch(contentRepositoryProvider);
  final progress = ref.watch(progressRepositoryProvider);
  final premium = ref.watch(premiumServiceProvider);
  final ads = ref.watch(adServiceProvider);
  // Recompute counts (due queue, learned words) and ad unlocks after writes.
  ref.watch(progressEpochProvider);
  ref.watch(adUnlockEpochProvider);
  final words = content.getVocabWords();

  VocabWordViewState wordOfDay;
  if (words.isEmpty) {
    wordOfDay = const VocabWordViewState(
      id: 'w_empty',
      term: '—',
      gloss: '—',
      mastery: MasteryLevel.unseen,
    );
  } else {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final word = words[dayOfYear % words.length];
    final p = progress.getVocabProgress(word.id);
    wordOfDay = VocabWordViewState(
      id: word.id,
      term: word.term,
      gloss: word.gloss,
      mastery: masteryFor(p),
      pronunciation: word.pronunciation,
      plural: word.plural,
      cefrLevel: word.level.code,
      nepaliMeaning: word.resolvedNepali,
      englishMeaning: word.resolvedEnglish,
      exampleTerm: word.exampleTerm,
      exampleGloss: word.exampleGloss,
      exampleEn: word.exampleEn,
      saved: p.saved,
    );
  }

  // Course position and CEFR level, from the same scores the course screens use.
  final courses = content.getCourses();
  final scores = progress.loadCourseScores();
  final summaries = summarizeCefrFromProgress(
    courses: courses,
    scores: scores,
    progress: progress.allProgress(),
    levelOf: (id) => content.getQuestion(id)?.level,
  );
  final nextUnit = nextOpenUnit(courses, scores);
  final revision = planDailyRevision(
    dueVocabIds: progress.dueVocabIds(),
    mistakeQuestionIds: progress.mistakeQuestionIds(),
  );

  final categories = content.getVocabCategories().map((category) {
    final categoryWords = content.getVocabWords(categoryId: category.id);
    final learned = categoryWords.where((w) {
      return progress.getVocabProgress(w.id).correct > 0;
    }).length;
    return VocabCategoryViewState(
      id: category.id,
      title: category.title,
      wordCount: categoryWords.length,
      learnedCount: learned,
      locked: PremiumAccess.isLocked(
        !premium.isPremium && category.premiumLocked,
      ),
    );
  }).toList();

  return SkillsDashboardViewState(
    totalWords: words.length,
    learnedWords: progress.countLearnedVocab(),
    masteredWords: progress.countMasteredVocab(),
    categories: PremiumAccess.unlockCategories(categories),
    wordOfDay: wordOfDay,
    dueForReview: progress.dueVocabIds().length,
    revisionToday: revision.wordsToday,
    cefrLevel: currentCefrLevel(summaries).code,
    continueUnitId: nextUnit?.id,
    continueUnitTitle: nextUnit?.title,
    savedWords: progress.savedVocabIds().length,
    difficultWords: progress.difficultVocabIds().length,
    isPremium: premium.isPremium,
    spellingLocked: ads.isSpellingLocked(
      purchasedPremium: premium.purchasedPremium,
    ),
    smartReviewLocked: ads.isSmartReviewLocked(
      purchasedPremium: premium.purchasedPremium,
    ),
    adVisible: PremiumAccess.showAds(
      purchasedPremium: premium.purchasedPremium,
    ),
    status: ref.watch(contentUiStatusProvider),
  );
});
