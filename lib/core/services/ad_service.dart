import 'dart:async';
import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../config/premium_access.dart';
import 'ad_unlock_store.dart';

/// Central AdMob facade. Never call [initialize] before first Flutter frame.
///
/// Order (store-compliant):
/// 1. UMP consent info + form when required (EEA/UK)
/// 2. MobileAds.initialize when [ConsentInformation.canRequestAds]
/// 3. iOS ATT prompt (after UI is up; never on splash)
/// 4. Preload interstitial + rewarded
class AdService {
  AdService({AdUnlockStore? unlockStore})
    : unlockStore = unlockStore ?? AdUnlockStore();

  final AdUnlockStore unlockStore;
  final ValueNotifier<bool> readyNotifier = ValueNotifier<bool>(false);

  var _initialized = false;
  var _initializing = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  var _loadingInterstitial = false;
  Completer<RewardedAd?>? _rewardedLoadCompleter;

  bool get isReady => _initialized && AdConfig.adsEnabled;

  Future<void> initialize() async {
    if (_initialized || _initializing || !AdConfig.adsEnabled) return;
    if (kIsWeb || Platform.environment.containsKey('FLUTTER_TEST')) return;
    _initializing = true;
    try {
      await _gatherConsent();

      final canRequest = await ConsentInformation.instance.canRequestAds();
      if (!canRequest) {
        debugPrint('AdService: canRequestAds=false — skipping MobileAds init');
        return;
      }

      await MobileAds.instance.initialize();
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          ageRestrictedTreatment: AgeRestrictedTreatment.unspecified,
          testDeviceIds: kDebugMode ? const <String>[] : null,
        ),
      );

      await _requestAttIfNeeded();

      unlockStore.pruneExpired();
      _initialized = true;
      readyNotifier.value = true;
      unawaited(preloadInterstitial());
      unawaited(preloadRewarded());
      debugPrint('AdService initialized (prod=${AdConfig.useProd})');
    } catch (error, stack) {
      debugPrint('AdService.initialize failed: $error\n$stack');
    } finally {
      _initializing = false;
    }
  }

  /// Requests UMP consent info, retrying up to [_consentAttempts] times when
  /// the callback is late (slow network, simulator, or first launch).
  /// Returns true only when UMP answered (success or error), so a hung
  /// request never looks like a valid consent answer.
  Future<bool> _gatherConsent() async {
    for (var attempt = 1; attempt <= _consentAttempts; attempt++) {
      final answered = await _requestConsentOnce();
      debugPrint(
        'AdService consent attempt $attempt/$_consentAttempts answered=$answered',
      );
      if (answered) return true;
      if (attempt < _consentAttempts) {
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
    return false;
  }

  static const _consentAttempts = 3;

  Future<bool> _requestConsentOnce() async {
    final completer = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        try {
          await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
            if (formError != null) {
              debugPrint('Consent form error: ${formError.message}');
            }
          });
        } catch (error, stack) {
          debugPrint('Consent form failed: $error\n$stack');
        }
        if (!completer.isCompleted) completer.complete(true);
      },
      (error) {
        debugPrint('Consent info update failed: ${error.message}');
        if (!completer.isCompleted) completer.complete(true);
      },
    );
    return completer.future.timeout(
      const Duration(seconds: 12),
      onTimeout: () {
        debugPrint('Consent info update timed out');
        return false;
      },
    );
  }

  Future<void> _requestAttIfNeeded() async {
    if (kIsWeb || !Platform.isIOS) return;
    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status == TrackingStatus.notDetermined) {
        // Brief delay so the consent sheet (if any) has fully dismissed.
        await Future<void>.delayed(const Duration(milliseconds: 500));
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    } catch (error, stack) {
      debugPrint('ATT request failed: $error\n$stack');
    }
  }

  /// Opens the UMP privacy options form when required (EEA). Safe no-op otherwise.
  Future<void> showPrivacyOptionsIfRequired() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      if (status != PrivacyOptionsRequirementStatus.required) return;
      await ConsentForm.showPrivacyOptionsForm((formError) {
        if (formError != null) {
          debugPrint('Privacy options error: ${formError.message}');
        }
      });
    } catch (error, stack) {
      debugPrint('showPrivacyOptionsIfRequired failed: $error\n$stack');
    }
  }

  Future<bool> privacyOptionsRequired() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  Future<void> preloadInterstitial() async {
    if (!isReady || _loadingInterstitial || _interstitial != null) return;
    _loadingInterstitial = true;
    await InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _loadingInterstitial = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitial = null;
              unawaited(preloadInterstitial());
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('Interstitial show failed: $error');
              ad.dispose();
              _interstitial = null;
              unawaited(preloadInterstitial());
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial load failed: $error');
          _loadingInterstitial = false;
        },
      ),
    );
  }

  Future<RewardedAd?> preloadRewarded() async {
    if (!isReady) return null;
    if (_rewarded != null) return _rewarded;
    if (_rewardedLoadCompleter != null) {
      return _rewardedLoadCompleter!.future;
    }
    final completer = Completer<RewardedAd?>();
    _rewardedLoadCompleter = completer;
    await RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          _rewardedLoadCompleter = null;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _rewarded = null;
              unawaited(preloadRewarded());
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('Rewarded show failed: $error');
              ad.dispose();
              _rewarded = null;
              unawaited(preloadRewarded());
            },
          );
          if (!completer.isCompleted) completer.complete(ad);
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded load failed: $error');
          _rewardedLoadCompleter = null;
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );
    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        if (_rewardedLoadCompleter == completer) {
          _rewardedLoadCompleter = null;
        }
        return _rewarded;
      },
    );
  }

  /// Shows interstitial if loaded; returns when dismissed or on timeout/fail.
  Future<bool> showInterstitial({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (!isReady) return false;
    final ad = _interstitial;
    if (ad == null) {
      unawaited(preloadInterstitial());
      return false;
    }

    final completer = Completer<bool>();
    final previous = ad.fullScreenContentCallback;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        previous?.onAdDismissedFullScreenContent?.call(ad);
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        previous?.onAdFailedToShowFullScreenContent?.call(ad, error);
        if (!completer.isCompleted) completer.complete(false);
      },
      onAdShowedFullScreenContent: previous?.onAdShowedFullScreenContent,
      onAdImpression: previous?.onAdImpression,
      onAdClicked: previous?.onAdClicked,
      onAdWillDismissFullScreenContent:
          previous?.onAdWillDismissFullScreenContent,
    );

    try {
      _interstitial = null;
      await ad.show();
      return await completer.future.timeout(timeout, onTimeout: () => true);
    } catch (error, stack) {
      debugPrint('showInterstitial error: $error\n$stack');
      ad.dispose();
      unawaited(preloadInterstitial());
      return false;
    }
  }

  /// Topic open: increments counter and maybe shows interstitial.
  Future<void> maybeShowTopicAd() async {
    if (!isReady) return;
    final shouldShow = unlockStore.registerTopicOpenAndShouldShowAd();
    if (!shouldShow) return;
    await showInterstitial();
  }

  /// Result gate: try interstitial before any result UI. Never blocks forever.
  Future<void> maybeShowResultAd() async {
    if (!AdConfig.adsEnabled) return;
    if (!isReady) {
      await initialize();
    }
    if (!isReady) return;
    await showInterstitial(timeout: const Duration(seconds: 5));
  }

  Future<bool> showRewardedUnlock(String contentId) async {
    if (!isReady) {
      // Dev-friendly: unlock without AdMob on unsupported platforms.
      if (kDebugMode) {
        await unlockStore.unlock(contentId);
        return true;
      }
      return false;
    }

    final ad = _rewarded ?? await preloadRewarded();
    if (ad == null) {
      // Rewarded video unavailable — show an interstitial ad instead so the
      // learner gets an ad and unlocks the content without a "not ready" error.
      return _fallbackInterstitialUnlock(contentId);
    }

    final completer = Completer<bool>();
    var earned = false;
    final previous = ad.fullScreenContentCallback;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        previous?.onAdDismissedFullScreenContent?.call(ad);
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        previous?.onAdFailedToShowFullScreenContent?.call(ad, error);
        if (!completer.isCompleted) completer.complete(false);
      },
      onAdShowedFullScreenContent: previous?.onAdShowedFullScreenContent,
      onAdImpression: previous?.onAdImpression,
      onAdClicked: previous?.onAdClicked,
      onAdWillDismissFullScreenContent:
          previous?.onAdWillDismissFullScreenContent,
    );

    try {
      _rewarded = null;
      await ad.show(
        onUserEarnedReward: (ad, reward) async {
          earned = true;
          await unlockStore.unlock(contentId);
        },
      );
      return await completer.future.timeout(
        const Duration(seconds: 120),
        onTimeout: () => earned,
      );
    } catch (error, stack) {
      debugPrint('showRewardedUnlock error: $error\n$stack');
      ad.dispose();
      unawaited(preloadRewarded());
      return _fallbackInterstitialUnlock(contentId);
    }
  }

  /// Fallback when a rewarded video ad isn't available: show an interstitial
  /// ad and grant the same 1-hour unlock once it finishes.
  Future<bool> _fallbackInterstitialUnlock(String contentId) async {
    final showed = await showInterstitial(
      timeout: const Duration(seconds: 6),
    );
    if (showed) {
      await unlockStore.unlock(contentId);
      return true;
    }
    return false;
  }

  bool isContentUnlocked(String contentId) => unlockStore.isUnlocked(contentId);

  DateTime? unlockUntil(String contentId) => unlockStore.unlockUntil(contentId);

  bool isMockLocked(String mockId, {required bool purchasedPremium}) {
    return PremiumAccess.isAdLockedMock(
      mockId: mockId,
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(mockId),
    );
  }

  bool isSimulatorLocked({required bool purchasedPremium}) {
    return PremiumAccess.isAdLockedContent(
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(AdConfig.examSimulatorId),
    );
  }

  bool isExamDayLocked({required bool purchasedPremium}) {
    return PremiumAccess.isAdLockedContent(
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(AdConfig.examDayModeId),
    );
  }

  /// Foundation course is always free; higher Band courses unlock with a rewarded ad.
  bool isCourseAdLocked(String courseId, {required bool purchasedPremium}) {
    if (AdConfig.freeCourseIds.contains(courseId)) return false;
    return PremiumAccess.isAdLockedContent(
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(AdConfig.courseId(courseId)),
    );
  }

  /// First two listening scenarios are free; the rest unlock per module.
  bool isListeningScenarioLocked({
    required String scenarioId,
    required String moduleId,
    required bool purchasedPremium,
  }) {
    if (AdConfig.freeListeningScenarioIds.contains(scenarioId)) return false;
    return PremiumAccess.isAdLockedContent(
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(
        AdConfig.listeningModuleId(moduleId),
      ),
    );
  }

  /// First writing template is free; the rest unlock together for 3 hours.
  bool isWritingTemplateLocked(
    String templateId, {
    required bool purchasedPremium,
  }) {
    if (AdConfig.freeWritingTemplateIds.contains(templateId)) return false;
    return PremiumAccess.isAdLockedContent(
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(AdConfig.writingAllId),
    );
  }

  /// First 5 speaking sentences are free; unlimited speaking unlocks for 3 hours.
  bool isSpeakingIndexLocked(int index, {required bool purchasedPremium}) {
    if (index < AdConfig.freeSpeakingCount) return false;
    return PremiumAccess.isAdLockedContent(
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(AdConfig.speakingAllId),
    );
  }

  bool isSmartReviewLocked({required bool purchasedPremium}) {
    return PremiumAccess.isAdLockedContent(
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(AdConfig.smartReviewId),
    );
  }

  bool isSpellingLocked({required bool purchasedPremium}) {
    return PremiumAccess.isAdLockedContent(
      purchasedPremium: purchasedPremium,
      temporarilyUnlocked: isContentUnlocked(AdConfig.spellingId),
    );
  }

  void dispose() {
    _interstitial?.dispose();
    _rewarded?.dispose();
    _interstitial = null;
    _rewarded = null;
    readyNotifier.dispose();
  }
}
