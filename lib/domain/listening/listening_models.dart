import '../content/content_models.dart';

/// A group of listening scenarios, e.g. "Academic Listening Part 1".
class ListeningModule {
  const ListeningModule({
    required this.id,
    required this.title,
    required this.titleNepali,
    required this.description,
    required this.descriptionNepali,
  });

  factory ListeningModule.fromJson(Map<String, dynamic> json) {
    return ListeningModule(
      id: json['id'] as String,
      title: json['title'] as String,
      titleNepali: json['titleNepali'] as String? ?? '',
      description: json['description'] as String? ?? '',
      descriptionNepali: json['descriptionNepali'] as String? ?? '',
    );
  }

  final String id;
  final String title;
  final String titleNepali;
  final String description;
  final String descriptionNepali;
}

/// One spoken line of a dialogue. [text] is the English line that is spoken.
class ListeningLine {
  const ListeningLine({
    required this.speaker,
    required this.text,
    required this.ne,
    required this.en,
  });

  factory ListeningLine.fromJson(Map<String, dynamic> json) {
    return ListeningLine(
      speaker: json['speaker'] as String? ?? '',
      text: json['text'] as String,
      ne: json['ne'] as String? ?? '',
      en: json['en'] as String? ?? '',
    );
  }

  final String speaker;
  final String text;
  final String ne;
  final String en;
}

/// A comprehension question. [options] are bilingual; exactly one is correct.
class ListeningQuestion {
  const ListeningQuestion({
    required this.prompt,
    required this.promptNepali,
    required this.options,
    required this.answerIndex,
  });

  factory ListeningQuestion.fromJson(Map<String, dynamic> json) {
    return ListeningQuestion(
      prompt: json['prompt'] as String,
      promptNepali: json['promptNepali'] as String? ?? '',
      options: (json['options'] as List)
          .map((e) => ListeningOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      answerIndex: json['answerIndex'] as int,
    );
  }

  final String prompt;
  final String promptNepali;
  final List<ListeningOption> options;
  final int answerIndex;

  bool isCorrect(int optionIndex) => optionIndex == answerIndex;
}

class ListeningOption {
  const ListeningOption({required this.en, required this.ne});

  factory ListeningOption.fromJson(Map<String, dynamic> json) {
    return ListeningOption(
      en: json['en'] as String,
      ne: json['ne'] as String? ?? '',
    );
  }

  final String en;
  final String ne;
}

/// A fill-in-the-blank on one line. The learner picks the missing English word.
class ListeningBlank {
  const ListeningBlank({
    required this.lineIndex,
    required this.options,
    required this.answerIndex,
  });

  factory ListeningBlank.fromJson(Map<String, dynamic> json) {
    return ListeningBlank(
      lineIndex: json['lineIndex'] as int,
      options: (json['options'] as List).cast<String>(),
      answerIndex: json['answerIndex'] as int,
    );
  }

  final int lineIndex;
  final List<String> options;
  final int answerIndex;

  String get answer => options[answerIndex];

  /// The line with the answer replaced by a gap, for display.
  String gapped(String line) {
    final pattern = RegExp(
      '(?<![\\wäöüÄÖÜß])${RegExp.escape(answer)}(?![\\wäöüÄÖÜß])',
    );
    return line.replaceFirst(pattern, '_____');
  }
}

/// A listening scenario: dialogue audio, transcript, one question and one gap.
class ListeningScenario {
  const ListeningScenario({
    required this.id,
    required this.moduleId,
    required this.level,
    required this.title,
    required this.titleNepali,
    required this.lines,
    required this.questions,
    required this.blank,
  });

  factory ListeningScenario.fromJson(Map<String, dynamic> json) {
    return ListeningScenario(
      id: json['id'] as String,
      moduleId: json['moduleId'] as String,
      level: CefrLevel.fromString(json['level'] as String?),
      title: json['title'] as String,
      titleNepali: json['titleNepali'] as String? ?? '',
      lines: (json['lines'] as List)
          .map((e) => ListeningLine.fromJson(e as Map<String, dynamic>))
          .toList(),
      questions: (json['questions'] as List)
          .map((e) => ListeningQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      blank: ListeningBlank.fromJson(json['blank'] as Map<String, dynamic>),
    );
  }

  final String id;
  final String moduleId;
  final CefrLevel level;
  final String title;
  final String titleNepali;
  final List<ListeningLine> lines;
  final List<ListeningQuestion> questions;
  final ListeningBlank blank;
}
