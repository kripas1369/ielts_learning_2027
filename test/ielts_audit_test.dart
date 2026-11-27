import 'package:flutter_test/flutter_test.dart';
import 'package:ielts_learning_2027/core/config/ad_config.dart';
import 'package:ielts_learning_2027/core/services/speech_input_service.dart';
import 'package:ielts_learning_2027/core/storage/storage_service.dart';
import 'package:ielts_learning_2027/data/sources/content_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AdConfig does not leak Deutsch Sikau production IDs', () {
    expect(AdConfig.appId, isNot(contains('9127715515165521')));
    expect(AdConfig.bannerUnitId, isNot(contains('9127715515165521')));
    expect(AdConfig.interstitialUnitId, isNot(contains('9127715515165521')));
    expect(AdConfig.rewardedUnitId, isNot(contains('9127715515165521')));
    expect(AdConfig.isAdLockedMock('mock_academic_reading_practice'), isFalse);
    expect(AdConfig.isAdLockedMock('mock_mixed_skills_practice'), isTrue);
  });

  test('Hive boxes are isolated with ielts_ prefix', () {
    for (final box in [
      HiveBoxes.settings,
      HiveBoxes.progress,
      HiveBoxes.meta,
      HiveBoxes.sessions,
      HiveBoxes.bookmarks,
      HiveBoxes.notes,
      HiveBoxes.vocab,
      HiveBoxes.reports,
    ]) {
      expect(box, startsWith('ielts_'));
    }
  });

  test('SpeechInputService uses English locale for IELTS', () {
    expect(SpeechInputService.englishLocale.toLowerCase(), startsWith('en'));
  });

  test('ContentLoader loads all 11 IELTS content modules cleanly', () async {
    final loader = ContentLoader();
    await loader.load();

    expect(loader.topics, isNotEmpty);
    expect(loader.questions, isNotEmpty);
    expect(loader.mocks, isNotEmpty);
    expect(loader.vocabWords, isNotEmpty);
    expect(loader.studyArticles, isNotEmpty);
    expect(loader.phrases, isNotEmpty);
    expect(loader.sentences, isNotEmpty);
    expect(loader.courses, isNotEmpty);
    expect(loader.listeningModules, isNotEmpty);
    expect(loader.listeningScenarios, isNotEmpty);
    expect(loader.writingTemplates, isNotEmpty);
  });
}
