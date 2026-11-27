import 'writing_models.dart';

enum WritingIssueKind {
  missingGreeting,
  missingClosing,
  tooShort,
  tooLong,
  missingKeywordGroup,
  missingConnector,
  wrongRegister,
}

class WritingIssue {
  const WritingIssue(this.kind, {this.options = const [], this.count});

  final WritingIssueKind kind;

  /// Accepted phrases for missing greetings, closings or keyword groups.
  final List<String> options;

  /// Word limit or connector count, when the rule has one.
  final int? count;
}

class WritingCheckResult {
  const WritingCheckResult({required this.wordCount, required this.issues});

  final int wordCount;
  final List<WritingIssue> issues;

  bool get passed => issues.isEmpty;
}

/// Rule-based feedback for a short letter. It checks structure and register,
/// not grammar: the model answer shows what a full answer looks like.
class WritingChecker {
  const WritingChecker._();

  static final _wordPattern = RegExp(r"[\p{L}\p{N}'’-]+", unicode: true);

  static int countWords(String text) => _wordPattern.allMatches(text).length;

  static WritingCheckResult check(WritingTemplate template, String text) {
    final normalized = text.toLowerCase();
    final words = countWords(text);
    final issues = <WritingIssue>[];

    if (template.greetings.isNotEmpty &&
        !_containsAny(normalized, template.greetings)) {
      issues.add(
        WritingIssue(
          WritingIssueKind.missingGreeting,
          options: template.greetings,
        ),
      );
    }
    if (template.closings.isNotEmpty &&
        !_containsAny(normalized, template.closings)) {
      issues.add(
        WritingIssue(
          WritingIssueKind.missingClosing,
          options: template.closings,
        ),
      );
    }
    if (words < template.minWords) {
      issues.add(
        WritingIssue(WritingIssueKind.tooShort, count: template.minWords),
      );
    }
    if (words > template.maxWords) {
      issues.add(
        WritingIssue(WritingIssueKind.tooLong, count: template.maxWords),
      );
    }
    for (final group in template.requiredGroups) {
      if (!_containsAny(normalized, group)) {
        issues.add(
          WritingIssue(WritingIssueKind.missingKeywordGroup, options: group),
        );
      }
    }
    if (template.minConnectors > 0) {
      final found = template.connectors
          .where((c) => _containsWord(normalized, c.toLowerCase()))
          .length;
      if (found < template.minConnectors) {
        issues.add(
          WritingIssue(
            WritingIssueKind.missingConnector,
            options: template.connectors,
            count: template.minConnectors,
          ),
        );
      }
    }
    if (template.forbiddenPattern.isNotEmpty &&
        RegExp(template.forbiddenPattern, unicode: true).hasMatch(text)) {
      issues.add(const WritingIssue(WritingIssueKind.wrongRegister));
    }
    return WritingCheckResult(wordCount: words, issues: issues);
  }

  static bool _containsAny(String normalized, List<String> phrases) =>
      phrases.any((p) => _containsWord(normalized, p.toLowerCase()));

  static bool _containsWord(String normalized, String phrase) {
    if (phrase.isEmpty) return false;
    final pattern = RegExp(
      '(?<![\\p{L}\\p{N}])${RegExp.escape(phrase)}(?![\\p{L}\\p{N}])',
      unicode: true,
    );
    return pattern.hasMatch(normalized);
  }
}
