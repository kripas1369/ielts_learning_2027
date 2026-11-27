import 'package:hive_flutter/hive_flutter.dart';

abstract final class HiveBoxes {
  // Prefixed so IELTS Learning 2027 never shares Hive data with other apps.
  static const settings = 'ielts_settings';
  static const progress = 'ielts_progress';
  static const meta = 'ielts_meta';
  static const sessions = 'ielts_sessions';
  static const bookmarks = 'ielts_bookmarks';
  static const notes = 'ielts_notes';
  static const vocab = 'ielts_vocab';
  static const reports = 'ielts_reports';
}

abstract final class StorageService {
  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(HiveBoxes.settings),
      Hive.openBox(HiveBoxes.progress),
      Hive.openBox(HiveBoxes.meta),
      Hive.openBox(HiveBoxes.sessions),
      Hive.openBox(HiveBoxes.bookmarks),
      Hive.openBox(HiveBoxes.notes),
      Hive.openBox(HiveBoxes.vocab),
      Hive.openBox(HiveBoxes.reports),
    ]);
  }

  static Box get settings => Hive.box(HiveBoxes.settings);
  static Box get progress => Hive.box(HiveBoxes.progress);
  static Box get meta => Hive.box(HiveBoxes.meta);
  static Box get sessions => Hive.box(HiveBoxes.sessions);
  static Box get bookmarks => Hive.box(HiveBoxes.bookmarks);
  static Box get notes => Hive.box(HiveBoxes.notes);
  static Box get vocab => Hive.box(HiveBoxes.vocab);
  static Box get reports => Hive.box(HiveBoxes.reports);
}
