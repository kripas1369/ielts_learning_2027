import 'package:flutter/foundation.dart';

import '../../../../core/widgets/indicators.dart';

@immutable
class DailyChallengeViewState {
  const DailyChallengeViewState({
    required this.questionCount,
    required this.estimatedMinutes,
    required this.completed,
  });

  final int questionCount;
  final int estimatedMinutes;
  final bool completed;
}

@immutable
class ContinueSessionViewState {
  const ContinueSessionViewState({
    required this.title,
    required this.answered,
    required this.total,
    this.isMock = false,
    this.isPaused = false,
    this.minutesRemaining,
  });

  final String title;
  final int answered;
  final int total;

  /// Whether the active session is a mock exam. Used to change the copy on the
  /// resume banner and to show the remaining time.
  final bool isMock;

  /// Whether the mock exam is currently paused (countdown frozen).
  final bool isPaused;

  /// Minutes still on the exam clock; only meaningful when [isMock].
  final int? minutesRemaining;

  double get progress => total == 0 ? 0 : answered / total;
}

@immutable
class RecommendationViewState {
  const RecommendationViewState({
    required this.topicId,
    required this.topicTitle,
    required this.accuracyPercent,
  });

  final String topicId;
  final String topicTitle;
  final int accuracyPercent;
}

@immutable
class ReadinessViewState {
  const ReadinessViewState({required this.percent, required this.band});

  final int percent;
  final ReadinessBand band;
}

@immutable
class HomeViewState {
  const HomeViewState({
    required this.isFirstRun,
    required this.citizenshipDone,
    required this.citizenshipGoal,
    this.skillsDone,
    this.skillsGoal,
    this.streakDays = 0,
    this.streakJustIncremented = false,
    this.dailyChallenge,
    this.continueSession,
    this.recommendation,
    this.readiness,
    this.daysUntilExam,
    this.savedCount = 0,
    this.mistakeCount = 0,
    this.questionCount = 0,
    this.topicCount = 0,
    this.mockCount = 0,
    this.vocabCount = 0,
    this.adVisible = false,
    this.isPremium = false,
  });

  final bool isFirstRun;
  final int citizenshipDone;
  final int citizenshipGoal;
  final int? skillsDone;
  final int? skillsGoal;
  final int streakDays;

  /// True only on the day the streak advanced, so the pulse plays once.
  final bool streakJustIncremented;
  final DailyChallengeViewState? dailyChallenge;
  final ContinueSessionViewState? continueSession;
  final RecommendationViewState? recommendation;
  final ReadinessViewState? readiness;
  final int? daysUntilExam;
  final int savedCount;
  final int mistakeCount;
  final int questionCount;
  final int topicCount;
  final int mockCount;
  final int vocabCount;
  final bool adVisible;
  final bool isPremium;

  bool get goalMet =>
      citizenshipGoal > 0 && citizenshipDone >= citizenshipGoal;
}

abstract final class HomeFixtures {
  static const HomeViewState firstRun = HomeViewState(
    isFirstRun: true,
    citizenshipDone: 0,
    citizenshipGoal: 10,
    skillsDone: 0,
    skillsGoal: 5,
    dailyChallenge: DailyChallengeViewState(
      questionCount: 10,
      estimatedMinutes: 5,
      completed: false,
    ),
    questionCount: 350,
    topicCount: 11,
    mockCount: 5,
    vocabCount: 1106,
    daysUntilExam: 84,
    adVisible: true,
  );

  static const HomeViewState returning = HomeViewState(
    isFirstRun: false,
    citizenshipDone: 6,
    citizenshipGoal: 10,
    skillsDone: 3,
    skillsGoal: 5,
    streakDays: 6,
    streakJustIncremented: true,
    dailyChallenge: DailyChallengeViewState(
      questionCount: 10,
      estimatedMinutes: 5,
      completed: false,
    ),
    continueSession: ContinueSessionViewState(
      title: 'Society and government',
      answered: 12,
      total: 20,
    ),
    recommendation: RecommendationViewState(
      topicId: 'everyday',
      topicTitle: 'Everyday life and services',
      accuracyPercent: 54,
    ),
    readiness: ReadinessViewState(
      percent: 68,
      band: ReadinessBand.keepPracticing,
    ),
    daysUntilExam: 42,
    savedCount: 14,
    mistakeCount: 23,
    adVisible: true,
  );

  static const HomeViewState premiumReady = HomeViewState(
    isFirstRun: false,
    citizenshipDone: 10,
    citizenshipGoal: 10,
    skillsDone: 5,
    skillsGoal: 5,
    streakDays: 31,
    dailyChallenge: DailyChallengeViewState(
      questionCount: 10,
      estimatedMinutes: 5,
      completed: true,
    ),
    readiness: ReadinessViewState(percent: 88, band: ReadinessBand.strong),
    daysUntilExam: 9,
    savedCount: 32,
    mistakeCount: 4,
    isPremium: true,
  );
}
