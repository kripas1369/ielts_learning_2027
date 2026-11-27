import 'package:flutter/foundation.dart';

import '../../../session/presentation/state/session_view_state.dart';
import '../../../../core/presentation/ui_status.dart';

@immutable
class VocabCategoryProgress {
  const VocabCategoryProgress({
    required this.id,
    required this.title,
    required this.learned,
    required this.total,
  });

  final String id;
  final String title;
  final int learned;
  final int total;

  double get progress => total == 0 ? 0 : learned / total;
}

@immutable
class VocabProgressDetailViewState {
  const VocabProgressDetailViewState({
    this.status = UiStatus.data,
    this.learned = 0,
    this.mastered = 0,
    this.learning = 0,
    this.total = 0,
    this.accuracyPercent = 0,
    this.categories = const [],
    this.focusCategoryTitle,
  });

  final UiStatus status;
  final int learned;
  final int mastered;
  final int learning;
  final int total;
  final int accuracyPercent;
  final List<VocabCategoryProgress> categories;
  final String? focusCategoryTitle;
}

enum AchievementId {
  firstPractice,
  hundredQuestions,
  fiveHundredQuestions,
  firstMock,
  perfectScore,
  streak7,
  streak30,
  topicMaster,
  examReady,
}

@immutable
class AchievementViewState {
  const AchievementViewState({required this.id, required this.unlocked});

  final AchievementId id;
  final bool unlocked;
}

enum HistoryKindBadge { daily, topic, smart, quick, mock, saved, mistakes,
                        random, difficult, continueSession }

@immutable
class SessionHistoryItemViewState {
  const SessionHistoryItemViewState({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.percent,
    this.kind = HistoryKindBadge.topic,
    this.correct = 0,
    this.total = 0,
    this.durationLabel,
  });

  final String id;
  final String title;

  /// Preformatted by the engine so this layer stays locale-agnostic.
  final String dateLabel;
  final int percent;
  final HistoryKindBadge kind;
  final int correct;
  final int total;

  /// e.g. "12 min". Null when the source record did not capture duration.
  final String? durationLabel;
}

@immutable
class StatsViewState {
  const StatsViewState({
    required this.hasData,
    this.overallAccuracy = 0,
    this.questionsAnswered = 0,
    this.mockCount = 0,
    this.bestScorePercent,
    this.averageScorePercent,
    this.studyDays = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.topics = const [],
    this.vocabLearned = 0,
    this.vocabTotal = 0,
    this.status = UiStatus.data,
    this.achievements = const [],
    this.history = const [],
    this.isPremium = false,
    this.adVisible = false,
  });

  final bool hasData;
  final int overallAccuracy;
  final int questionsAnswered;
  final int mockCount;
  final int? bestScorePercent;
  final int? averageScorePercent;
  final int studyDays;
  final int currentStreak;
  final int longestStreak;
  final List<TopicBreakdown> topics;
  final int vocabLearned;
  final int vocabTotal;
  final UiStatus status;
  final List<AchievementViewState> achievements;
  final List<SessionHistoryItemViewState> history;
  final bool isPremium;
  final bool adVisible;

  List<TopicBreakdown> get weakTopics =>
      topics.where((t) => t.weak).toList();
}

@immutable
class PeriodSummaryViewState {
  const PeriodSummaryViewState({
    required this.title,
    required this.questions,
    required this.accuracy,
    required this.studyDays,
    required this.wordsLearned,
    this.deltaPercent,
    this.strongTopic,
    this.weakTopic,
  });

  final String title;
  final int questions;
  final int accuracy;
  final int studyDays;
  final int wordsLearned;

  /// Positive means improvement, negative means decline, null means flat.
  final int? deltaPercent;
  final String? strongTopic;
  final String? weakTopic;
}

abstract final class StatsFixtures {
  static const StatsViewState empty = StatsViewState(
    hasData: false,
    adVisible: true,
  );

  static const StatsViewState populated = StatsViewState(
    hasData: true,
    overallAccuracy: 74,
    questionsAnswered: 612,
    mockCount: 5,
    bestScorePercent: 84,
    averageScorePercent: 71,
    studyDays: 23,
    currentStreak: 6,
    longestStreak: 11,
    vocabLearned: 214,
    vocabTotal: 1000,
    adVisible: true,
    topics: [
      TopicBreakdown(title: 'Society and government', percent: 82),
      TopicBreakdown(title: 'History and culture', percent: 71),
      TopicBreakdown(title: 'Rights and responsibilities', percent: 66),
      TopicBreakdown(title: 'Everyday life and services', percent: 54,
          weak: true),
      TopicBreakdown(title: 'Working life and taxation', percent: 48,
          weak: true),
    ],
    achievements: [
      AchievementViewState(id: AchievementId.firstPractice, unlocked: true),
      AchievementViewState(
        id: AchievementId.hundredQuestions,
        unlocked: true,
      ),
      AchievementViewState(id: AchievementId.firstMock, unlocked: true),
      AchievementViewState(id: AchievementId.streak7, unlocked: false),
      AchievementViewState(
        id: AchievementId.fiveHundredQuestions,
        unlocked: true,
      ),
      AchievementViewState(id: AchievementId.perfectScore, unlocked: false),
      AchievementViewState(id: AchievementId.streak30, unlocked: false),
      AchievementViewState(id: AchievementId.topicMaster, unlocked: false),
      AchievementViewState(id: AchievementId.examReady, unlocked: false),
    ],
    history: [
      SessionHistoryItemViewState(
        id: 's1',
        title: 'Daily challenge',
        dateLabel: 'Today',
        percent: 80,
      ),
      SessionHistoryItemViewState(
        id: 's2',
        title: 'Mock exam 1',
        dateLabel: 'Yesterday',
        percent: 84,
      ),
      SessionHistoryItemViewState(
        id: 's3',
        title: 'Everyday life and services',
        dateLabel: '3 days ago',
        percent: 54,
      ),
    ],
  );

  static const PeriodSummaryViewState week = PeriodSummaryViewState(
    title: 'This week',
    questions: 142,
    accuracy: 76,
    studyDays: 5,
    wordsLearned: 34,
    deltaPercent: 6,
    strongTopic: 'Society and government',
    weakTopic: 'Working life and taxation',
  );
}
