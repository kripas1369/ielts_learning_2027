import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/storage/storage_service.dart';
import '../../domain/settings/app_settings.dart';
import '../../domain/session/session_models.dart';
import '../../domain/vocab/vocab_progress.dart';
import '../../features/session/presentation/screens/report_sheet.dart';

class ProgressRepository {
  static const _metaKey = 'study_meta';
  static const _activeSessionKey = 'active_session';
  static const _historyKey = 'session_history';

  Box? _open(String name) => Hive.isBoxOpen(name) ? Hive.box(name) : null;

  StudyMeta loadMeta() {
    try {
      final box = _open(HiveBoxes.meta);
      if (box == null) return const StudyMeta();
      final raw = box.get(_metaKey);
      if (raw is Map) {
        return StudyMeta.fromJson(Map<String, dynamic>.from(raw));
      }
    } catch (error, stack) {
      debugPrint('ProgressRepository.loadMeta failed: $error\n$stack');
    }
    return const StudyMeta();
  }

  static const _courseScoresKey = 'course_scores';

  /// Best lesson percent per course unit id. Missing units have not been tried.
  Map<String, int> loadCourseScores() {
    try {
      final box = _open(HiveBoxes.meta);
      if (box == null) return {};
      final raw = box.get(_courseScoresKey);
      if (raw is Map) {
        return {
          for (final entry in raw.entries)
            if (entry.key is String && entry.value is int)
              entry.key as String: entry.value as int,
        };
      }
    } catch (error, stack) {
      debugPrint('ProgressRepository.loadCourseScores failed: $error\n$stack');
    }
    return {};
  }

  /// Keeps the best percent seen for [unitId]. A worse retry never lowers it.
  Future<void> saveCourseScore(String unitId, int percent) async {
    final box = _open(HiveBoxes.meta);
    if (box == null) return;
    final scores = loadCourseScores();
    if ((scores[unitId] ?? -1) >= percent) return;
    scores[unitId] = percent;
    await box.put(_courseScoresKey, scores);
  }

  Future<void> saveMeta(StudyMeta meta) async {
    final box = _open(HiveBoxes.meta);
    if (box == null) return;
    await box.put(_metaKey, meta.toJson());
  }

  QuestionProgress getQuestionProgress(String questionId) {
    try {
      final box = _open(HiveBoxes.progress);
      if (box == null) return const QuestionProgress();
      final raw = box.get(questionId);
      if (raw is Map) {
        return QuestionProgress.fromJson(Map<String, dynamic>.from(raw));
      }
    } catch (error, stack) {
      debugPrint(
        'ProgressRepository.getQuestionProgress failed: $error\n$stack',
      );
    }
    return const QuestionProgress();
  }

  Future<void> saveQuestionProgress(
    String questionId,
    QuestionProgress progress,
  ) async {
    final box = _open(HiveBoxes.progress);
    if (box == null) return;
    await box.put(questionId, progress.toJson());
  }

  bool isBookmarked(String questionId) {
    try {
      final box = _open(HiveBoxes.bookmarks);
      if (box == null) return false;
      return box.get(questionId, defaultValue: false) as bool;
    } catch (_) {
      return false;
    }
  }

  Future<void> setBookmark(String questionId, bool value) async {
    final box = _open(HiveBoxes.bookmarks);
    if (box == null) return;
    await box.put(questionId, value);
  }

  String? getNote(String questionId) {
    try {
      final box = _open(HiveBoxes.notes);
      if (box == null) return null;
      return box.get(questionId) as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> setNote(String questionId, String? note) async {
    final box = _open(HiveBoxes.notes);
    if (box == null) return;
    if (note == null || note.trim().isEmpty) {
      await box.delete(questionId);
    } else {
      await box.put(questionId, note.trim());
    }
  }

  ActiveSession? loadActiveSession() {
    try {
      final box = _open(HiveBoxes.sessions);
      if (box == null) return null;
      final raw = box.get(_activeSessionKey);
      if (raw is Map) {
        return ActiveSession.fromJson(Map<String, dynamic>.from(raw));
      }
    } catch (error, stack) {
      debugPrint('ProgressRepository.loadActiveSession failed: $error\n$stack');
    }
    return null;
  }

  Future<void> saveActiveSession(ActiveSession? session) async {
    final box = _open(HiveBoxes.sessions);
    if (box == null) return;
    if (session == null || session.isEmpty) {
      await box.delete(_activeSessionKey);
    } else {
      await box.put(_activeSessionKey, session.toJson());
    }
  }

  List<SessionRecord> loadHistory() {
    try {
      final box = _open(HiveBoxes.sessions);
      if (box == null) return [];
      final raw = box.get(_historyKey);
      if (raw is! List) return [];
      return raw
          .whereType<Map>()
          .map((e) => SessionRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    } catch (error, stack) {
      debugPrint('ProgressRepository.loadHistory failed: $error\n$stack');
      return [];
    }
  }

  Future<void> addHistory(SessionRecord record) async {
    final box = _open(HiveBoxes.sessions);
    if (box == null) return;
    final history = loadHistory()..insert(0, record);
    final trimmed = history.take(100).map((e) => e.toJson()).toList();
    await box.put(_historyKey, trimmed);
  }

  int countMistakes() {
    final box = _open(HiveBoxes.progress);
    if (box == null) return 0;
    var count = 0;
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is Map) {
        final progress = QuestionProgress.fromJson(
          Map<String, dynamic>.from(raw),
        );
        if (progress.wrong > 0) count++;
      }
    }
    return count;
  }

  int countSaved() {
    final box = _open(HiveBoxes.bookmarks);
    return box?.length ?? 0;
  }

  List<String> mistakeQuestionIds() {
    final box = _open(HiveBoxes.progress);
    if (box == null) return [];
    final ids = <String>[];
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is Map) {
        final progress = QuestionProgress.fromJson(
          Map<String, dynamic>.from(raw),
        );
        if (progress.wrong > 0) ids.add(key as String);
      }
    }
    return ids;
  }

  List<String> savedQuestionIds() {
    final box = _open(HiveBoxes.bookmarks);
    if (box == null) return [];
    return box.keys
        .where((key) => box.get(key) == true)
        .cast<String>()
        .toList();
  }

  Map<String, QuestionProgress> allProgress() {
    final box = _open(HiveBoxes.progress);
    if (box == null) return {};
    final map = <String, QuestionProgress>{};
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is Map) {
        map[key as String] = QuestionProgress.fromJson(
          Map<String, dynamic>.from(raw),
        );
      }
    }
    return map;
  }

  VocabWordProgress getVocabProgress(String wordId) {
    try {
      final box = _open(HiveBoxes.vocab);
      if (box == null) return const VocabWordProgress();
      final raw = box.get(wordId);
      if (raw is Map) {
        return VocabWordProgress.fromJson(Map<String, dynamic>.from(raw));
      }
    } catch (_) {}
    return const VocabWordProgress();
  }

  Future<void> saveVocabProgress(
    String wordId,
    VocabWordProgress progress,
  ) async {
    final box = _open(HiveBoxes.vocab);
    if (box == null) return;
    await box.put(wordId, progress.toJson());
  }

  List<String> savedVocabIds() {
    final box = _open(HiveBoxes.vocab);
    if (box == null) return [];
    return box.keys
        .where((key) {
          final raw = box.get(key);
          if (raw is Map) {
            return VocabWordProgress.fromJson(
              Map<String, dynamic>.from(raw),
            ).saved;
          }
          return false;
        })
        .cast<String>()
        .toList();
  }

  List<String> difficultVocabIds() {
    final box = _open(HiveBoxes.vocab);
    if (box == null) return [];
    return box.keys
        .where((key) {
          final raw = box.get(key);
          if (raw is Map) {
            return VocabWordProgress.fromJson(
              Map<String, dynamic>.from(raw),
            ).difficult;
          }
          return false;
        })
        .cast<String>()
        .toList();
  }

  /// Words whose SM-2 review time has passed (spaced-repetition queue).
  List<String> dueVocabIds({int? nowMillis}) {
    final box = _open(HiveBoxes.vocab);
    if (box == null) return [];
    final now = nowMillis ?? DateTime.now().millisecondsSinceEpoch;
    final ids = <String>[];
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is Map &&
          VocabWordProgress.fromJson(
            Map<String, dynamic>.from(raw),
          ).isDue(now)) {
        ids.add(key as String);
      }
    }
    return ids;
  }

  int countLearnedVocab() {
    final box = _open(HiveBoxes.vocab);
    if (box == null) return 0;
    var count = 0;
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is Map &&
          VocabWordProgress.fromJson(Map<String, dynamic>.from(raw)).correct >
              0) {
        count++;
      }
    }
    return count;
  }

  int countMasteredVocab() {
    final box = _open(HiveBoxes.vocab);
    if (box == null) return 0;
    var count = 0;
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw is Map) {
        final progress = VocabWordProgress.fromJson(
          Map<String, dynamic>.from(raw),
        );
        if (progress.correct >= 5 && progress.wrong <= 1) count++;
      }
    }
    return count;
  }

  Future<void> saveQuestionReport({
    required String questionId,
    required QuestionReport report,
  }) async {
    final box = _open(HiveBoxes.reports);
    if (box == null) return;
    final key = '${questionId}_${DateTime.now().millisecondsSinceEpoch}';
    await box.put(key, {
      'questionId': questionId,
      'reason': report.reason.name,
      'comment': report.comment,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> resetAll() async {
    for (final name in [
      HiveBoxes.progress,
      HiveBoxes.sessions,
      HiveBoxes.bookmarks,
      HiveBoxes.notes,
      HiveBoxes.vocab,
      HiveBoxes.reports,
      HiveBoxes.meta,
    ]) {
      final box = _open(name);
      if (box != null) await box.clear();
    }
  }
}
