import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/premium_access.dart';
import '../../../core/presentation/content_ui_status.dart';
import '../../../core/providers/providers.dart';
import '../presentation/state/practice_view_state.dart';

final practiceHubProvider = Provider<PracticeHubViewState>((ref) {
  final content = ref.watch(contentRepositoryProvider);
  final progress = ref.watch(progressRepositoryProvider);
  final premium = ref.watch(premiumServiceProvider);
  final active = progress.loadActiveSession();

  final topics = content.getTopics().map((topic) {
    final questions = content.getQuestionsByTopic(topic.id);
    final answered = questions.where((q) {
      final p = progress.getQuestionProgress(q.id);
      return p.answered > 0;
    }).length;
    final correct = questions.fold<int>(0, (sum, q) {
      return sum + progress.getQuestionProgress(q.id).correct;
    });
    final answeredCount = questions.fold<int>(0, (sum, q) {
      return sum + progress.getQuestionProgress(q.id).answered;
    });
    final accuracy = answeredCount == 0
        ? null
        : ((correct / answeredCount) * 100).round();

    return TopicItemViewState(
      id: topic.id,
      title: topic.title,
      questionCount: questions.length,
      answeredCount: answered,
      accuracyPercent: accuracy,
      locked: PremiumAccess.isLocked(
        !premium.isPremium && topic.premiumLocked,
      ),
    );
  }).toList();

  return PracticeHubViewState(
    topics: PremiumAccess.unlockTopics(topics),
    resumeTitle: active == null
        ? null
        : '${active.title ?? 'Practice'} · '
              '${active.currentIndex + 1} of ${active.questionIds.length}',
    resumeProgress: active == null || active.questionIds.isEmpty
        ? null
        : (active.currentIndex + 1) / active.questionIds.length,
    savedCount: progress.countSaved(),
    mistakeCount: progress.countMistakes(),
    quickSessionSize: content.config.quickSessionSize,
    isPremium: premium.isPremium,
    adVisible: PremiumAccess.showAds(purchasedPremium: premium.purchasedPremium),
    status: ref.watch(contentUiStatusProvider),
  );
});
