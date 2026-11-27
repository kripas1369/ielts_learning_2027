/// Compile-time product switches.
///
/// Early-access launch (first ~100 users): keep [fullFreeForTesting] = `true`
/// so every feature is unlocked and paywalls stay unreachable. Billing
/// (`in_app_purchase`) is removed from the release binary for the same reason.
/// When you move to freemium later: set this to `false`, re-add the package,
/// and configure `freeQuestionLimit` / `freeMockCount` in `app_config.json`.
abstract final class AppFlags {
  /// When `true`, content stays unlocked for study (topics/vocab). Mock
  /// ad-locks still apply via [AdConfig] / [AdService] — ads are separate.
  /// Paywalls for IAP stay unreachable until billing ships.
  static const bool fullFreeForTesting = true;

  /// Master switch for AdMob. Enabled by default; pass
  /// `--dart-define=ADS_ENABLED=false` to build without ads.
  static const bool adsEnabled = bool.fromEnvironment(
    'ADS_ENABLED',
    defaultValue: true,
  );
}
