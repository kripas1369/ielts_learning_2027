import '../../features/settings/presentation/state/settings_view_state.dart'
    show ReminderFrequency;

/// All user preferences persisted locally.
class AppSettings {
  const AppSettings({
    this.uiLanguageCode = 'en',
    this.questionLanguageCode = 'en',
    this.themeModeIndex = 0,
    this.dailyGoal = 10,
    this.bilingualQuestions = true,
    this.fastMode = false,
    this.soundsOn = true,
    this.hapticsOn = true,
    this.autoplayAudio = false,
    this.onboardingComplete = false,
    this.targetDateMillis,
    this.remindersEnabled = false,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    this.reminderFrequency = ReminderFrequency.daily,
    this.customWeekdays = const {1, 2, 3, 4, 5},
    this.notificationPermissionGranted = false,
    this.isPremium = false,
    this.disclaimerAccepted = false,
  });

  final String uiLanguageCode;
  final String questionLanguageCode;

  /// 0 system, 1 light, 2 dark
  final int themeModeIndex;
  final int dailyGoal;
  final bool bilingualQuestions;
  final bool fastMode;
  final bool soundsOn;
  final bool hapticsOn;
  final bool autoplayAudio;
  final bool onboardingComplete;
  final int? targetDateMillis;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final ReminderFrequency reminderFrequency;
  final Set<int> customWeekdays;
  final bool notificationPermissionGranted;
  final bool isPremium;
  final bool disclaimerAccepted;

  String get reminderTimeLabel =>
      '${reminderHour.toString().padLeft(2, '0')}:'
      '${reminderMinute.toString().padLeft(2, '0')}';

  DateTime? get targetDate => targetDateMillis == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(targetDateMillis!);

  AppSettings copyWith({
    String? uiLanguageCode,
    String? questionLanguageCode,
    int? themeModeIndex,
    int? dailyGoal,
    bool? bilingualQuestions,
    bool? fastMode,
    bool? soundsOn,
    bool? hapticsOn,
    bool? autoplayAudio,
    bool? onboardingComplete,
    int? Function()? targetDateMillis,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    ReminderFrequency? reminderFrequency,
    Set<int>? customWeekdays,
    bool? notificationPermissionGranted,
    bool? isPremium,
    bool? disclaimerAccepted,
  }) {
    return AppSettings(
      uiLanguageCode: uiLanguageCode ?? this.uiLanguageCode,
      questionLanguageCode:
          questionLanguageCode ?? this.questionLanguageCode,
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      bilingualQuestions: bilingualQuestions ?? this.bilingualQuestions,
      fastMode: fastMode ?? this.fastMode,
      soundsOn: soundsOn ?? this.soundsOn,
      hapticsOn: hapticsOn ?? this.hapticsOn,
      autoplayAudio: autoplayAudio ?? this.autoplayAudio,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      targetDateMillis: targetDateMillis != null
          ? targetDateMillis()
          : this.targetDateMillis,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderFrequency: reminderFrequency ?? this.reminderFrequency,
      customWeekdays: customWeekdays ?? this.customWeekdays,
      notificationPermissionGranted:
          notificationPermissionGranted ??
          this.notificationPermissionGranted,
      isPremium: isPremium ?? this.isPremium,
      disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
    );
  }

  Map<String, dynamic> toJson() => {
    'uiLanguageCode': uiLanguageCode,
    'questionLanguageCode': questionLanguageCode,
    'themeModeIndex': themeModeIndex,
    'dailyGoal': dailyGoal,
    'bilingualQuestions': bilingualQuestions,
    'fastMode': fastMode,
    'soundsOn': soundsOn,
    'hapticsOn': hapticsOn,
    'autoplayAudio': autoplayAudio,
    'onboardingComplete': onboardingComplete,
    'targetDateMillis': targetDateMillis,
    'remindersEnabled': remindersEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'reminderFrequency': reminderFrequency.index,
    'customWeekdays': customWeekdays.toList(),
    'notificationPermissionGranted': notificationPermissionGranted,
    'isPremium': isPremium,
    'disclaimerAccepted': disclaimerAccepted,
  };

  factory AppSettings.fromJson(Map<dynamic, dynamic> json) {
    return AppSettings(
      uiLanguageCode: json['uiLanguageCode'] as String? ?? 'en',
      questionLanguageCode:
          json['questionLanguageCode'] as String? ?? 'en',
      themeModeIndex: json['themeModeIndex'] as int? ?? 0,
      dailyGoal: json['dailyGoal'] as int? ?? 10,
      bilingualQuestions: json['bilingualQuestions'] as bool? ?? true,
      fastMode: json['fastMode'] as bool? ?? false,
      soundsOn: json['soundsOn'] as bool? ?? true,
      hapticsOn: json['hapticsOn'] as bool? ?? true,
      autoplayAudio: json['autoplayAudio'] as bool? ?? false,
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      targetDateMillis: json['targetDateMillis'] as int?,
      remindersEnabled: json['remindersEnabled'] as bool? ?? false,
      reminderHour: json['reminderHour'] as int? ?? 19,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
      reminderFrequency: ReminderFrequency
          .values[json['reminderFrequency'] as int? ?? 0],
      customWeekdays: (json['customWeekdays'] as List?)
              ?.cast<int>()
              .toSet() ??
          {1, 2, 3, 4, 5},
      notificationPermissionGranted:
          json['notificationPermissionGranted'] as bool? ?? false,
      isPremium: json['isPremium'] as bool? ?? false,
      disclaimerAccepted: json['disclaimerAccepted'] as bool? ?? false,
    );
  }
}

class StudyMeta {
  const StudyMeta({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastStudyDateKey,
    this.questionsAnsweredToday = 0,
    this.lastStudyDayKey,
    this.dailyChallengeCompletedDayKey,
    this.skillsPracticedToday = 0,
    this.skillsPracticeDayKey,
  });

  final int currentStreak;
  final int longestStreak;
  final String? lastStudyDateKey;
  final int questionsAnsweredToday;
  final String? lastStudyDayKey;
  final String? dailyChallengeCompletedDayKey;
  final int skillsPracticedToday;
  final String? skillsPracticeDayKey;

  Map<String, dynamic> toJson() => {
    'currentStreak': currentStreak,
    'longestStreak': longestStreak,
    'lastStudyDateKey': lastStudyDateKey,
    'questionsAnsweredToday': questionsAnsweredToday,
    'lastStudyDayKey': lastStudyDayKey,
    'dailyChallengeCompletedDayKey': dailyChallengeCompletedDayKey,
    'skillsPracticedToday': skillsPracticedToday,
    'skillsPracticeDayKey': skillsPracticeDayKey,
  };

  factory StudyMeta.fromJson(Map<dynamic, dynamic> json) {
    return StudyMeta(
      currentStreak: json['currentStreak'] as int? ?? 0,
      longestStreak: json['longestStreak'] as int? ?? 0,
      lastStudyDateKey: json['lastStudyDateKey'] as String?,
      questionsAnsweredToday: json['questionsAnsweredToday'] as int? ?? 0,
      lastStudyDayKey: json['lastStudyDayKey'] as String?,
      dailyChallengeCompletedDayKey:
          json['dailyChallengeCompletedDayKey'] as String?,
      skillsPracticedToday: json['skillsPracticedToday'] as int? ?? 0,
      skillsPracticeDayKey: json['skillsPracticeDayKey'] as String?,
    );
  }

  StudyMeta copyWith({
    int? currentStreak,
    int? longestStreak,
    String? lastStudyDateKey,
    int? questionsAnsweredToday,
    String? lastStudyDayKey,
    String? dailyChallengeCompletedDayKey,
    int? skillsPracticedToday,
    String? skillsPracticeDayKey,
  }) {
    return StudyMeta(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastStudyDateKey: lastStudyDateKey ?? this.lastStudyDateKey,
      questionsAnsweredToday:
          questionsAnsweredToday ?? this.questionsAnsweredToday,
      lastStudyDayKey: lastStudyDayKey ?? this.lastStudyDayKey,
      dailyChallengeCompletedDayKey:
          dailyChallengeCompletedDayKey ??
          this.dailyChallengeCompletedDayKey,
      skillsPracticedToday:
          skillsPracticedToday ?? this.skillsPracticedToday,
      skillsPracticeDayKey:
          skillsPracticeDayKey ?? this.skillsPracticeDayKey,
    );
  }
}

class QuestionProgress {
  const QuestionProgress({
    this.answered = 0,
    this.correct = 0,
    this.wrong = 0,
    this.lastAnsweredAt,
  });

  final int answered;
  final int correct;
  final int wrong;
  final DateTime? lastAnsweredAt;

  int? get accuracyPercent =>
      answered == 0 ? null : ((correct / answered) * 100).round();

  Map<String, dynamic> toJson() => {
    'answered': answered,
    'correct': correct,
    'wrong': wrong,
    'lastAnsweredAt': lastAnsweredAt?.toIso8601String(),
  };

  factory QuestionProgress.fromJson(Map<dynamic, dynamic> json) {
    return QuestionProgress(
      answered: json['answered'] as int? ?? 0,
      correct: json['correct'] as int? ?? 0,
      wrong: json['wrong'] as int? ?? 0,
      lastAnsweredAt: json['lastAnsweredAt'] != null
          ? DateTime.parse(json['lastAnsweredAt'] as String)
          : null,
    );
  }

  QuestionProgress recordAnswer({required bool isCorrect}) {
    return QuestionProgress(
      answered: answered + 1,
      correct: correct + (isCorrect ? 1 : 0),
      wrong: wrong + (isCorrect ? 0 : 1),
      lastAnsweredAt: DateTime.now(),
    );
  }
}
