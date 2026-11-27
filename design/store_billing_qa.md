# Store billing QA checklist

Last updated: 2026-09-02

Product ID (both stores): `finland_citizenship_lifetime` (from `assets/countries/finland/data/app_config.json`).

Service: `lib/core/services/premium_service.dart` via `in_app_purchase`.

Test flag: `AppFlags.fullFreeForTesting` must be **`false`** for billing QA (currently `false` in `lib/core/config/app_flags.dart`).

---

## Before testing

1. Create the non-consumable IAP product in **App Store Connect** and **Google Play Console** with ID `finland_citizenship_lifetime`.
2. Add a sandbox tester (Apple) / license tester (Google).
3. Build a **release** or **profile** build signed with the store bundle ID — IAP does not work reliably in debug on all devices.
4. Confirm `PremiumService.initialize()` runs at bootstrap (`lib/bootstrap.dart`).

---

## iOS sandbox

| Step | Action | Expected |
|------|--------|----------|
| 1 | Open Settings → Premium / locked topic | Paywall shows store price (not hardcoded fallback when product loads) |
| 2 | Tap purchase | Button shows purchasing state; system sheet appears |
| 3 | Complete sandbox purchase | Success state; premium content unlocks; ads hidden |
| 4 | Kill and relaunch app | Premium persists (`SettingsRepository.isPremium`) |
| 5 | Tap Restore purchases | Success if already owned; no duplicate charge |
| 6 | Cancel purchase sheet | Canceled phase; user stays on paywall |
| 7 | Airplane mode → purchase | Failure phase with retry affordance |

---

## Android sandbox

Same steps as iOS. Ensure Play Billing Library is linked via `in_app_purchase` and the app is uploaded to an internal testing track with the product active.

---

## Content gating

| Surface | Free | Premium |
|---------|------|---------|
| Topics with `premiumLocked: true` | Paywall on tap | Unlocked |
| Mock exams beyond free limit | Paywall | All mocks |
| Ads on home / practice / stats / Finnish | Visible | Hidden |
| Smart practice | Paywall | Available |

Verify via `PremiumAccess` and `PremiumService.isTopicLocked()`.

---

## Automated checks (CI)

- `flutter test test/services/premium_service_test.dart` — premium flag persistence and full-free override.
- Widget smokes override `premiumServiceProvider` so IAP is never hit in CI.

---

## Known limitations

- Store availability is not queried in UI until paywall opens; price falls back to `$9.99` if product details fail.
- No server-side receipt validation (offline-first design); restore relies on store purchase stream only.
- Refunds are handled by the store; app does not poll refund status.

---

## Sign-off

- [ ] iOS sandbox purchase + restore
- [ ] Android sandbox purchase + restore
- [ ] Premium persists after relaunch
- [ ] Locked topic opens paywall; unlocks after purchase
- [ ] Ads hidden for premium user
