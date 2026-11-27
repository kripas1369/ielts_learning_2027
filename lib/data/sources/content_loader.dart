import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/content/content_models.dart';
import '../../domain/listening/listening_models.dart';
import '../../domain/writing/writing_models.dart';

/// Loads the IELTS Learning 2027 content pack from bundled JSON assets.
class ContentLoader {
  static const _base = 'assets/ielts/data';

  CountryConfig? _config;
  List<Topic>? _topics;
  List<Question>? _questions;
  List<MockExam>? _mocks;
  List<VocabCategory>? _vocabCategories;
  List<VocabWord>? _vocabWords;
  List<PhraseCategory>? _phraseCategories;
  List<Phrase>? _phrases;
  List<StudyGuideArticle>? _studyArticles;
  List<Course>? _courses;
  List<SentenceItem>? _sentences;
  List<ListeningModule>? _listeningModules;
  List<ListeningScenario>? _listeningScenarios;
  List<WritingTemplate>? _writingTemplates;

  CountryConfig get config {
    final value = _config;
    if (value == null) {
      throw StateError('ContentLoader.load() must be called first');
    }
    return value;
  }

  List<Topic> get topics {
    final value = _topics;
    if (value == null) {
      throw StateError('ContentLoader.load() must be called first');
    }
    return value;
  }

  List<Question> get questions {
    final value = _questions;
    if (value == null) {
      throw StateError('ContentLoader.load() must be called first');
    }
    return value;
  }

  List<MockExam> get mocks {
    final value = _mocks;
    if (value == null) {
      throw StateError('ContentLoader.load() must be called first');
    }
    return value;
  }

  List<VocabCategory> get vocabCategories {
    final value = _vocabCategories;
    if (value == null) {
      throw StateError('ContentLoader.load() must be called first');
    }
    return value;
  }

  List<VocabWord> get vocabWords {
    final value = _vocabWords;
    if (value == null) {
      throw StateError('ContentLoader.load() must be called first');
    }
    return value;
  }

  List<Phrase> get phrases => List.unmodifiable(_phrases ?? const []);

  List<PhraseCategory> get phraseCategories =>
      List.unmodifiable(_phraseCategories ?? const []);

  List<StudyGuideArticle> get studyArticles =>
      List.unmodifiable(_studyArticles ?? const []);

  List<Course> get courses => List.unmodifiable(_courses ?? const []);

  List<SentenceItem> get sentences => List.unmodifiable(_sentences ?? const []);

  List<ListeningModule> get listeningModules =>
      List.unmodifiable(_listeningModules ?? const []);

  List<ListeningScenario> get listeningScenarios =>
      List.unmodifiable(_listeningScenarios ?? const []);

  List<WritingTemplate> get writingTemplates =>
      List.unmodifiable(_writingTemplates ?? const []);

  /// Used only when bundled JSON cannot be loaded — keeps first UI alive.
  void seedEmptyFallback() {
    _config ??= const CountryConfig(
      countryCode: 'ielts',
      examYear: 2027,
      primaryColorHex: '#0F75BC',
      uiLanguages: ['en', 'fi'],
      questionLanguages: ['en', 'fi'],
      priceDisplay: r'$9.99',
      productId: 'ielts_learning_2027_lifetime',
      freeQuestionLimit: 80,
      freeMockCount: 2,
      dailyChallengeSize: 10,
      quickSessionSize: 5,
    );
    _topics ??= const [];
    _questions ??= const [];
    _mocks ??= const [];
    _vocabCategories ??= const [];
    _vocabWords ??= const [];
    _phraseCategories ??= const [];
    _phrases ??= const [];
    _studyArticles ??= const [];
  }

  Future<void> load() async {
    final configJson = await rootBundle.loadString('$_base/app_config.json');
    _config = CountryConfig.fromJson(
      jsonDecode(configJson) as Map<String, dynamic>,
    );

    final topicsJson = await rootBundle.loadString('$_base/topics.json');
    final topicsMap = jsonDecode(topicsJson) as Map<String, dynamic>;
    _topics = (topicsMap['topics'] as List)
        .map((e) => Topic.fromJson(e as Map<String, dynamic>))
        .toList();

    final questionsJson = await rootBundle.loadString('$_base/questions.json');
    final questionsMap = jsonDecode(questionsJson) as Map<String, dynamic>;
    _questions = (questionsMap['questions'] as List)
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();

    final mocksJson = await rootBundle.loadString('$_base/mocks.json');
    final mocksMap = jsonDecode(mocksJson) as Map<String, dynamic>;
    _mocks = (mocksMap['mocks'] as List)
        .map((e) => MockExam.fromJson(e as Map<String, dynamic>))
        .toList();

    final vocabJson = await rootBundle.loadString('$_base/vocabulary.json');
    final vocabMap = jsonDecode(vocabJson) as Map<String, dynamic>;
    _vocabCategories = (vocabMap['categories'] as List)
        .map((e) => VocabCategory.fromJson(e as Map<String, dynamic>))
        .toList();
    _vocabWords = (vocabMap['words'] as List)
        .map((e) => VocabWord.fromJson(e as Map<String, dynamic>))
        .toList();

    try {
      final phrasesJson = await rootBundle.loadString('$_base/phrases.json');
      final phrasesMap = jsonDecode(phrasesJson) as Map<String, dynamic>;
      _phraseCategories = (phrasesMap['categories'] as List? ?? const [])
          .map((e) => PhraseCategory.fromJson(e as Map<String, dynamic>))
          .toList();
      _phrases = (phrasesMap['phrases'] as List)
          .map((e) => Phrase.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _phraseCategories = const [];
      _phrases = const [];
    }

    try {
      final guideJson = await rootBundle.loadString('$_base/study_guide.json');
      final guideMap = jsonDecode(guideJson) as Map<String, dynamic>;
      _studyArticles = (guideMap['articles'] as List)
          .map((e) => StudyGuideArticle.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _studyArticles = const [];
    }

    try {
      final coursesJson = await rootBundle.loadString('$_base/courses.json');
      final coursesMap = jsonDecode(coursesJson) as Map<String, dynamic>;
      _courses = (coursesMap['courses'] as List)
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _courses = const [];
    }

    try {
      final sentencesJson = await rootBundle.loadString(
        '$_base/sentences.json',
      );
      final sentencesMap = jsonDecode(sentencesJson) as Map<String, dynamic>;
      _sentences = (sentencesMap['sentences'] as List)
          .map((e) => SentenceItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _sentences = const [];
    }

    try {
      final listeningJson = await rootBundle.loadString(
        '$_base/listening.json',
      );
      final listeningMap = jsonDecode(listeningJson) as Map<String, dynamic>;
      _listeningModules = (listeningMap['modules'] as List)
          .map((e) => ListeningModule.fromJson(e as Map<String, dynamic>))
          .toList();
      _listeningScenarios = (listeningMap['scenarios'] as List)
          .map((e) => ListeningScenario.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _listeningModules = const [];
      _listeningScenarios = const [];
    }

    try {
      final writingJson = await rootBundle.loadString('$_base/writing.json');
      final writingMap = jsonDecode(writingJson) as Map<String, dynamic>;
      _writingTemplates = (writingMap['templates'] as List)
          .map((e) => WritingTemplate.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _writingTemplates = const [];
    }
  }
}
