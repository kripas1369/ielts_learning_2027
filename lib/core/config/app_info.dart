/// Display versions shown in Settings / About.
///
/// Keep [versionName] / [buildNumber] in sync with `pubspec.yaml`
/// (`version: name+build`).
abstract final class AppInfo {
  static const versionName = '1.0.0';
  static const buildNumber = '1';
  static const versionLabel = '$versionName+$buildNumber';
  static const contentVersion = 'ielts.1';
  static const brandName = 'IELTS Learning 2027';
  static const brandNameNepali = 'IELTS सिकाइ २०२७';
  static const taglineNepali = 'IELTS तयारी, नेपालीमै बुझ्नुहोस्।';
  static const taglineEnglish = 'Prepare for IELTS. Band by band.';
  static const playStoreTitle = 'IELTS Learning 2027: Academic & GT';
  static const appStoreName = 'IELTS Learning 2027';
  static const privacyPolicyUrl =
      'https://kripas1369.github.io/ielts-learning-2027-legal/privacy.html';
  static const termsUrl =
      'https://kripas1369.github.io/ielts-learning-2027-legal/terms.html';
  static const versionCheckUrl =
      'https://kripas1369.github.io/ielts-learning-2027-legal/version.json';
  // TODO(launch): verify once the app is live on Google Play. Package name is
  // app.ieltslearning2027.prep.
  static const androidStoreUrl =
      'https://play.google.com/store/apps/details?id=app.ieltslearning2027.prep';
  // TODO(launch): replace with https://apps.apple.com/app/id<NUMERIC_ID> once
  // the iOS app is created in App Store Connect (bundle app.ieltslearning2027.prep).
  // Also verify the store links on the legal/website pages.
  static const iosStoreUrl =
      'https://apps.apple.com/search?term=IELTS+Learning+2027';
  static const supportEmail = 'kripask50@gmail.com';
}
