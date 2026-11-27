import 'package:flutter/foundation.dart';

import '../../../../core/presentation/ui_status.dart';

@immutable
class TopicItemViewState {
  const TopicItemViewState({
    required this.id,
    required this.title,
    required this.questionCount,
    required this.answeredCount,
    this.accuracyPercent,
    this.locked = false,
  });

  final String id;
  final String title;
  final int questionCount;
  final int answeredCount;
  final int? accuracyPercent;
  final bool locked;

  double get progress =>
      questionCount == 0 ? 0 : answeredCount / questionCount;

  bool get isWeak => (accuracyPercent ?? 100) < 60;
}

@immutable
class PracticeHubViewState {
  const PracticeHubViewState({
    required this.topics,
    this.resumeTitle,
    this.resumeProgress,
    this.savedCount = 0,
    this.mistakeCount = 0,
    this.quickSessionSize = 5,
    this.isPremium = false,
    this.adVisible = false,
    this.status = UiStatus.data,
  });

  final List<TopicItemViewState> topics;
  final String? resumeTitle;
  final double? resumeProgress;
  final int savedCount;
  final int mistakeCount;
  final int quickSessionSize;
  final bool isPremium;
  final bool adVisible;
  final UiStatus status;
}

/// Row in the mistake bank, saved list and search results.
@immutable
class QuestionListItemViewState {
  const QuestionListItemViewState({
    required this.id,
    required this.prompt,
    required this.topicTitle,
    this.tagLabel,
    this.wrongCount,
  });

  final String id;
  final String prompt;
  final String topicTitle;
  final String? tagLabel;
  final int? wrongCount;
}

abstract final class PracticeFixtures {
  static const List<TopicItemViewState> topics = [
    TopicItemViewState(
      id: 'greetings',
      title: 'Reading: True / False / Not Given',
      questionCount: 12,
      answeredCount: 8,
      accuracyPercent: 82,
    ),
    TopicItemViewState(
      id: 'reading_tfng',
      title: 'True / False / Not Given',
      questionCount: 12,
      answeredCount: 6,
      accuracyPercent: 54,
    ),
    TopicItemViewState(
      id: 'verbs',
      title: 'Writing: Grammar & cohesion',
      questionCount: 12,
      answeredCount: 4,
      accuracyPercent: 71,
    ),
    TopicItemViewState(
      id: 'food',
      title: 'Reading: Main ideas & headings',
      questionCount: 10,
      answeredCount: 2,
      accuracyPercent: 66,
    ),
    TopicItemViewState(
      id: 'travel',
      title: 'Academic core words',
      questionCount: 10,
      answeredCount: 0,
      locked: true,
    ),
    TopicItemViewState(
      id: 'shopping',
      title: 'Writing: Grammar & cohesion',
      questionCount: 8,
      answeredCount: 0,
      locked: true,
    ),
    TopicItemViewState(
      id: 'work',
      title: 'Vocabulary: Academic words',
      questionCount: 8,
      answeredCount: 0,
      locked: true,
    ),
  ];

  static const PracticeHubViewState hub = PracticeHubViewState(
    topics: topics,
    resumeTitle: 'Reading: True / False / Not Given · 8 of 12',
    resumeProgress: 0.6,
    savedCount: 14,
    mistakeCount: 23,
    adVisible: true,
  );

  static const List<QuestionListItemViewState> mistakes = [
    QuestionListItemViewState(
      id: 'q_10',
      prompt: 'In Reading, when should you choose NOT GIVEN?',
      topicTitle: 'True / False / Not Given',
      wrongCount: 3,
    ),
    QuestionListItemViewState(
      id: 'q_18',
      prompt: 'Which word is closest in meaning to "significant"?',
      topicTitle: 'Academic vocabulary',
      wrongCount: 2,
    ),
    QuestionListItemViewState(
      id: 'q_24',
      prompt: 'Complete: Renewable energy ___ significantly over the past decade.',
      topicTitle: 'Grammar & cohesion',
      wrongCount: 2,
    ),
    QuestionListItemViewState(
      id: 'q_31',
      prompt: 'What does "substantial" mean?',
      topicTitle: 'Reading: Main ideas & headings',
      wrongCount: 1,
    ),
  ];

  static const List<QuestionListItemViewState> saved = [
    QuestionListItemViewState(
      id: 'q_04',
      prompt: 'What does "Wie geht\'s?" mean?',
      topicTitle: 'Reading: True / False / Not Given',
      tagLabel: 'Saved',
    ),
    QuestionListItemViewState(
      id: 'q_09',
      prompt: 'Which tense describes a trend that continues up to now?',
      topicTitle: 'Writing: Grammar & cohesion',
      tagLabel: 'Saved',
    ),
  ];
}

