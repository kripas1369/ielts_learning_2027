import 'package:ielts_learning_2027/core/storage/storage_service.dart';
import 'package:hive/hive.dart';

Future<void> openTestHiveBoxes() async {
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
