/// How a study session was started.
enum SessionKind {
  daily,
  topic,
  smart,
  quick,
  continueSession,
  saved,
  mistakes,
  random,
  difficult,
  mock,
}

/// In-progress session persisted for resume.
class ActiveSession {
  const ActiveSession({
    required this.kind,
    required this.questionIds,
    required this.currentIndex,
    required this.answers,
    this.topicId,
    this.title,
    this.startedAt,
    this.examEndsAt,
    this.mockId,
    this.pausedAt,
  });

  final SessionKind kind;
  final List<String> questionIds;
  final int currentIndex;
  final Map<String, String> answers;
  final String? topicId;
  final String? title;
  final DateTime? startedAt;

  /// Mock exams only. When set, the player runs in exam mode with a countdown.
  final DateTime? examEndsAt;

  /// Fixed mock exam from content pack, when applicable.
  final String? mockId;

  /// When set, the exam is paused and the countdown is frozen. Only meaningful
  /// while [isExamMode] is true.
  final DateTime? pausedAt;

  bool get isEmpty => questionIds.isEmpty;

  bool get isExamMode => kind == SessionKind.mock && examEndsAt != null;

  bool get isPaused => pausedAt != null;

  Duration? get timeRemaining {
    if (examEndsAt == null) return null;
    // While paused the countdown does not tick — freeze at the paused moment.
    final reference = pausedAt ?? DateTime.now();
    final remaining = examEndsAt!.difference(reference);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'questionIds': questionIds,
    'currentIndex': currentIndex,
    'answers': answers,
    'topicId': topicId,
    'title': title,
    'startedAt': startedAt?.toIso8601String(),
    'examEndsAt': examEndsAt?.toIso8601String(),
    'mockId': mockId,
    'pausedAt': pausedAt?.toIso8601String(),
  };

  factory ActiveSession.fromJson(Map<dynamic, dynamic> json) {
    return ActiveSession(
      kind: SessionKind.values.byName(json['kind'] as String),
      questionIds: (json['questionIds'] as List).cast<String>(),
      currentIndex: json['currentIndex'] as int,
      answers: Map<String, String>.from(json['answers'] as Map),
      topicId: json['topicId'] as String?,
      title: json['title'] as String?,
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : null,
      examEndsAt: json['examEndsAt'] != null
          ? DateTime.parse(json['examEndsAt'] as String)
          : null,
      mockId: json['mockId'] as String?,
      pausedAt: json['pausedAt'] != null
          ? DateTime.parse(json['pausedAt'] as String)
          : null,
    );
  }

  ActiveSession copyWith({
    int? currentIndex,
    Map<String, String>? answers,
    DateTime? examEndsAt,
    DateTime? pausedAt,
    bool clearPausedAt = false,
  }) {
    return ActiveSession(
      kind: kind,
      questionIds: questionIds,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      topicId: topicId,
      title: title,
      startedAt: startedAt,
      examEndsAt: examEndsAt ?? this.examEndsAt,
      mockId: mockId,
      pausedAt: clearPausedAt ? null : (pausedAt ?? this.pausedAt),
    );
  }
}

/// Completed session stored for history and stats.
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.title,
    required this.correct,
    required this.total,
    required this.completedAt,
    this.kind = SessionKind.topic,
    this.durationSeconds = 0,
    this.unanswered = 0,
    this.mockId,
    this.topicId,
  });

  final String id;
  final String title;
  final int correct;
  final int total;
  final DateTime completedAt;
  final SessionKind kind;

  /// Wall-clock time spent in the session, from start to submit/finish.
  /// Zero for records created before this field existed.
  final int durationSeconds;

  /// Exam mode only — questions the user did not answer at all.
  final int unanswered;

  /// The mock id, when [kind] is [SessionKind.mock].
  final String? mockId;

  /// The topic id, when [kind] is [SessionKind.topic].
  final String? topicId;

  int get percent => total == 0 ? 0 : ((correct / total) * 100).round();

  int get incorrect => total - correct - unanswered;

  Duration get duration => Duration(seconds: durationSeconds);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'correct': correct,
    'total': total,
    'completedAt': completedAt.toIso8601String(),
    'kind': kind.name,
    'durationSeconds': durationSeconds,
    'unanswered': unanswered,
    'mockId': mockId,
    'topicId': topicId,
  };

  factory SessionRecord.fromJson(Map<dynamic, dynamic> json) {
    return SessionRecord(
      id: json['id'] as String,
      title: json['title'] as String,
      correct: json['correct'] as int,
      total: json['total'] as int,
      completedAt: DateTime.parse(json['completedAt'] as String),
      kind: SessionKind.values.byName(json['kind'] as String? ?? 'topic'),
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      unanswered: json['unanswered'] as int? ?? 0,
      mockId: json['mockId'] as String?,
      topicId: json['topicId'] as String?,
    );
  }
}
