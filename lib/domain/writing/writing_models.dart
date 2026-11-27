import '../content/content_models.dart';

/// One writing task: a situation, a required register (formal or informal),
/// and keyword rules that the learner's text is checked against.
class WritingTemplate {
  const WritingTemplate({
    required this.id,
    required this.level,
    required this.formal,
    required this.title,
    required this.titleNepali,
    required this.situation,
    required this.situationNepali,
    required this.greetings,
    required this.closings,
    required this.requiredGroups,
    required this.connectors,
    required this.minConnectors,
    required this.minWords,
    required this.maxWords,
    required this.forbiddenPattern,
    required this.modelAnswer,
  });

  final String id;
  final CefrLevel level;

  /// Formal letters use Sie; informal ones use du.
  final bool formal;
  final String title;
  final String titleNepali;
  final String situation;
  final String situationNepali;

  /// At least one of these openings must appear.
  final List<String> greetings;

  /// At least one of these closings must appear.
  final List<String> closings;

  /// Each inner list is a topic group: at least one word from every group
  /// must appear in the text.
  final List<List<String>> requiredGroups;
  final List<String> connectors;
  final int minConnectors;
  final int minWords;
  final int maxWords;

  /// Regex (Unicode-aware) for words that break the required register.
  final String forbiddenPattern;
  final String modelAnswer;

  factory WritingTemplate.fromJson(Map<String, dynamic> json) {
    return WritingTemplate(
      id: json['id'] as String,
      level: CefrLevel.fromString(json['level'] as String?),
      formal: json['formal'] as bool? ?? true,
      title: json['title'] as String,
      titleNepali: json['titleNepali'] as String? ?? '',
      situation: json['situation'] as String,
      situationNepali: json['situationNepali'] as String? ?? '',
      greetings: _strings(json['greetings']),
      closings: _strings(json['closings']),
      requiredGroups: [
        for (final group in (json['required'] as List? ?? const []))
          _strings(group),
      ],
      connectors: _strings(json['connectors']),
      minConnectors: json['minConnectors'] as int? ?? 0,
      minWords: json['minWords'] as int? ?? 0,
      maxWords: json['maxWords'] as int? ?? 9999,
      forbiddenPattern: json['forbiddenPattern'] as String? ?? '',
      modelAnswer: json['modelAnswer'] as String? ?? '',
    );
  }

  static List<String> _strings(Object? value) => [
    for (final item in (value as List? ?? const [])) item as String,
  ];
}
