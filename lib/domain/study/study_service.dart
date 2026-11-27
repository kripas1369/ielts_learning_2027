import '../../data/repositories/progress_repository.dart';
import '../settings/app_settings.dart';

/// Local calendar-day helpers for streaks and daily goals.
abstract final class StudyCalendar {
  static String dayKey([DateTime? date]) {
    final d = date ?? DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}

class StudyService {
  StudyService(this._progress);

  final ProgressRepository _progress;

  Future<({StudyMeta meta, bool streakIncremented})> recordStudyActivity({
    int questionsAnswered = 1,
  }) async {
    final today = StudyCalendar.dayKey();
    var meta = _progress.loadMeta();
    final bool streakIncremented;

    if (meta.lastStudyDayKey == today) {
      streakIncremented = false;
      meta = meta.copyWith(
        questionsAnsweredToday: meta.questionsAnsweredToday + questionsAnswered,
      );
    } else {
      final yesterday = StudyCalendar.dayKey(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      final nextStreak = meta.lastStudyDayKey == yesterday
          ? meta.currentStreak + 1
          : 1;
      streakIncremented = true;
      meta = meta.copyWith(
        currentStreak: nextStreak,
        longestStreak: nextStreak > meta.longestStreak
            ? nextStreak
            : meta.longestStreak,
        lastStudyDayKey: today,
        lastStudyDateKey: today,
        questionsAnsweredToday: questionsAnswered,
      );
    }

    await _progress.saveMeta(meta);
    return (meta: meta, streakIncremented: streakIncremented);
  }

  Future<void> markDailyChallengeComplete() async {
    final today = StudyCalendar.dayKey();
    final meta = _progress.loadMeta().copyWith(
      dailyChallengeCompletedDayKey: today,
    );
    await _progress.saveMeta(meta);
  }

  bool isDailyChallengeCompleteToday() {
    return _progress.loadMeta().dailyChallengeCompletedDayKey ==
        StudyCalendar.dayKey();
  }

  int questionsAnsweredToday() => _progress.loadMeta().questionsAnsweredToday;

  /// Skills vocab/phrase items practiced today (resets each calendar day).
  int skillsPracticedToday() {
    final meta = _progress.loadMeta();
    if (meta.skillsPracticeDayKey != StudyCalendar.dayKey()) return 0;
    return meta.skillsPracticedToday;
  }

  Future<void> recordSkillsActivity({int items = 1}) async {
    final today = StudyCalendar.dayKey();
    final meta = _progress.loadMeta();
    final next = meta.skillsPracticeDayKey == today
        ? meta.skillsPracticedToday + items
        : items;
    await _progress.saveMeta(
      meta.copyWith(skillsPracticedToday: next, skillsPracticeDayKey: today),
    );
  }

  StudyMeta loadMeta() => _progress.loadMeta();
}
