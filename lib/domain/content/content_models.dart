/// Difficulty tier for a question, word, or unit. The stored keys (a1..b2) are kept
/// for JSON compatibility; learners see the IELTS band range from [code].
enum CefrLevel {
  a1,
  a2,
  b1,
  b2;

  /// Learner-facing label: the IELTS band range this tier prepares for.
  String get code => switch (this) {
        CefrLevel.a1 => 'Band 4–5',
        CefrLevel.a2 => 'Band 5–6',
        CefrLevel.b1 => 'Band 6–7',
        CefrLevel.b2 => 'Band 7–8',
      };

  static CefrLevel fromString(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'a2' => CefrLevel.a2,
      'b1' => CefrLevel.b1,
      'b2' => CefrLevel.b2,
      _ => CefrLevel.a1,
    };
  }
}

class QuestionOption {
  const QuestionOption({
    required this.id,
    required this.text,
    required this.correct,
  });

  final String id;
  final String text;
  final bool correct;

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      id: json['id'] as String,
      text: json['text'] as String,
      correct: json['correct'] as bool? ?? false,
    );
  }
}

class QuestionWordHelp {
  const QuestionWordHelp({
    required this.id,
    required this.term,
    required this.gloss,
  });

  final String id;
  final String term;
  final String gloss;

  factory QuestionWordHelp.fromJson(Map<String, dynamic> json) {
    return QuestionWordHelp(
      id: json['id'] as String,
      term: json['term'] as String,
      gloss: json['gloss'] as String,
    );
  }
}

class Question {
  const Question({
    required this.id,
    required this.topicId,
    required this.prompt,
    required this.options,
    this.promptFi,
    this.explanation,
    this.explanationEn,
    this.sourceTitle,
    this.imageAsset,
    this.audioAsset,
    this.ttsText,
    this.level = CefrLevel.a1,
    this.skill = 'vocabulary',
    this.wordHelp = const [],
  });

  final String id;
  final String topicId;
  final String prompt;

  /// Nepali prompt stem (legacy JSON key `promptFi`).
  final String? promptFi;
  final List<QuestionOption> options;

  /// Primary Nepali/bilingual explanation shown after answering.
  final String? explanation;

  /// Optional English-only explanation.
  final String? explanationEn;
  final String? sourceTitle;
  final String? imageAsset;
  final String? audioAsset;

  /// Exact English text spoken by the English TTS voice (never Nepali text).
  final String? ttsText;
  final CefrLevel level;

  /// Learning skill: vocabulary, grammar, articles, reading, listening.
  final String skill;
  final List<QuestionWordHelp> wordHelp;

  QuestionOption? get correctOption => options
      .cast<QuestionOption?>()
      .firstWhere((o) => o!.correct, orElse: () => null);

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      topicId: json['topicId'] as String,
      prompt: json['prompt'] as String,
      promptFi: json['promptFi'] as String?,
      options: (json['options'] as List)
          .map((e) => QuestionOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      explanation: json['explanation'] as String?,
      explanationEn: json['explanationEn'] as String?,
      sourceTitle: json['sourceTitle'] as String?,
      imageAsset: json['imageAsset'] as String?,
      audioAsset: json['audioAsset'] as String?,
      ttsText: json['ttsText'] as String?,
      level: CefrLevel.fromString(json['level'] as String?),
      skill: json['skill'] as String? ?? 'vocabulary',
      wordHelp:
          (json['wordHelp'] as List?)
              ?.map((e) => QuestionWordHelp.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class Topic {
  const Topic({
    required this.id,
    required this.title,
    required this.questionCount,
    this.premiumLocked = false,
    this.level = CefrLevel.a1,
  });

  final String id;
  final String title;
  final int questionCount;
  final bool premiumLocked;
  final CefrLevel level;

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      title: json['title'] as String,
      questionCount: json['questionCount'] as int,
      premiumLocked: json['premiumLocked'] as bool? ?? false,
      level: CefrLevel.fromString(json['level'] as String?),
    );
  }
}

class CountryConfig {
  const CountryConfig({
    required this.countryCode,
    required this.examYear,
    required this.primaryColorHex,
    required this.uiLanguages,
    required this.questionLanguages,
    required this.priceDisplay,
    required this.freeMockCount,
    required this.dailyChallengeSize,
    required this.quickSessionSize,
    this.productId,
    this.freeQuestionLimit = 200,
  });

  final String countryCode;
  final int examYear;
  final String primaryColorHex;
  final List<String> uiLanguages;
  final List<String> questionLanguages;
  final String priceDisplay;
  final String? productId;
  final int freeQuestionLimit;
  final int freeMockCount;
  final int dailyChallengeSize;
  final int quickSessionSize;

  factory CountryConfig.fromJson(Map<String, dynamic> json) {
    final premium = json['premium'] as Map<String, dynamic>? ?? {};
    return CountryConfig(
      countryCode: json['countryCode'] as String,
      examYear: json['examYear'] as int,
      primaryColorHex: json['primaryColor'] as String,
      uiLanguages: (json['uiLanguages'] as List).cast<String>(),
      questionLanguages: (json['questionLanguages'] as List).cast<String>(),
      priceDisplay: premium['priceDisplay'] as String? ?? r'$9.99',
      productId: premium['productId'] as String?,
      freeQuestionLimit: premium['freeQuestionLimit'] as int? ?? 200,
      freeMockCount: premium['freeMockCount'] as int? ?? 1,
      dailyChallengeSize: json['dailyChallengeSize'] as int? ?? 10,
      quickSessionSize: json['quickSessionSize'] as int? ?? 5,
    );
  }
}

class MockExam {
  const MockExam({
    required this.id,
    required this.title,
    required this.questionCount,
    required this.minutes,
    this.premiumLocked = false,
    this.questionIds = const [],
    this.level = CefrLevel.a1,
    this.examStyle = 'general',
  });

  final String id;
  final String title;
  final int questionCount;
  final int minutes;
  final bool premiumLocked;
  final List<String> questionIds;
  final CefrLevel level;

  /// Original practice style: general, goethe_style, telc_style, osd_style.
  final String examStyle;

  factory MockExam.fromJson(Map<String, dynamic> json) {
    return MockExam(
      id: json['id'] as String,
      title: json['title'] as String,
      questionCount: json['questionCount'] as int,
      minutes: json['minutes'] as int,
      premiumLocked: json['premiumLocked'] as bool? ?? false,
      questionIds: (json['questionIds'] as List?)?.cast<String>() ?? const [],
      level: CefrLevel.fromString(json['level'] as String?),
      examStyle: json['examStyle'] as String? ?? 'general',
    );
  }
}

class VocabWord {
  const VocabWord({
    required this.id,
    required this.term,
    required this.gloss,
    required this.categoryId,
    this.plural,
    this.nepaliMeaning,
    this.englishMeaning,
    this.pronunciation,
    this.exampleTerm,
    this.exampleGloss,
    this.exampleEn,
    this.audioAsset,
    this.level = CefrLevel.a1,
    this.difficulty = 1,
  });

  final String id;
  final String term;
  final String gloss;
  final String categoryId;

  /// Verified plural form (e.g., `die Tische`, `(Sg.)`, or `(Pl.)`).
  final String? plural;
  final String? nepaliMeaning;
  final String? englishMeaning;
  final String? pronunciation;
  final String? exampleTerm;

  /// Nepali translation of [exampleTerm].
  final String? exampleGloss;

  /// English translation of [exampleTerm].
  final String? exampleEn;

  /// Bundled MP3 recording of the English term, when one exists.
  final String? audioAsset;
  final CefrLevel level;

  /// 1 = core beginner, 2 = standard, 3 = extended.
  final int difficulty;

  String get resolvedNepali =>
      (nepaliMeaning != null && nepaliMeaning!.trim().isNotEmpty)
      ? nepaliMeaning!.trim()
      : gloss.split(' / ').first.trim();

  String get resolvedEnglish {
    if (englishMeaning != null && englishMeaning!.trim().isNotEmpty) {
      return englishMeaning!.trim();
    }
    final parts = gloss.split(' / ');
    return parts.length > 1 ? parts.sublist(1).join(' / ').trim() : gloss;
  }

  factory VocabWord.fromJson(Map<String, dynamic> json) {
    return VocabWord(
      id: json['id'] as String,
      term: json['term'] as String,
      gloss: json['gloss'] as String,
      categoryId: json['categoryId'] as String,
      plural: json['plural'] as String?,
      nepaliMeaning: json['nepaliMeaning'] as String?,
      englishMeaning: json['englishMeaning'] as String?,
      pronunciation: json['pronunciation'] as String?,
      exampleTerm: json['exampleTerm'] as String?,
      exampleGloss: json['exampleGloss'] as String?,
      exampleEn: json['exampleEn'] as String?,
      audioAsset: json['audioAsset'] as String?,
      level: CefrLevel.fromString(json['level'] as String?),
      difficulty: json['difficulty'] as int? ?? 1,
    );
  }
}

class PhraseCategory {
  const PhraseCategory({required this.id, required this.title});

  final String id;
  final String title;

  factory PhraseCategory.fromJson(Map<String, dynamic> json) {
    return PhraseCategory(
      id: json['id'] as String,
      title: json['title'] as String,
    );
  }
}

class Phrase {
  const Phrase({
    required this.id,
    required this.term,
    required this.gloss,
    required this.categoryId,
    this.englishGloss,
    this.audioAsset,
    this.level = CefrLevel.a1,
  });

  final String id;
  final String term;
  final String gloss;
  final String categoryId;
  final String? englishGloss;

  /// Bundled MP3 recording of the English phrase, when one exists.
  final String? audioAsset;
  final CefrLevel level;

  factory Phrase.fromJson(Map<String, dynamic> json) {
    return Phrase(
      id: json['id'] as String,
      term: json['term'] as String,
      gloss: json['gloss'] as String,
      categoryId: json['categoryId'] as String? ?? 'general',
      englishGloss: json['englishGloss'] as String?,
      audioAsset: json['audioAsset'] as String?,
      level: CefrLevel.fromString(json['level'] as String?),
    );
  }
}

class StudyGuideArticle {
  const StudyGuideArticle({
    required this.id,
    required this.topicId,
    required this.title,
    required this.summary,
    required this.body,
    this.sourceTitle,
    this.level = CefrLevel.a1,
  });

  final String id;
  final String topicId;
  final String title;
  final String summary;
  final List<String> body;
  final String? sourceTitle;
  final CefrLevel level;

  factory StudyGuideArticle.fromJson(Map<String, dynamic> json) {
    return StudyGuideArticle(
      id: json['id'] as String,
      topicId: json['topicId'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      body: (json['body'] as List).cast<String>(),
      sourceTitle: json['sourceTitle'] as String?,
      level: CefrLevel.fromString(json['level'] as String?),
    );
  }
}

class VocabCategory {
  const VocabCategory({
    required this.id,
    required this.title,
    required this.wordCount,
    this.premiumLocked = false,
  });

  final String id;
  final String title;
  final int wordCount;
  final bool premiumLocked;

  factory VocabCategory.fromJson(Map<String, dynamic> json) {
    return VocabCategory(
      id: json['id'] as String,
      title: json['title'] as String,
      wordCount: json['wordCount'] as int,
      premiumLocked: json['premiumLocked'] as bool? ?? false,
    );
  }
}

/// One lesson unit inside a [Course]. Each unit is a single lesson whose
/// exercises are existing questions from the bank.
class CourseUnit {
  const CourseUnit({
    required this.id,
    required this.order,
    required this.title,
    required this.titleNepali,
    required this.level,
    required this.objectives,
    required this.objectivesNepali,
    required this.grammarNote,
    required this.grammarNoteNepali,
    required this.questionIds,
    required this.sentenceIds,
  });

  final String id;
  final int order;
  final String title;
  final String titleNepali;
  final CefrLevel level;
  final List<String> objectives;
  final List<String> objectivesNepali;
  final String grammarNote;
  final String grammarNoteNepali;

  /// Exercise question ids, in lesson order.
  final List<String> questionIds;

  /// Sentence-builder item ids that practise this unit's grammar.
  final List<String> sentenceIds;

  factory CourseUnit.fromJson(Map<String, dynamic> json) {
    return CourseUnit(
      id: json['id'] as String,
      order: json['order'] as int? ?? 0,
      title: json['title'] as String,
      titleNepali: json['titleNepali'] as String? ?? '',
      level: CefrLevel.fromString(json['level'] as String?),
      objectives: (json['objectives'] as List? ?? const []).cast<String>(),
      objectivesNepali: (json['objectivesNepali'] as List? ?? const [])
          .cast<String>(),
      grammarNote: json['grammarNote'] as String? ?? '',
      grammarNoteNepali: json['grammarNoteNepali'] as String? ?? '',
      questionIds: (json['questionIds'] as List? ?? const []).cast<String>(),
      sentenceIds: (json['sentenceIds'] as List? ?? const []).cast<String>(),
    );
  }
}

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.level,
    required this.passPercent,
    required this.units,
  });

  final String id;
  final String title;
  final CefrLevel level;

  /// Percent of exercises a learner must get right to complete a unit.
  final int passPercent;
  final List<CourseUnit> units;

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      title: json['title'] as String,
      level: CefrLevel.fromString(json['level'] as String?),
      passPercent: json['passPercent'] as int? ?? 70,
      units:
          (json['units'] as List)
              .map((e) => CourseUnit.fromJson(e as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => a.order.compareTo(b.order)),
    );
  }
}

/// A sentence-builder item: the learner rebuilds [tokens] in order.
class SentenceItem {
  const SentenceItem({
    required this.id,
    required this.unitId,
    required this.text,
    required this.tokens,
    required this.ne,
    required this.en,
    required this.explanation,
    required this.explanationNepali,
    this.level = CefrLevel.a1,
  });

  final String id;
  final String unitId;

  /// Exact English sentence. Safe to send to the English TTS voice.
  final String text;

  /// Words of [de] in correct order.
  final List<String> tokens;
  final String ne;
  final String en;
  final String explanation;
  final String explanationNepali;
  final CefrLevel level;

  factory SentenceItem.fromJson(Map<String, dynamic> json) {
    return SentenceItem(
      id: json['id'] as String,
      unitId: json['unitId'] as String,
      text: json['text'] as String,
      tokens: (json['tokens'] as List).cast<String>(),
      ne: json['ne'] as String? ?? '',
      en: json['en'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      explanationNepali: json['explanationNepali'] as String? ?? '',
      level: CefrLevel.fromString(json['level'] as String?),
    );
  }
}
