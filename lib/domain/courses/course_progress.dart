import '../content/content_models.dart';

/// Percent of correct answers, rounded to the nearest whole number.
int lessonPercent({required int correct, required int total}) {
  if (total <= 0) return 0;
  return (correct * 100 / total).round();
}

/// Course progress is stored as the best percent per unit id.
typedef CourseScores = Map<String, int>;

bool unitPassed(String unitId, CourseScores scores, int passPercent) =>
    (scores[unitId] ?? 0) >= passPercent;

/// The first unit is always open. Every later unit opens once the one before
/// it has been passed, so the course is taken in order.
bool unitUnlocked(
  List<CourseUnit> units,
  int index,
  CourseScores scores,
  int passPercent,
) {
  if (index <= 0) return true;
  return unitPassed(units[index - 1].id, scores, passPercent);
}

/// A course is complete once every unit in it has been passed.
bool courseCompleted(Course course, CourseScores scores) =>
    course.units.every((u) => unitPassed(u.id, scores, course.passPercent));

/// The first course is always open. Each later course opens when the one
/// before it is complete, so Band 4–5 → 5–6 → 6–7 → 7–8 is taken in order.
bool courseUnlocked(List<Course> courses, int index, CourseScores scores) {
  if (index <= 0) return true;
  return courseCompleted(courses[index - 1], scores);
}

/// The first unit the learner can work on: unlocked and not yet passed.
CourseUnit? nextOpenUnit(List<Course> courses, CourseScores scores) {
  for (var ci = 0; ci < courses.length; ci++) {
    if (!courseUnlocked(courses, ci, scores)) break;
    final course = courses[ci];
    for (var ui = 0; ui < course.units.length; ui++) {
      if (!unitUnlocked(course.units, ui, scores, course.passPercent)) break;
      final unit = course.units[ui];
      if (!unitPassed(unit.id, scores, course.passPercent)) return unit;
    }
  }
  return null;
}
