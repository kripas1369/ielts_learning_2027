import 'dart:io';

import 'package:ielts_learning_2027/core/services/notification_service.dart';
import 'package:ielts_learning_2027/core/services/notification_strings.dart';
import 'package:ielts_learning_2027/domain/settings/app_settings.dart';
import 'package:ielts_learning_2027/features/settings/presentation/state/settings_view_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../helpers/hive_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('finland_notify_');
    Hive.init(tempDir.path);
    await openTestHiveBoxes();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('notification service can be created', () {
    expect(NotificationService(), isA<NotificationService>());
  });

  test('applySettings with reminders off does not throw', () async {
    final service = NotificationService();
    await service.applySettings(
      const AppSettings(
        remindersEnabled: false,
        reminderFrequency: ReminderFrequency.off,
      ),
      strings: NotificationStrings.forLanguage('en'),
    );
  });
}
