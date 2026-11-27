import 'dart:io';

import 'package:ielts_learning_2027/data/repositories/progress_repository.dart';
import 'package:ielts_learning_2027/domain/study/study_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../helpers/hive_test_helper.dart';

void main() {
  late Directory tempDir;
  late ProgressRepository progress;
  late StudyService study;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('finland_test_');
    Hive.init(tempDir.path);
    await openTestHiveBoxes();
    progress = ProgressRepository();
    study = StudyService(progress);
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('recordStudyActivity increments streak on new day', () async {
    final first = await study.recordStudyActivity(questionsAnswered: 2);
    expect(first.meta.currentStreak, 1);
    expect(first.meta.questionsAnsweredToday, 2);
    expect(first.streakIncremented, isTrue);

    final sameDay = await study.recordStudyActivity(questionsAnswered: 1);
    expect(sameDay.meta.currentStreak, 1);
    expect(sameDay.meta.questionsAnsweredToday, 3);
    expect(sameDay.streakIncremented, isFalse);
  });

  test('markDailyChallengeComplete tracks today', () async {
    expect(study.isDailyChallengeCompleteToday(), isFalse);
    await study.markDailyChallengeComplete();
    expect(study.isDailyChallengeCompleteToday(), isTrue);
  });
}
