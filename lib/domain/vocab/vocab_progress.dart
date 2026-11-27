/// Per-word vocabulary progress stored in Hive (`ds_vocab`).
///
/// Besides simple counters this carries SM-2 spaced-repetition state. All SRS
/// fields have safe defaults, so records written before Phase 2 load unchanged
/// and words with no `nextReviewMillis` are treated as new, not due.
class VocabWordProgress {
  const VocabWordProgress({
    this.correct = 0,
    this.wrong = 0,
    this.saved = false,
    this.difficult = false,
    this.lastReviewedMillis,
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easeFactor = defaultEase,
    this.nextReviewMillis,
  });

  static const double defaultEase = 2.5;
  static const double minEase = 1.3;

  /// SM-2 quality grade used for a correct answer and for a wrong answer.
  static const int gradeCorrect = 4;
  static const int gradeWrong = 1;

  final int correct;
  final int wrong;
  final bool saved;
  final bool difficult;
  final int? lastReviewedMillis;

  /// Consecutive successful reviews (SM-2 `n`). A failed review resets it.
  final int repetitions;

  /// Days until the next review once scheduled (SM-2 `I`).
  final int intervalDays;

  /// SM-2 ease factor (`EF`), never below [minEase].
  final double easeFactor;

  /// Epoch millis when the word becomes due. Null means never scheduled.
  final int? nextReviewMillis;

  int get attempts => correct + wrong;

  /// True once a scheduled review time has passed.
  bool isDue(int nowMillis) =>
      nextReviewMillis != null && nextReviewMillis! <= nowMillis;

  VocabWordProgress copyWith({
    int? correct,
    int? wrong,
    bool? saved,
    bool? difficult,
    int? lastReviewedMillis,
    int? repetitions,
    int? intervalDays,
    double? easeFactor,
    int? nextReviewMillis,
  }) {
    return VocabWordProgress(
      correct: correct ?? this.correct,
      wrong: wrong ?? this.wrong,
      saved: saved ?? this.saved,
      difficult: difficult ?? this.difficult,
      lastReviewedMillis: lastReviewedMillis ?? this.lastReviewedMillis,
      repetitions: repetitions ?? this.repetitions,
      intervalDays: intervalDays ?? this.intervalDays,
      easeFactor: easeFactor ?? this.easeFactor,
      nextReviewMillis: nextReviewMillis ?? this.nextReviewMillis,
    );
  }

  /// Records one answer: counters, difficulty flag, and the SM-2 schedule.
  VocabWordProgress recordAnswer({
    required bool isCorrect,
    int? nowMillis,
  }) {
    final now = nowMillis ?? DateTime.now().millisecondsSinceEpoch;
    final scheduled = scheduleReview(
      quality: isCorrect ? gradeCorrect : gradeWrong,
      nowMillis: now,
    );
    return scheduled.copyWith(
      correct: isCorrect ? correct + 1 : correct,
      wrong: isCorrect ? wrong : wrong + 1,
      difficult: !isCorrect ? true : difficult,
      lastReviewedMillis: now,
    );
  }

  /// SM-2 update for a review graded 0..5. Public for direct unit testing.
  VocabWordProgress scheduleReview({
    required int quality,
    required int nowMillis,
  }) {
    final q = quality.clamp(0, 5);
    final int nextReps;
    final int nextInterval;
    if (q < 3) {
      nextReps = 0;
      nextInterval = 1;
    } else {
      nextReps = repetitions + 1;
      nextInterval = switch (nextReps) {
        1 => 1,
        2 => 6,
        _ => (intervalDays * easeFactor).round(),
      };
    }
    final penalty = 5 - q;
    final nextEase = (easeFactor +
            (0.1 - penalty * (0.08 + penalty * 0.02)))
        .clamp(minEase, double.infinity)
        .toDouble();
    final dueAt = nowMillis + nextInterval * Duration.millisecondsPerDay;
    return copyWith(
      repetitions: nextReps,
      intervalDays: nextInterval,
      easeFactor: nextEase,
      nextReviewMillis: dueAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'correct': correct,
    'wrong': wrong,
    'saved': saved,
    'difficult': difficult,
    'lastReviewedMillis': lastReviewedMillis,
    'repetitions': repetitions,
    'intervalDays': intervalDays,
    'easeFactor': easeFactor,
    'nextReviewMillis': nextReviewMillis,
  };

  factory VocabWordProgress.fromJson(Map<dynamic, dynamic> json) {
    return VocabWordProgress(
      correct: json['correct'] as int? ?? 0,
      wrong: json['wrong'] as int? ?? 0,
      saved: json['saved'] as bool? ?? false,
      difficult: json['difficult'] as bool? ?? false,
      lastReviewedMillis: json['lastReviewedMillis'] as int?,
      repetitions: json['repetitions'] as int? ?? 0,
      intervalDays: json['intervalDays'] as int? ?? 0,
      easeFactor: (json['easeFactor'] as num?)?.toDouble() ?? defaultEase,
      nextReviewMillis: json['nextReviewMillis'] as int?,
    );
  }
}
