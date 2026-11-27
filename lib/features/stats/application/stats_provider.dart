import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/config/premium_access.dart';
import '../../../core/presentation/content_ui_status.dart';
import '../../../core/presentation/ui_status.dart';
import '../../../core/providers/providers.dart';
import '../../../domain/session/session_models.dart';
import '../../../domain/vocab/vocab_mastery.dart';
import '../../skills/presentation/state/skills_view_state.dart';
import '../../session/presentation/state/session_view_state.dart';
import '../presentation/state/stats_view_state.dart';

final statsViewProvider = Provider<StatsViewState>((ref) {
  final progress = ref.watch(progressRepositoryProvider);
  final content = ref.watch(contentRepositoryProvider);
  final study = ref.watch(studyServiceProvider);
  final premium = ref.watch(premiumServiceProvider);
  final meta = study.loadMeta();
  final all = progress.allProgress();

  final answered = all.values.fold<int>(0, (s, p) => s + p.answered);
  final correct = all.values.fold<int>(0, (s, p) => s + p.correct);
  final accuracy = answered == 0 ? 0 : ((correct / answered) * 100).round();
  final history = progress.loadHistory();
  final mockHistory = history.where((h) => h.kind == SessionKind.mock).toList();
  final bestMock = mockHistory.isEmpty
      ? null
      : mockHistory.map((h) => h.percent).reduce((a, b) => a > b ? a : b);
  final avgMock = mockHistory.isEmpty
      ? null
      : (mockHistory.map((h) => h.percent).reduce((a, b) => a + b) /
                mockHistory.length)
            .round();

  final topicRows = content.getTopics().map((topic) {
    final questions = content.getQuestionsByTopic(topic.id);
    var topicAnswered = 0;
    var topicCorrect = 0;
    for (final q in questions) {
      final p = progress.getQuestionProgress(q.id);
      topicAnswered += p.answered;
      topicCorrect += p.correct;
    }
    final percent = topicAnswered == 0
        ? 0
        : ((topicCorrect / topicAnswered) * 100).round();
    return TopicBreakdown(
      title: topic.title,
      percent: percent,
      weak: percent < 60 && topicAnswered > 0,
    );
  }).toList();

  return StatsViewState(
    hasData: answered > 0,
    status: ref.watch(contentUiStatusProvider),
    overallAccuracy: accuracy,
    questionsAnswered: answered,
    mockCount: mockHistory.length,
    bestScorePercent: bestMock,
    averageScorePercent: avgMock,
    studyDays: meta.longestStreak,
    currentStreak: meta.currentStreak,
    longestStreak: meta.longestStreak,
    topics: topicRows,
    vocabLearned: progress.countLearnedVocab(),
    vocabTotal: content.getVocabWords().length,
    achievements: [
      AchievementViewState(
        id: AchievementId.firstPractice,
        unlocked: answered > 0,
      ),
      AchievementViewState(
        id: AchievementId.hundredQuestions,
        unlocked: answered >= 100,
      ),
      AchievementViewState(
        id: AchievementId.fiveHundredQuestions,
        unlocked: answered >= 500,
      ),
      AchievementViewState(
        id: AchievementId.firstMock,
        unlocked: mockHistory.isNotEmpty,
      ),
      AchievementViewState(
        id: AchievementId.perfectScore,
        unlocked: history.any((h) => h.percent == 100),
      ),
      AchievementViewState(
        id: AchievementId.streak7,
        unlocked: meta.currentStreak >= 7,
      ),
      AchievementViewState(
        id: AchievementId.streak30,
        unlocked: meta.currentStreak >= 30,
      ),
      AchievementViewState(
        id: AchievementId.topicMaster,
        unlocked: topicRows.any((t) => t.percent >= 90),
      ),
      AchievementViewState(
        id: AchievementId.examReady,
        unlocked: accuracy >= 80 && mockHistory.isNotEmpty,
      ),
    ],
    history: history
        .map(
          (h) => SessionHistoryItemViewState(
            id: h.id,
            title: h.title,
            dateLabel: _humanDate(h.completedAt),
            percent: h.percent,
            kind: _mapKind(h.kind),
            correct: h.correct,
            total: h.total,
            durationLabel: h.durationSeconds > 0
                ? '${(h.durationSeconds / 60).ceil()} min'
                : null,
          ),
        )
        .toList(),
    isPremium: premium.isPremium,
    adVisible: PremiumAccess.showAds(purchasedPremium: premium.purchasedPremium),
  );
});

String _humanDate(DateTime when) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final that = DateTime(when.year, when.month, when.day);
  final diff = start.difference(that).inDays;
  if (diff == 0) return 'Today · ${DateFormat.Hm().format(when)}';
  if (diff == 1) return 'Yesterday · ${DateFormat.Hm().format(when)}';
  if (diff < 7) return '$diff days ago · ${DateFormat.Hm().format(when)}';
  return DateFormat.MMMd().format(when);
}

HistoryKindBadge _mapKind(SessionKind k) => switch (k) {
      SessionKind.daily => HistoryKindBadge.daily,
      SessionKind.topic => HistoryKindBadge.topic,
      SessionKind.smart => HistoryKindBadge.smart,
      SessionKind.quick => HistoryKindBadge.quick,
      SessionKind.mock => HistoryKindBadge.mock,
      SessionKind.saved => HistoryKindBadge.saved,
      SessionKind.mistakes => HistoryKindBadge.mistakes,
      SessionKind.random => HistoryKindBadge.random,
      SessionKind.difficult => HistoryKindBadge.difficult,
      SessionKind.continueSession => HistoryKindBadge.continueSession,
    };

final vocabProgressProvider = Provider<VocabProgressDetailViewState>((ref) {
  final status = ref.watch(contentUiStatusProvider);
  if (status != UiStatus.data) {
    return VocabProgressDetailViewState(status: status);
  }

  final content = ref.watch(contentRepositoryProvider);
  final progress = ref.watch(progressRepositoryProvider);
  final words = content.getVocabWords();

  var learned = 0;
  var mastered = 0;
  var learning = 0;
  var attempts = 0;
  var correct = 0;
  final categories = <VocabCategoryProgress>[];

  for (final category in content.getVocabCategories()) {
    final categoryWords = content.getVocabWords(categoryId: category.id);
    var categoryLearned = 0;
    for (final word in categoryWords) {
      final p = progress.getVocabProgress(word.id);
      final mastery = masteryFor(p);
      if (p.correct > 0) learned++;
      if (mastery == MasteryLevel.mastered) mastered++;
      if (mastery == MasteryLevel.learning ||
          mastery == MasteryLevel.familiar) {
        learning++;
      }
      if (p.correct > 0) categoryLearned++;
      attempts += p.attempts;
      correct += p.correct;
    }
    categories.add(
      VocabCategoryProgress(
        id: category.id,
        title: category.title,
        learned: categoryLearned,
        total: categoryWords.length,
      ),
    );
  }

  String? focusCategoryTitle;
  final incomplete =
      categories.where((c) => c.total > 0 && c.learned < c.total).toList();
  if (incomplete.isNotEmpty) {
    focusCategoryTitle = incomplete
        .reduce((a, b) => a.progress <= b.progress ? a : b)
        .title;
  }

  final accuracy = attempts == 0 ? 0 : ((correct / attempts) * 100).round();

  return VocabProgressDetailViewState(
    status: status,
    learned: learned,
    mastered: mastered,
    learning: learning,
    total: words.length,
    accuracyPercent: accuracy,
    categories: categories,
    focusCategoryTitle: focusCategoryTitle,
  );
});

final weekSummaryProvider = Provider<PeriodSummaryViewState>((ref) {
  final progress = ref.watch(progressRepositoryProvider);
  final content = ref.watch(contentRepositoryProvider);
  final study = ref.watch(studyServiceProvider);
  final meta = study.loadMeta();
  final cutoff = DateTime.now().subtract(const Duration(days: 7));
  final weekHistory = progress
      .loadHistory()
      .where((h) => h.completedAt.isAfter(cutoff))
      .toList();
  final questions = weekHistory.fold<int>(0, (sum, h) => sum + h.total);
  final correct = weekHistory.fold<int>(0, (sum, h) => sum + h.correct);
  final accuracy = questions == 0 ? 0 : ((correct / questions) * 100).round();

  String? weakTopic;
  String? strongTopic;
  var lowest = 101;
  var highest = -1;
  for (final topic in content.getTopics()) {
    final topicQuestions = content.getQuestionsByTopic(topic.id);
    var answered = 0;
    var topicCorrect = 0;
    for (final q in topicQuestions) {
      final p = progress.getQuestionProgress(q.id);
      answered += p.answered;
      topicCorrect += p.correct;
    }
    if (answered == 0) continue;
    final percent = ((topicCorrect / answered) * 100).round();
    if (percent < lowest) {
      lowest = percent;
      weakTopic = topic.title;
    }
    if (percent > highest) {
      highest = percent;
      strongTopic = topic.title;
    }
  }

  return PeriodSummaryViewState(
    title: 'This week',
    questions: questions,
    accuracy: accuracy,
    studyDays: meta.currentStreak,
    wordsLearned: progress.countLearnedVocab(),
    strongTopic: strongTopic,
    weakTopic: weakTopic,
  );
});
