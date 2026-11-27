import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/premium_access.dart';
import '../../../core/providers/providers.dart';
import '../../../domain/session/session_models.dart';
import '../presentation/state/mock_view_state.dart';

final mockHubProvider = Provider<MockHubViewState>((ref) {
  ref.watch(progressEpochProvider);
  ref.watch(adUnlockEpochProvider);
  final content = ref.watch(contentRepositoryProvider);
  final progress = ref.watch(progressRepositoryProvider);
  final premium = ref.watch(premiumServiceProvider);
  final ads = ref.watch(adServiceProvider);
  final purchased = premium.purchasedPremium;
  final mockHistory = progress
      .loadHistory()
      .where((h) => h.kind == SessionKind.mock)
      .toList();

  final best = mockHistory.isEmpty
      ? null
      : mockHistory.map((h) => h.percent).reduce((a, b) => a > b ? a : b);
  final avg = mockHistory.isEmpty
      ? null
      : (mockHistory.map((h) => h.percent).reduce((a, b) => a + b) /
                mockHistory.length)
            .round();

  final mocks = content.getMocks().map((mock) {
    return MockItemViewState(
      id: mock.id,
      title: mock.title,
      questionCount: mock.questionCount,
      minutes: mock.minutes,
      locked: ads.isMockLocked(mock.id, purchasedPremium: purchased),
      levelCode: mock.level.code,
    );
  }).toList();

  return MockHubViewState(
    mocks: PremiumAccess.unlockMocks(mocks),
    bestScorePercent: best,
    averageScorePercent: avg,
    completedCount: mockHistory.length,
    isPremium: premium.isPremium,
    simulatorLocked: ads.isSimulatorLocked(purchasedPremium: purchased),
    examDayLocked: ads.isExamDayLocked(purchasedPremium: purchased),
    adVisible: PremiumAccess.showAds(purchasedPremium: purchased),
  );
});
