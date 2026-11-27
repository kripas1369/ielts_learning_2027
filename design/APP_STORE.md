# App Store Connect — Finland Citizenship Test 2027

Version: **1.0.3+7** (`pubspec.yaml`)  
Bundle ID: **`app.citizenshipprep.finlandCitizenship`**  
Home-screen name: **Finland Citizenship**  
App Store name (≤30 chars): **Finland Citizenship Test 2027**  
Team in Xcode: **`2Y825UKT3P`**  
Min iOS: **15.0**  
Devices: **iPhone only** (`TARGETED_DEVICE_FAMILY = 1`)  
Category: Education  
IAP this build: **None** (early access fully free)  
Privacy URL: https://kripas1369.github.io/finlandapp-legal/privacy.html  
Support email: kripask50@gmail.com  

---

## A. What’s already ready in the binary

- [x] Bundle ID + display name  
- [x] Version / build from Flutter (`1.0.1` / `5`)  
- [x] App icons including 1024×1024 marketing icon  
- [x] Launch screen  
- [x] `ITSAppUsesNonExemptEncryption = false` (export compliance = no encryption)  
- [x] Notification + speech usage strings in `Info.plist`  
- [x] `PrivacyInfo.xcprivacy` (no tracking, no collected data types; required API reasons)  
- [x] Independence disclaimer (first launch + Practice)  
- [x] Settings → Sources (Migri, Finlex, InfoFinland, Suomi.fi, Statistics Finland)  
- [x] Settings → Privacy / Terms open public HTTPS pages  
- [x] No `in_app_purchase` package in this early-access build  

---

## B. Signing status

Team in Xcode: **`2Y825UKT3P`**

IPA for version **1.0.1 (5)** was built successfully:

`build/ios/ipa/Finland Citizenship.ipa`

If a later rebuild fails with signing errors, install **Apple Distribution** in Xcode → Settings → Accounts → Manage Certificates, then rebuild.
---

## C. Create the app in App Store Connect

1. Go to [https://appstoreconnect.apple.com](https://appstoreconnect.apple.com)  
2. My Apps → **+** → New App  
3. Platforms: **iOS**  
4. Name: **Finland Citizenship Test 2027**  
5. Primary language: English (U.S.)  
6. Bundle ID: select `app.citizenshipprep.finlandCitizenship`  
   (create the ID first under Certificates, Identifiers & Profiles → Identifiers if missing)  
7. SKU: e.g. `finland-citizenship-2027`  
8. User Access: Full Access  

### Agreements

- Accept **Paid Apps** / Free Apps agreement if prompted (even for free apps)  
- Tax / banking only required if you later sell IAP  

---

## D. Build & upload the IPA

Current build already exists:

`build/ios/ipa/Finland Citizenship.ipa`

To rebuild later:

```bash
cd /Users/kripaskhatiwadaicloud.com/StudioProjects/finlandapp
flutter pub get
cd ios && pod install && cd ..
flutter build ipa --release --export-method app-store
```

### Upload (Transporter)

1. Install **Transporter** from the Mac App Store  
2. Sign in with the App Store Connect Apple ID  
3. Drop `Finland Citizenship.ipa` → Deliver  

Wait until App Store Connect shows the build as **Ready to Submit** (often 10–30 minutes).

---

## E. App Store listing copy (paste)

### Name
Finland Citizenship Test 2027

### Subtitle (≤30 characters)
Independent citizenship practice

### Promotional text (optional, editable anytime)
Practice for Finland’s planned 2027 citizenship test offline — topics, mocks, and Finnish basics.

### Description

```
IMPORTANT — NOT A GOVERNMENT APP
This app does not represent Migri, the Finnish Immigration Service, or any Finnish government entity. It is not affiliated with, endorsed by, or produced by the Finnish government. Questions are independent practice material, not official exam questions. Any readiness score in the app is based only on your practice and does not predict whether you will pass.

Finland Citizenship 2027 is an independent study app for the planned Finnish citizenship test.

Practice by topic, take timed mock exams, learn everyday Finnish words and phrases, and track your progress — all offline.

WHAT YOU GET
• Practice questions on Finnish society, everyday life, history, rights, work, geography and health
• Timed mock exams with a countdown
• Finnish basics: vocabulary, phrases, flashcards and spelling
• A study guide and a personal progress view
• App language: English, Finnish and French

Citizenship Act changes enter into force in 2027; the citizenship-test requirement applies to applications from 1 March 2027. Always verify current rules on official sites.

OFFICIAL SOURCES
• Migri: https://migri.fi/en/-/finland-to-introduce-citizenship-test-as-changes-to-citizenship-act-take-effect-on-1-january-2027
• Finlex: https://www.finlex.fi/en/
• InfoFinland: https://www.infofinland.fi/en
• Suomi.fi: https://www.suomi.fi/citizen
• Statistics Finland: https://www.stat.fi/index_en.html

Also available in the app: Settings → Sources (opens the same official links).

Support: kripask50@gmail.com
Privacy: https://kripas1369.github.io/finlandapp-legal/privacy.html
```

### Keywords (≤100 characters, comma-separated, no spaces after commas if tight)
```
finland,citizenship,test,2027,practice,finnish,exam,prep,migri,quiz
```

### Support URL
`https://kripas1369.github.io/finlandapp-legal/privacy.html`  
(or a simple contact page; mailto alone is often rejected — use the privacy page)

### Marketing URL (optional)
leave blank

### Privacy Policy URL (required)
`https://kripas1369.github.io/finlandapp-legal/privacy.html`

### Copyright
`2026 Kripas Khatiwada` (or your legal name / company)

---

## F. Screenshots (required)

iPhone only app → provide at least:

| Device size | Typical resolution | Count |
|---|---|---|
| 6.7" (iPhone 15 Pro Max class) | 1290×2796 | 3–5 |
| 6.1" (iPhone 15 / 14) | 1179×2556 | 3–5 |

Suggested frames (real app UI, no Migri logo / “official” badges):

1. Home  
2. Practice / topic list  
3. Question session  
4. Mock exam intro / timer  
5. Finnish basics / flashcards  
6. Settings → Sources (shows official links — helps review)

Tips:
- Use Simulator → File → Save Screen / Cmd+S  
- Or a physical device screenshot  
- No status-bar spam; keep text readable  
- Do **not** claim “official Migri exam” in screenshot captions  

---

## G. App Privacy (nutrition labels)

In App Store Connect → App Privacy → Get Started:

For the **ads** build (1.1.0+):

1. **Do you collect data?** → **Yes** (via third party)  
2. Declare **Advertising Data** / Device ID as collected by **Google AdMob** (third party), used for Third-Party Advertising  
3. Tracking: answer per ATT — we request tracking for personalized ads; user can decline  
4. Publish  

Progress still stays on device. Notifications remain optional **local** reminders.

Also update the live privacy page (`docs/privacy.html` → finlandapp-legal). Full steps: [`docs/STORE_ADS_CHECKLIST.md`](../docs/STORE_ADS_CHECKLIST.md).

---

## H. Age rating / Content rights

1. Age Rating questionnaire → answer honestly (education / trivia; no unrestricted web, no gambling, etc.). Expect **4+** or **9+**.  
2. Content Rights: you own or have rights to the practice content.  
3. Advertising Identifier: **No**  

---

## I. Pricing & Availability

- Price: **Free**  
- Availability: all countries you want (or Finland + EU first)  
- App Store version: create **1.0.1** and select the uploaded build **5**  

---

## J. Review information (important)

### Contact
- First / last name: yours  
- Phone: a number Apple can reach  
- Email: **kripask50@gmail.com**

### Demo account
Not required (no login).

### Notes for reviewer (paste)

```
Thank you for reviewing Finland Citizenship Test 2027.

This is an independent, offline study app for the planned Finnish citizenship test. It is NOT affiliated with Migri or any Finnish government entity.

How to verify sources:
1. Open Settings → Sources — tappable official links (Migri, Finlex, InfoFinland, Suomi.fi, Statistics Finland).
2. Open Settings → Privacy — public privacy policy.

Early-access build: all study features are unlocked; there are no in-app purchases in this binary.

Privacy policy: https://kripas1369.github.io/finlandapp-legal/privacy.html
Support: kripask50@gmail.com
```

---

## K. Export compliance

In App Store Connect when asked about encryption:

- Select that the app only uses **exempt / standard** encryption (HTTPS) **or**  
- Rely on Info.plist `ITSAppUsesNonExemptEncryption = false` (already set)  

Usually: **No** (does not use non-exempt encryption).

---

## L. Submit for review checklist

- [ ] Distribution certificate installed  
- [ ] App created in App Store Connect with correct bundle ID  
- [ ] Build 1.0.1 (5) uploaded and processed  
- [ ] Description + disclaimer + official source URLs pasted  
- [ ] Privacy Policy URL works in Safari  
- [ ] Support URL set  
- [ ] Screenshots for 6.7" and 6.1"  
- [ ] App Privacy = no data collected  
- [ ] Age rating completed  
- [ ] Price = Free, IAP = none  
- [ ] Review notes pasted  
- [ ] Submit for Review  

---

## M. Common Apple rejection risks for this app (and how we avoid them)

| Risk | Mitigation |
|---|---|
| Misleading government affiliation | Disclaimer at top of description + in-app disclaimer + Sources |
| Missing privacy policy | Public HTTPS privacy page |
| Incomplete app / placeholder | Full content, early-access free, no dead paywall |
| Hidden IAP / StoreKit without products | `in_app_purchase` removed for this release |
| Permission string missing | Notification + speech strings present |
| Icon transparency | Use opaque 1024 icon (verify before upload) |
| iPad screenshots required | App is **iPhone only** — do not check iPad on Connect if not supporting |
| Guideline 2.1 (bugs) | Smoke-test on a real iPhone before submit |

---

## N. After approval

1. Release manually or automatically  
2. Keep Privacy / Terms pages live  
3. Later freemium: re-add StoreKit IAP carefully (new binary + App Store products)  

---

## Quick commands

```bash
# Confirm signing identities
security find-identity -v -p codesigning

# Build App Store IPA (needs Apple Distribution)
flutter build ipa --release --export-method app-store

# Open archive in Xcode (if produced)
open build/ios/archive/Runner.xcarchive
```
