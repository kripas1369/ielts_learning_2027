# Store publish checklist — Finland Citizenship Test 2027

Version in `pubspec.yaml`: **1.1.0+8**

- **Google Play:** sections below  
- **Apple App Store:** full guide in [`design/APP_STORE.md`](APP_STORE.md)  
- **Ads release checklist:** [`docs/STORE_ADS_CHECKLIST.md`](../docs/STORE_ADS_CHECKLIST.md)

Early-access mode: `AppFlags.fullFreeForTesting = true` unlocks study content; **ads + mock ad-locks still apply**.  
**`in_app_purchase` is not in the release binary** yet.

---

## Already done in the app

- [x] App icons (iOS + Android); iOS 1024 icon has **no alpha**  
- [x] Display name: **Finland Citizenship**  
- [x] Bundle IDs: iOS `app.citizenshipprep.finlandCitizenship` / Android `app.citizenshipprep.finland_citizenship`  
- [x] Version **1.0.1+5**  
- [x] Full free early access; no IAP package  
- [x] Independence disclaimer + Settings → Sources  
- [x] Privacy / Terms HTTPS: `https://kripas1369.github.io/finlandapp-legal/`  
- [x] Support: `kripask50@gmail.com`  
- [x] iOS PrivacyInfo, encryption flag, min iOS 15, iPhone only  
- [x] Android AAB: `build/app/outputs/bundle/release/app-release.aab`  
- [x] iOS IPA: `build/ios/ipa/Finland Citizenship.ipa`  

---

## Play Console (manual)

1. Paste full description below → Save  
2. Privacy: `https://kripas1369.github.io/finlandapp-legal/privacy.html`  
3. Upload AAB **1.0.1+5**  
4. Government apps form + Data safety + **Contains ads: Yes** + IAP None  
5. Resubmit  

See also [`docs/STORE_ADS_CHECKLIST.md`](../docs/STORE_ADS_CHECKLIST.md).

### Full description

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

---

## Apple App Store (summary)

Full details: **[`design/APP_STORE.md`](APP_STORE.md)**

1. Create app in App Store Connect (bundle `app.citizenshipprep.finlandCitizenship`)  
2. Upload `build/ios/ipa/Finland Citizenship.ipa` via **Transporter**  
3. Same description + privacy URL + App Privacy = no data collected  
4. Screenshots 6.7" + 6.1" (iPhone only)  
5. Review notes from `APP_STORE.md` → Submit  

---

## Build commands

```bash
flutter build appbundle --release
flutter build ipa --release --export-method app-store
```
