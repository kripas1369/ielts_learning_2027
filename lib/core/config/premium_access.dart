import '../../features/skills/presentation/state/skills_view_state.dart';
import '../../features/guide/presentation/screens/study_guide_screen.dart';
import '../../features/mock/presentation/state/mock_view_state.dart';
import '../../features/practice/presentation/state/practice_view_state.dart';
import 'ad_config.dart';
import 'app_flags.dart';

/// Single place that applies [AppFlags.fullFreeForTesting] to premium state.
///
/// Ads visibility is intentionally **not** gated by full-free mode — free
/// users still see ads unless they have purchased premium (future IAP).
abstract final class PremiumAccess {
  static bool get freeMode => AppFlags.fullFreeForTesting;

  static bool isPremium(bool value) => freeMode || value;

  /// Show ads when ads are enabled and the user has not purchased premium.
  /// [isPremium] here should be the **purchased** flag, not full-free unlock.
  static bool showAds({required bool purchasedPremium}) {
    if (!AppFlags.adsEnabled || !AdConfig.adsEnabled) return false;
    return !purchasedPremium;
  }

  static bool isLocked(bool locked) => freeMode ? false : locked;

  /// Ad-lock for mocks ignores full-free so monetization works in production.
  static bool isAdLockedMock({
    required String mockId,
    required bool purchasedPremium,
    required bool temporarilyUnlocked,
  }) {
    if (!adsActive) return false;
    if (purchasedPremium) return false;
    if (!AdConfig.isAdLockedMock(mockId)) return false;
    return !temporarilyUnlocked;
  }

  static bool isAdLockedSimulator({
    required bool purchasedPremium,
    required bool temporarilyUnlocked,
  }) =>
      isAdLockedContent(
        purchasedPremium: purchasedPremium,
        temporarilyUnlocked: temporarilyUnlocked,
      );

  /// Shared ad-lock for simulator, exam-day mode, and similar gated features.
  static bool isAdLockedContent({
    required bool purchasedPremium,
    required bool temporarilyUnlocked,
  }) {
    // With ads off, ad-gated content must stay open (no ad to unlock it).
    if (!adsActive) return false;
    if (purchasedPremium) return false;
    return !temporarilyUnlocked;
  }

  /// False while ads are switched off; ad-gated content is then unlocked.
  static bool get adsActive => AppFlags.adsEnabled && AdConfig.adsEnabled;

  static List<TopicItemViewState> unlockTopics(List<TopicItemViewState> items) {
    if (!freeMode) return items;
    return [for (final t in items) _unlockTopic(t)];
  }

  static List<MockItemViewState> unlockMocks(List<MockItemViewState> items) {
    // Do NOT clear ad-locks here — mock hub computes lock via AdService.
    return items;
  }

  static List<VocabCategoryViewState> unlockCategories(
    List<VocabCategoryViewState> items,
  ) {
    if (!freeMode) return items;
    return [for (final c in items) _unlockCategory(c)];
  }

  static List<GuideSectionViewState> unlockGuideSections(
    List<GuideSectionViewState> items,
  ) {
    if (!freeMode) return items;
    return [for (final s in items) _unlockGuideSection(s)];
  }

  static TopicItemViewState _unlockTopic(TopicItemViewState t) =>
      TopicItemViewState(
        id: t.id,
        title: t.title,
        questionCount: t.questionCount,
        answeredCount: t.answeredCount,
        accuracyPercent: t.accuracyPercent,
      );

  static VocabCategoryViewState _unlockCategory(VocabCategoryViewState c) =>
      VocabCategoryViewState(
        id: c.id,
        title: c.title,
        wordCount: c.wordCount,
        learnedCount: c.learnedCount,
      );

  static GuideSectionViewState _unlockGuideSection(GuideSectionViewState s) =>
      GuideSectionViewState(
        id: s.id,
        title: s.title,
        articles: s.articles,
      );
}
