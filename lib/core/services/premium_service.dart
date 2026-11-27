import 'dart:async';

import '../config/app_flags.dart';
import '../config/premium_access.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/content/content_models.dart';
import '../../features/premium/presentation/state/purchase_phase.dart';

/// Premium entitlement + purchase API.
///
/// Early-access builds ship **without** `in_app_purchase` so Play/App Store
/// reviewers do not see dormant Billing / StoreKit code or a paywall.
/// When you enable freemium later: add `in_app_purchase` back to `pubspec.yaml`
/// and restore the real buy/restore implementation (see git history).
class PremiumService {
  PremiumService(this._settingsRepository, {String? productId})
    : _productId = productId ?? 'ielts_learning_2027_lifetime';

  final SettingsRepository _settingsRepository;

  /// Kept for freemium re-wire; unused while billing is disabled.
  // ignore: unused_field
  final String _productId;

  var _initialized = false;

  final _outcomes = StreamController<PremiumPurchaseOutcome>.broadcast();

  Stream<PremiumPurchaseOutcome> get purchaseOutcomes => _outcomes.stream;

  bool get isPremium {
    if (AppFlags.fullFreeForTesting) return true;
    return purchasedPremium;
  }

  /// Real purchase flag — ignores full-free mode (used for ads / ad-locks).
  bool get purchasedPremium => _settingsRepository.load().isPremium;

  bool showAds() => PremiumAccess.showAds(purchasedPremium: purchasedPremium);

  bool isTopicLocked(Topic topic) => !isPremium && topic.premiumLocked;

  /// Store price is unavailable until billing is re-enabled.
  String get priceDisplay => r'$9.99';

  Future<void> initialize() async {
    if (_initialized || AppFlags.fullFreeForTesting) return;
    _initialized = true;
    // No store connection in early-access builds.
  }

  Future<bool> purchasePremium() async {
    if (AppFlags.fullFreeForTesting) return true;
    _outcomes.add(PremiumPurchaseOutcome.failed);
    return false;
  }

  Future<bool> restorePurchases() async {
    if (AppFlags.fullFreeForTesting) return true;
    _outcomes.add(PremiumPurchaseOutcome.failed);
    return isPremium;
  }

  Future<void> setPremium(bool value) async {
    final current = _settingsRepository.load();
    await _settingsRepository.save(current.copyWith(isPremium: value));
  }

  void dispose() {
    _outcomes.close();
  }
}
