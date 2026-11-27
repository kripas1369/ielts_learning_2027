import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/settings/app_settings.dart';
import 'notification_strings.dart';
import '../../features/settings/presentation/state/settings_view_state.dart'
    show ReminderFrequency;

/// Local study reminders. No server, no push payloads.
class NotificationService {
  NotificationService();

  static const studyReminderBaseId = 1001;
  static const launchPayloadDaily = 'daily_reminder';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  String? _pendingPayload;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      tz_data.initializeTimeZones();
      await _configureLocalTimezone();
    } catch (error, stack) {
      debugPrint('Timezone setup failed, using UTC: $error\n$stack');
      tz.setLocalLocation(tz.UTC);
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (response) {
        _pendingPayload = response.payload;
      },
    );
    _initialized = true;
  }

  Future<void> _configureLocalTimezone() async {
    String timeZoneName;
    try {
      timeZoneName = await FlutterTimezone.getLocalTimezone().timeout(
        const Duration(seconds: 3),
      );
    } catch (_) {
      timeZoneName = 'UTC';
    }

    timeZoneName = _normalizeTimeZoneName(timeZoneName);

    try {
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      // Common iOS aliases / missing DB entries.
      final fallback = switch (timeZoneName) {
        'GMT' || 'GMT+0' || 'GMT-0' || 'UTC' => tz.UTC,
        _ => tz.UTC,
      };
      tz.setLocalLocation(fallback);
    }
  }

  String _normalizeTimeZoneName(String name) {
    final trimmed = name.trim();
    return switch (trimmed) {
      'GMT' || 'GMT+0' || 'GMT-0' || 'Etc/GMT' => 'UTC',
      'Europe/Kiev' => 'Europe/Kyiv',
      _ => trimmed,
    };
  }

  String? consumeLaunchPayload() {
    final payload = _pendingPayload;
    _pendingPayload = null;
    return payload;
  }

  Future<bool> checkPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.areNotificationsEnabled();
      return granted ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final settings = await ios.checkPermissions();
      return settings?.isEnabled ?? false;
    }
    return true;
  }

  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: false,
        sound: true,
      );
      return granted ?? false;
    }
    return true;
  }

  Future<void> applySettings(
    AppSettings settings, {
    NotificationStrings? strings,
  }) async {
    if (_initialized) {
      await cancelAll();
    }
    if (!settings.remindersEnabled ||
        settings.reminderFrequency == ReminderFrequency.off) {
      return;
    }

    await initialize();

    final permitted = await checkPermission();
    if (!permitted) return;

    final copy =
        strings ?? NotificationStrings.forLanguage(settings.uiLanguageCode);
    final weekdays = _weekdaysFor(settings);
    var id = studyReminderBaseId;
    for (final weekday in weekdays) {
      await _scheduleWeekday(
        id: id++,
        weekday: weekday,
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
        strings: copy,
      );
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  List<int> _weekdaysFor(AppSettings settings) {
    return switch (settings.reminderFrequency) {
      ReminderFrequency.daily => [1, 2, 3, 4, 5, 6, 7],
      ReminderFrequency.weekdays => [1, 2, 3, 4, 5],
      ReminderFrequency.custom => settings.customWeekdays.toList()..sort(),
      ReminderFrequency.off => <int>[],
    };
  }

  Future<void> _scheduleWeekday({
    required int id,
    required int weekday,
    required int hour,
    required int minute,
    required NotificationStrings strings,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      strings.title,
      strings.body,
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'study_reminders',
          strings.channelName,
          channelDescription: strings.channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: false,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: launchPayloadDaily,
    );
  }
}
