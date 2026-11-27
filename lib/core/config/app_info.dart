/// Display versions shown in Settings / About.
///
/// Keep [versionName] / [buildNumber] in sync with `pubspec.yaml`
/// (`version: name+build`).
abstract final class AppInfo {
  static const versionName = '1.0.0';
  static const buildNumber = '3';
  static const versionLabel = '$versionName+$buildNumber';
  static const contentVersion = 'ielts.1';
  static const brandName = 'IELTS Learning 2027';
  static const brandNameNepali = 'IELTS सिकाइ २०२७';
  static const taglineNepali = 'IELTS तयारी, नेपालीमै बुझ्नुहोस्।';
  static const taglineEnglish = 'Prepare for IELTS. Band by band.';
  static const playStoreTitle = 'IELTS Prep 2027: Academic & GT';
  static const appStoreName = 'IELTS Prep 2027';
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
  // App Store Connect Apple ID. Verify the link once the app is approved.
  static const iosStoreUrl = 'https://apps.apple.com/app/id6840021920';
  static const supportEmail = 'kripask50@gmail.com';
}
