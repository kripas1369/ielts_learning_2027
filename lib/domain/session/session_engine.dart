import 'dart:math';

import '../../domain/content/content_models.dart';
import '../../domain/session/session_models.dart';
import '../../data/repositories/content_repository.dart';
import '../../data/repositories/progress_repository.dart';

/// Selects questions and scores answers. Pure domain logic, no Flutter imports.
class SessionEngine {
  SessionEngine({
    required ContentRepository content,
    required ProgressRepository progress,
  }) : _content = content,
       _progress = progress;

  final ContentRepository _content;
  final ProgressRepository _progress;
  final _random = Random();

  List<String> buildMockDeck(String mockId) {
    final mock = _content.getMock(mockId);
    if (mock == null || mock.questionIds.isEmpty) return [];
    return mock.questionIds
        .where((id) => _content.getQuestion(id) != null)
        .toList(growable: false);
  }

  List<String> buildDeck({
    required SessionKind kind,
    String? topicId,
    int count = 10,
  }) {
    List<Question> pool;
    switch (kind) {
      case SessionKind.topic:
        pool = topicId == null
            ? _content.getAllQuestions()
            : _content.getQuestionsByTopic(topicId);
      case SessionKind.mistakes:
        pool = _progress
            .mistakeQuestionIds()
            .map(_content.getQuestion)
            .whereType<Question>()
            .toList();
      case SessionKind.saved:
        pool = _progress
            .savedQuestionIds()
            .map(_content.getQuestion)
            .whereType<Question>()
            .toList();
      case SessionKind.daily:
      case SessionKind.quick:
      case SessionKind.smart:
      case SessionKind.random:
      case SessionKind.difficult:
      case SessionKind.continueSession:
      case SessionKind.mock:
        pool = _content.getAllQuestions();
    }

    if (pool.isEmpty) return [];

    // Content lists may be unmodifiable — copy before sort/shuffle.
    pool = List<Question>.of(pool);

    if (kind == SessionKind.smart || kind == SessionKind.difficult) {
      pool.sort((a, b) {
        final pa = _progress.getQuestionProgress(a.id);
        final pb = _progress.getQuestionProgress(b.id);
        final aa = pa.accuracyPercent ?? 100;
        final ab = pb.accuracyPercent ?? 100;
        return aa.compareTo(ab);
      });
      if (kind == SessionKind.difficult) {
        pool = pool.reversed.toList();
      }
    } else if (kind == SessionKind.random ||
        kind == SessionKind.daily ||
        kind == SessionKind.quick) {
      pool.shuffle(_random);
    }

    final take = min(count, pool.length);
    return pool.take(take).map((q) => q.id).toList();
  }

  bool isAnswerCorrect(Question question, String optionId) {
    for (final option in question.options) {
      if (option.id == optionId) return option.correct;
    }
    return false;
  }

  Future<void> recordAnswer({
    required String questionId,
    required bool isCorrect,
  }) async {
    final current = _progress.getQuestionProgress(questionId);
    await _progress.saveQuestionProgress(
      questionId,
      current.recordAnswer(isCorrect: isCorrect),
    );
  }

  Topic? topicFor(String? topicId) =>
      topicId == null ? null : _content.getTopic(topicId);

  String titleFor(SessionKind kind, {String? topicId, String? customTitle}) {
    if (customTitle != null) return customTitle;
    return switch (kind) {
      SessionKind.daily => 'Daily challenge',
      SessionKind.quick => 'Quick session',
      SessionKind.mistakes => 'Mistake bank',
      SessionKind.saved => 'Saved questions',
      SessionKind.smart => 'Smart practice',
      SessionKind.random => 'Random practice',
      SessionKind.difficult => 'Difficult questions',
      SessionKind.continueSession => 'Continue practice',
      SessionKind.mock => 'Mock exam',
      SessionKind.topic => topicFor(topicId)?.title ?? 'Practice',
    };
  }

  /// Scores every answer in an exam-style session (no per-question reveal).
  ExamScore scoreExam({
    required List<String> questionIds,
    required Map<String, String> answers,
  }) {
    var correct = 0;
    var unanswered = 0;
    final topicStats = <String, ({int correct, int total})>{};

    for (final questionId in questionIds) {
      final question = _content.getQuestion(questionId);
      if (question == null) continue;

      final topicTitle =
          _content.getTopic(question.topicId)?.title ?? 'Practice';
      final entry = topicStats[topicTitle] ?? (correct: 0, total: 0);
      topicStats[topicTitle] = (correct: entry.correct, total: entry.total + 1);

      final selected = answers[questionId];
      if (selected == null) {
        unanswered++;
        continue;
      }

      final isCorrect = isAnswerCorrect(question, selected);
      if (isCorrect) {
        correct++;
        final updated = topicStats[topicTitle]!;
        topicStats[topicTitle] = (
          correct: updated.correct + 1,
          total: updated.total,
        );
      }
    }

    return ExamScore(
      correct: correct,
      unanswered: unanswered,
      total: questionIds.length,
      topicStats: topicStats,
    );
  }
}

/// Result of scoring a mock / exam session.
class ExamScore {
  const ExamScore({
    required this.correct,
    required this.unanswered,
    required this.total,
    required this.topicStats,
  });

  final int correct;
  final int unanswered;
  final int total;
  final Map<String, ({int correct, int total})> topicStats;

  int get incorrect => total - correct - unanswered;

  String? get weakestTopic {
    String? weakest;
    var lowest = 101;
    for (final entry in topicStats.entries) {
      if (entry.value.total == 0) continue;
      final percent = ((entry.value.correct / entry.value.total) * 100).round();
      if (percent < lowest) {
        lowest = percent;
        weakest = entry.key;
      }
    }
    return weakest;
  }
}
