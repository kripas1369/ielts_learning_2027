import '../content/content_models.dart';
import '../courses/course_progress.dart';
import '../settings/app_settings.dart';

/// What the learner has done at one CEFR level.
class CefrLevelSummary {
  const CefrLevelSummary({
    required this.level,
    required this.unitsTotal,
    required this.unitsPassed,
    required this.answered,
    required this.correct,
  });

  final CefrLevel level;
  final int unitsTotal;
  final int unitsPassed;
  final int answered;
  final int correct;

  int get unitPercent =>
      unitsTotal == 0 ? 0 : (unitsPassed * 100 / unitsTotal).round();

  /// Share of exercise answers that were right, or null before any answers.
  int? get accuracyPercent =>
      answered == 0 ? null : (correct * 100 / answered).round();

  bool get complete => unitsTotal > 0 && unitsPassed >= unitsTotal;
}

/// Summaries for each band tier in order, built from course scores and per-level
/// answer counts.
List<CefrLevelSummary> summarizeCefr({
  required List<Course> courses,
  required CourseScores scores,
  required Map<CefrLevel, int> answeredByLevel,
  required Map<CefrLevel, int> correctByLevel,
}) {
  final summaries = <CefrLevelSummary>[];
  for (final level in CefrLevel.values) {
    var total = 0;
    var passed = 0;
    for (final course in courses.where((c) => c.level == level)) {
      for (final unit in course.units) {
        total++;
        if (unitPassed(unit.id, scores, course.passPercent)) passed++;
      }
    }
    summaries.add(
      CefrLevelSummary(
        level: level,
        unitsTotal: total,
        unitsPassed: passed,
        answered: answeredByLevel[level] ?? 0,
        correct: correctByLevel[level] ?? 0,
      ),
    );
  }
  return summaries;
}

/// The level the learner is working on: the first level whose course is not
/// complete. When every level is complete, that is the top tier.
CefrLevel currentCefrLevel(List<CefrLevelSummary> summaries) {
  for (final s in summaries) {
    if (s.unitsTotal > 0 && !s.complete) return s.level;
  }
  return CefrLevel.b2;
}

/// Highest level whose course is fully complete, or null.
CefrLevel? reachedCefrLevel(List<CefrLevelSummary> summaries) {
  CefrLevel? reached;
  for (final s in summaries) {
    if (s.complete) reached = s.level;
  }
  return reached;
}

/// Same as [summarizeCefr], reading answers straight from saved question
/// progress. [levelOf] maps a question id to its CEFR level (null if unknown).
List<CefrLevelSummary> summarizeCefrFromProgress({
  required List<Course> courses,
  required CourseScores scores,
  required Map<String, QuestionProgress> progress,
  required CefrLevel? Function(String questionId) levelOf,
}) {
  final answered = <CefrLevel, int>{};
  final correct = <CefrLevel, int>{};
  for (final entry in progress.entries) {
    final level = levelOf(entry.key);
    if (level == null) continue;
    answered[level] = (answered[level] ?? 0) + entry.value.answered;
    correct[level] = (correct[level] ?? 0) + entry.value.correct;
  }
  return summarizeCefr(
    courses: courses,
    scores: scores,
    answeredByLevel: answered,
    correctByLevel: correct,
  );
}
