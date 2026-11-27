import '../content/content_models.dart';
import 'course_progress.dart';

/// Runs one unit's exercises: one answer per question, then a pass/fail total.
class CourseLessonEngine {
  CourseLessonEngine({required this.questions, required this.passPercent})
    : assert(questions.isNotEmpty);

  final List<Question> questions;
  final int passPercent;

  int _index = 0;
  int _correct = 0;
  String? _selectedOptionId;

  int get index => _index;
  int get total => questions.length;
  int get correct => _correct;
  Question get current => questions[_index];

  /// True once the current question has an answer.
  bool get revealed => _selectedOptionId != null;
  String? get selectedOptionId => _selectedOptionId;

  /// True after the last question has been moved past.
  bool get finished => _index >= questions.length;

  /// Records an answer for the current question. Ignored once revealed.
  /// Returns whether the answer was right, or null if nothing was recorded.
  bool? select(String optionId) {
    if (revealed || finished) return null;
    final option = current.options.firstWhere((o) => o.id == optionId);
    _selectedOptionId = optionId;
    if (option.correct) _correct++;
    return option.correct;
  }

  void next() {
    if (!revealed || finished) return;
    _index++;
    _selectedOptionId = null;
  }

  int get percent => lessonPercent(correct: _correct, total: total);

  bool get passed => percent >= passPercent;
}
