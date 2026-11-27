import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/premium_access.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/indicators.dart';
import '../presentation/state/home_view_state.dart';
import '../../settings/application/settings_controller.dart';

final homeViewProvider = Provider<HomeViewState>((ref) {
  ref.watch(progressEpochProvider);
  final settings = ref.watch(settingsControllerProvider);
  final study = ref.watch(studyServiceProvider);
  final progress = ref.watch(progressRepositoryProvider);
  final premium = ref.watch(premiumServiceProvider);
  final content = ref.watch(contentRepositoryProvider);
  final meta = study.loadMeta();

  final answeredToday = study.questionsAnsweredToday();
  final goal = settings.dailyGoal;
  final history = progress.loadHistory();
  final hasHistory = history.isNotEmpty || answeredToday > 0;

  final active = progress.loadActiveSession();
  ContinueSessionViewState? continueSession;
  if (active != null && !active.isEmpty) {
    final remaining = active.timeRemaining;
    continueSession = ContinueSessionViewState(
      title: active.title ?? 'Continue practice',
      answered: active.currentIndex,
      total: active.questionIds.length,
      isMock: active.isExamMode,
      isPaused: active.isPaused,
      minutesRemaining: remaining == null
          ? null
          : (remaining.inSeconds + 59) ~/ 60,
    );
  }

  RecommendationViewState? recommendation;
  final topicStats = <String, int>{};
  for (final entry in progress.allProgress().entries) {
    final question = content.getQuestion(entry.key);
    if (question == null) continue;
    final accuracy = entry.value.accuracyPercent;
    if (accuracy == null) continue;
    topicStats.update(
      question.topicId,
      (value) => (value + accuracy) ~/ 2,
      ifAbsent: () => accuracy,
    );
  }
  if (topicStats.isNotEmpty) {
    final weakest = topicStats.entries.reduce(
      (a, b) => a.value <= b.value ? a : b,
    );
    final topic = content.getTopic(weakest.key);
    if (topic != null) {
      recommendation = RecommendationViewState(
        topicId: topic.id,
        topicTitle: topic.title,
        accuracyPercent: weakest.value,
      );
    }
  }

  final overallAnswered = progress.allProgress().values.fold<int>(
    0,
    (sum, p) => sum + p.answered,
  );
  final overallCorrect = progress.allProgress().values.fold<int>(
    0,
    (sum, p) => sum + p.correct,
  );
  final readinessPercent = overallAnswered == 0
      ? 0
      : ((overallCorrect / overallAnswered) * 100).round();
  final band = readinessPercent >= 80
      ? ReadinessBand.strong
      : readinessPercent >= 60
      ? ReadinessBand.keepPracticing
      : ReadinessBand.morePractice;

  final target = settings.targetDate;
  int? daysUntilExam;
  if (target != null) {
    daysUntilExam = target.difference(DateTime.now()).inDays;
    if (daysUntilExam < 0) daysUntilExam = 0;
  }

  final dailyCount = content.config.dailyChallengeSize;
  return HomeViewState(
    isFirstRun: !hasHistory,
    citizenshipDone: answeredToday,
    citizenshipGoal: goal,
    skillsDone: study.skillsPracticedToday(),
    skillsGoal: 5,
    streakDays: meta.currentStreak,
    streakJustIncremented: false,
    dailyChallenge: DailyChallengeViewState(
      questionCount: dailyCount,
      estimatedMinutes: (dailyCount * 0.5).ceil().clamp(1, 30),
      completed: study.isDailyChallengeCompleteToday(),
    ),
    continueSession: continueSession,
    recommendation: recommendation,
    readiness: hasHistory
        ? ReadinessViewState(percent: readinessPercent, band: band)
        : null,
    daysUntilExam: daysUntilExam,
    savedCount: progress.countSaved(),
    mistakeCount: progress.countMistakes(),
    questionCount: content.getAllQuestions().length,
    topicCount: content.getTopics().length,
    mockCount: content.getMocks().length,
    vocabCount: content.getVocabWords().length,
    adVisible: PremiumAccess.showAds(purchasedPremium: premium.purchasedPremium),
    isPremium: premium.isPremium,
  );
});
