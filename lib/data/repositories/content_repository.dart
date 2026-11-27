import '../../domain/content/content_models.dart';
import '../../domain/listening/listening_models.dart';
import '../../domain/writing/writing_models.dart';
import '../sources/content_loader.dart';

class ContentRepository {
  ContentRepository(this._loader);

  final ContentLoader _loader;

  CountryConfig get config => _loader.config;

  List<Topic> getTopics() => List.unmodifiable(_loader.topics);

  Topic? getTopic(String id) {
    for (final topic in _loader.topics) {
      if (topic.id == id) return topic;
    }
    return null;
  }

  List<Question> getAllQuestions() => List.unmodifiable(_loader.questions);

  Question? getQuestion(String id) {
    for (final question in _loader.questions) {
      if (question.id == id) return question;
    }
    return null;
  }

  List<Question> getQuestionsByTopic(String topicId) => _loader.questions
      .where((q) => q.topicId == topicId)
      .toList(growable: false);

  List<Question> getQuestionsByLevel(CefrLevel level) =>
      _loader.questions.where((q) => q.level == level).toList(growable: false);

  List<Question> searchQuestions(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getAllQuestions();
    return _loader.questions
        .where(
          (question) =>
              question.prompt.toLowerCase().contains(q) ||
              (question.promptFi?.toLowerCase().contains(q) ?? false) ||
              (question.ttsText?.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);
  }

  List<MockExam> getMocks() => List.unmodifiable(_loader.mocks);

  MockExam? getMock(String id) {
    for (final mock in _loader.mocks) {
      if (mock.id == id) return mock;
    }
    return null;
  }

  List<VocabCategory> getVocabCategories() =>
      List.unmodifiable(_loader.vocabCategories);

  List<VocabWord> getVocabWords({String? categoryId}) {
    final words = _loader.vocabWords;
    if (categoryId == null) return List.unmodifiable(words);
    return words
        .where((w) => w.categoryId == categoryId)
        .toList(growable: false);
  }

  List<VocabWord> getVocabByLevel(CefrLevel level) =>
      _loader.vocabWords.where((w) => w.level == level).toList(growable: false);

  VocabWord? getVocabWord(String id) {
    for (final word in _loader.vocabWords) {
      if (word.id == id) return word;
    }
    return null;
  }

  List<Phrase> getPhrases({String? categoryId}) {
    final phrases = _loader.phrases;
    if (categoryId == null) return List.unmodifiable(phrases);
    return phrases
        .where((p) => p.categoryId == categoryId)
        .toList(growable: false);
  }

  List<PhraseCategory> getPhraseCategories() =>
      List.unmodifiable(_loader.phraseCategories);

  List<Course> getCourses() => List.unmodifiable(_loader.courses);

  Course? getCourse(String id) {
    for (final course in _loader.courses) {
      if (course.id == id) return course;
    }
    return null;
  }

  /// The course that contains [unitId], or null.
  Course? getCourseForUnit(String unitId) {
    for (final course in _loader.courses) {
      if (course.units.any((u) => u.id == unitId)) return course;
    }
    return null;
  }

  /// A unit from any course, so lessons work across every band tier.
  CourseUnit? getCourseUnit(String unitId) {
    return getCourseForUnit(unitId)?.units.firstWhere((u) => u.id == unitId);
  }

  List<SentenceItem> getSentences({String? unitId}) {
    final sentences = _loader.sentences;
    if (unitId == null) return List.unmodifiable(sentences);
    return sentences.where((s) => s.unitId == unitId).toList(growable: false);
  }

  List<ListeningModule> getListeningModules() =>
      List.unmodifiable(_loader.listeningModules);

  List<ListeningScenario> getListeningScenarios({String? moduleId}) {
    final scenarios = _loader.listeningScenarios;
    if (moduleId == null) return List.unmodifiable(scenarios);
    return scenarios
        .where((s) => s.moduleId == moduleId)
        .toList(growable: false);
  }

  ListeningScenario? getListeningScenario(String id) {
    for (final scenario in _loader.listeningScenarios) {
      if (scenario.id == id) return scenario;
    }
    return null;
  }

  List<WritingTemplate> getWritingTemplates({CefrLevel? level}) {
    final templates = _loader.writingTemplates;
    if (level == null) return List.unmodifiable(templates);
    return templates.where((t) => t.level == level).toList(growable: false);
  }

  WritingTemplate? getWritingTemplate(String id) {
    for (final template in _loader.writingTemplates) {
      if (template.id == id) return template;
    }
    return null;
  }

  List<StudyGuideArticle> getStudyArticles({String? topicId}) {
    final articles = _loader.studyArticles;
    if (topicId == null) return List.unmodifiable(articles);
    return articles.where((a) => a.topicId == topicId).toList(growable: false);
  }
}
