import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import '../../l10n/app_localizations_fi.dart';
import '../../l10n/app_localizations_fr.dart';

/// Localized notification copy resolved without a [BuildContext].
class NotificationStrings {
  const NotificationStrings({
    required this.channelName,
    required this.channelDescription,
    required this.title,
    required this.body,
  });

  final String channelName;
  final String channelDescription;
  final String title;
  final String body;

  static NotificationStrings forLanguage(String languageCode) {
    final AppL10n l10n = switch (languageCode) {
      'fi' => AppL10nFi(),
      'fr' => AppL10nFr(),
      _ => AppL10nEn(),
    };
    return NotificationStrings(
      channelName: l10n.notificationChannelName,
      channelDescription: l10n.notificationChannelDescription,
      title: l10n.notificationDailyTitle,
      body: l10n.notificationDailyBody,
    );
  }
}
