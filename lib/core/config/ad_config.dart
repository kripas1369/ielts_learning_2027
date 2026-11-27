import 'dart:io';

import 'package:flutter/foundation.dart';

/// AdMob IDs and feature switches for IELTS Learning 2027.
///
/// Debug builds use Google **test** unit IDs; release builds use the
/// IELTS Learning 2027 production IDs below. Any ID can be overridden via
/// `--dart-define`:
/// - `ADMOB_ANDROID_APP_ID`, `ADMOB_IOS_APP_ID`
/// - `ADMOB_ANDROID_BANNER_ID`, `ADMOB_IOS_BANNER_ID`
/// - `ADMOB_ANDROID_INTERSTITIAL_ID`, `ADMOB_IOS_INTERSTITIAL_ID`
/// - `ADMOB_ANDROID_REWARDED_ID`, `ADMOB_IOS_REWARDED_ID`
abstract final class AdConfig {
  static const adsEnabled = bool.fromEnvironment(
    'ADS_ENABLED',
    defaultValue: true,
  );

  /// Release builds serve live ads; debug/profile builds use Google test IDs
  /// so tapping ads during development never violates AdMob policy.
  static const useProd = bool.fromEnvironment(
    'ADMOB_USE_PROD',
    defaultValue: kReleaseMode,
  );

  /// Unlock duration after a rewarded ad.
  static const unlockDuration = Duration(hours: 1);

  /// Topic opens: ad on 1st, 4th, 7th… (every 3rd).
  static const topicAdEvery = 3;

  static const examSimulatorId = 'exam_simulator';
  static const examDayModeId = 'exam_day_mode';
  static const writingAllId = 'writing_all';
  static const speakingAllId = 'speaking_all';
  static const smartReviewId = 'smart_review';
  static const spellingId = 'spelling';

  static String courseId(String id) => 'course_$id';
  static String listeningModuleId(String moduleId) => 'listening_$moduleId';
  static String bookId(String id) => 'book_$id';

  /// Always-free starter content across modules; remaining sets unlock via
  /// rewarded ad when ads are enabled.
  static const freeMockIds = {'mock_academic_reading_practice'};
  static const freeCourseIds = {'ielts_band_5_6'};
  static const freeListeningScenarioIds = {'ielts_list_01', 'ielts_list_02'};
  static const freeWritingTemplateIds = {'ielts_task2_education'};
  static const freeSpeakingCount = 5;

  // Google official test App IDs
  static const _testAndroidAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const _testIosAppId = 'ca-app-pub-3940256099942544~1458002511';

  // Google official test unit IDs
  static const _testAndroidBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const _testIosBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const _testAndroidInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const _testIosInterstitial = 'ca-app-pub-3940256099942544/4411468910';
  static const _testAndroidRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const _testIosRewarded = 'ca-app-pub-3940256099942544/1712485313';

  // Production AdMob IDs for IELTS Learning 2027 (can still be overridden via
  // --dart-define).
  static const _prodAndroidAppId = String.fromEnvironment(
    'ADMOB_ANDROID_APP_ID',
    defaultValue: 'ca-app-pub-9127715515165521~9003534572',
  );
  static const _prodIosAppId = String.fromEnvironment(
    'ADMOB_IOS_APP_ID',
    defaultValue: 'ca-app-pub-9127715515165521~4983243563',
  );
  static const _prodAndroidBanner = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER_ID',
    defaultValue: 'ca-app-pub-9127715515165521/6216434188',
  );
  static const _prodIosBanner = String.fromEnvironment(
    'ADMOB_IOS_BANNER_ID',
    defaultValue: 'ca-app-pub-9127715515165521/8539345197',
  );
  static const _prodAndroidInterstitial = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-9127715515165521/6487896929',
  );
  static const _prodIosInterstitial = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-9127715515165521/6349451071',
  );
  static const _prodAndroidRewarded = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_ID',
    defaultValue: 'ca-app-pub-9127715515165521/5802656160',
  );
  static const _prodIosRewarded = String.fromEnvironment(
    'ADMOB_IOS_REWARDED_ID',
    defaultValue: 'ca-app-pub-9127715515165521/5825872740',
  );

  static bool get isAndroid {
    if (kIsWeb) return false;
    return Platform.isAndroid;
  }

  static bool get isIos {
    if (kIsWeb) return false;
    return Platform.isIOS;
  }

  static String get appId {
    if (useProd) {
      return isIos ? _prodIosAppId : _prodAndroidAppId;
    }
    return isIos ? _testIosAppId : _testAndroidAppId;
  }

  static String get bannerUnitId {
    if (useProd) {
      return isIos ? _prodIosBanner : _prodAndroidBanner;
    }
    return isIos ? _testIosBanner : _testAndroidBanner;
  }

  static String get interstitialUnitId {
    if (useProd) {
      return isIos ? _prodIosInterstitial : _prodAndroidInterstitial;
    }
    return isIos ? _testIosInterstitial : _testAndroidInterstitial;
  }

  static String get rewardedUnitId {
    if (useProd) {
      return isIos ? _prodIosRewarded : _prodAndroidRewarded;
    }
    return isIos ? _testIosRewarded : _testAndroidRewarded;
  }

  /// First Academic Reading mock is always free; other mocks unlock via
  /// rewarded ad (when ads are enabled) or Premium.
  static bool isAdLockedMock(String mockId) => !freeMockIds.contains(mockId);
}
