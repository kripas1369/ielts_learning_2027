/// Today's smart revision: due vocabulary first, then recent mistakes.
class DailyRevisionPlan {
  const DailyRevisionPlan({
    required this.dueWords,
    required this.mistakes,
    required this.vocabTarget,
  });

  /// Words due by the spaced-repetition schedule (all of them).
  final int dueWords;

  /// Questions answered wrongly and not yet fixed.
  final int mistakes;

  /// How many words one smart-review session covers.
  final int vocabTarget;

  int get wordsToday => dueWords < vocabTarget ? dueWords : vocabTarget;

  bool get isEmpty => dueWords == 0 && mistakes == 0;
}

DailyRevisionPlan planDailyRevision({
  required List<String> dueVocabIds,
  required List<String> mistakeQuestionIds,
  int vocabTarget = 15,
}) {
  return DailyRevisionPlan(
    dueWords: dueVocabIds.length,
    mistakes: mistakeQuestionIds.length,
    vocabTarget: vocabTarget,
  );
}
