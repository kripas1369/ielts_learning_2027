// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'IELTS Learning 2027';

  @override
  String get examName => 'IELTS Learning 2027';

  @override
  String get examYear => 'Band 5–9 · 2027';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPractice => 'Practice';

  @override
  String get tabMock => 'Mock test';

  @override
  String get tabSkills => 'Skills';

  @override
  String get tabStats => 'Statistics';

  @override
  String get tabSettings => 'Settings';

  @override
  String get actionNext => 'Next';

  @override
  String get actionBack => 'Back';

  @override
  String get actionDone => 'Done';

  @override
  String get actionStart => 'Start';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionClose => 'Close';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get mockPausedTitle => 'Mock exam paused';

  @override
  String get mockPausedBody => 'Timer paused. Tap resume when ready.';

  @override
  String get mockCompletedBanner => 'COMPLETED';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSubmit => 'Submit';

  @override
  String get actionReview => 'Review answers';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionSeeAll => 'See all';

  @override
  String get actionFinish => 'Finish';

  @override
  String get onboardTitle1 => 'Prepare for IELTS 2027';

  @override
  String get onboardBody1 =>
      'Academic & General Training practice with clear English and Nepali explanations.';

  @override
  String get onboardTitle2 => 'Practice';

  @override
  String get onboardBody2 => 'Learn by topic and improve your weak areas.';

  @override
  String get onboardTitle3 => 'Build Band 7+ vocabulary';

  @override
  String get onboardBody3 =>
      'Academic words, collocations, and speaking phrases with Nepali meanings.';

  @override
  String get onboardTitle4 => 'Track your progress';

  @override
  String get onboardBody4 => 'See where you stand and what to study next.';

  @override
  String get onboardTargetDateTitle => 'When is your IELTS exam?';

  @override
  String get onboardTargetDateBody =>
      'We turn this into a simple daily plan. You can change it later.';

  @override
  String get onboardTargetDateLater => 'I\'ll decide later';

  @override
  String get onboardStart => 'Start learning';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get homeStartFirst => 'Start your preparation';

  @override
  String get homeStartFirstBody => '5 quick questions · 2 min';

  @override
  String get homeWelcomeBack => 'Welcome back';

  @override
  String get homeHeadlineFirst => 'Ready when you are';

  @override
  String get homePathTitle => 'How to learn';

  @override
  String get homePathPractice => 'Practice by topic';

  @override
  String homePathPracticeSub(int questions, int topics) {
    return '$questions questions · $topics topics';
  }

  @override
  String get homePathMock => 'Take a practice mock';

  @override
  String homePathMockSub(int count) {
    return '$count timed practice tests';
  }

  @override
  String get homePathSkills => 'IELTS Skills & Vocab';

  @override
  String homePathSkillsSub(int words) {
    return '$words words · phrases included';
  }

  @override
  String get homeBrowseTopics => 'Browse topics';

  @override
  String homeHeadlineWeakTopic(String topic) {
    return 'Your weakest topic is $topic';
  }

  @override
  String homeHeadlineStrong(int percent) {
    return '$percent% exam readiness';
  }

  @override
  String get homeHeadlineTodayReady => 'Today\'s challenge is ready';

  @override
  String get homeHeadlineTodayDone => 'Today\'s goal is complete';

  @override
  String get homeTodayTitle => 'Today';

  @override
  String get homeTodayCitizenship => 'IELTS practice';

  @override
  String get homeTodaySkills => 'Skills';

  @override
  String get homeTodaysChallenge => 'Today\'s challenge';

  @override
  String homeTodaysChallengeSub(int count, int minutes) {
    return '$count questions · $minutes min';
  }

  @override
  String get homeContinuePractice => 'Continue practice';

  @override
  String get homeQuickPractice => '5 minutes today';

  @override
  String get homeMockExam => 'Mock test';

  @override
  String get homeSkillsBasics => 'IELTS Skills';

  @override
  String homeRecommendation(String topic) {
    return 'Practice $topic today';
  }

  @override
  String homeRecommendationReason(int percent) {
    return '$percent% accuracy';
  }

  @override
  String get homeYourPreparation => 'Your preparation';

  @override
  String get homeStudyGuide => 'Study guide';

  @override
  String get homeWeeklySummary => 'This week';

  @override
  String streakDays(int count) {
    return '$count day streak';
  }

  @override
  String get streakStart => 'Start a streak';

  @override
  String questionProgress(int index, int total) {
    return 'Question $index of $total';
  }

  @override
  String get questionVerdictCorrect => 'Correct';

  @override
  String get questionVerdictIncorrect => 'Not quite';

  @override
  String questionCorrectAnswerIs(String option) {
    return 'Correct answer: $option';
  }

  @override
  String get questionExplanation => 'Explanation';

  @override
  String get questionSource => 'Source';

  @override
  String get questionListen => 'Listen to the question';

  @override
  String get questionBookmarkAdd => 'Save question';

  @override
  String get questionBookmarkRemove => 'Remove from saved';

  @override
  String get questionAddNote => 'Add a note';

  @override
  String get questionNoteTitle => 'Your note';

  @override
  String get questionReport => 'Report an issue';

  @override
  String get questionPracticeSimilar => 'Practice similar questions';

  @override
  String get questionExitTitle => 'Leave this session?';

  @override
  String get questionExitBody => 'Your answers so far are saved.';

  @override
  String get questionExitConfirm => 'Leave';

  @override
  String get questionYourAnswer => 'Your answer';

  @override
  String get practiceContentNotice => 'Practice question';

  @override
  String get reportTitle => 'Report an issue';

  @override
  String get reportReasonWrongAnswer => 'The answer looks incorrect';

  @override
  String get reportReasonTranslation => 'Translation problem';

  @override
  String get reportReasonTypo => 'Typo';

  @override
  String get reportReasonOutdated => 'Outdated information';

  @override
  String get reportReasonAmbiguous => 'The question is ambiguous';

  @override
  String get reportComment => 'Anything else we should know?';

  @override
  String get reportSubmitted => 'Thank you. Saved on this device.';

  @override
  String get practiceHubTitle => 'Practice';

  @override
  String get practiceSmart => 'Smart practice';

  @override
  String get practiceSmartSub => 'Targets weak areas';

  @override
  String get practiceByTopic => 'Practice by topic';

  @override
  String get practiceByTopicSub => 'Pick a topic';

  @override
  String get practiceContinueSub => 'Resume last session';

  @override
  String get practiceQuick => '5 minutes today';

  @override
  String practiceQuickSub(int count) {
    return '$count quick questions';
  }

  @override
  String get practiceSaved => 'Saved questions';

  @override
  String practiceSavedSub(int count) {
    return '$count saved';
  }

  @override
  String get practiceMistakes => 'Mistake bank';

  @override
  String practiceMistakesSub(int count) {
    return '$count to review';
  }

  @override
  String get practiceRandom => 'Random practice';

  @override
  String get practiceRandomSub => 'Mixed topics';

  @override
  String get practiceDifficult => 'Difficult questions';

  @override
  String get practiceDifficultSub => 'Most missed questions';

  @override
  String get practiceAllTopics => 'All topics';

  @override
  String topicQuestionCount(int count) {
    return '$count questions';
  }

  @override
  String topicAccuracy(int percent) {
    return '$percent% correct';
  }

  @override
  String get lockedPremium => 'Premium';

  @override
  String get lockedWatchAd => 'Watch ad';

  @override
  String get adUnlockTitle => 'Unlock for 1 hour';

  @override
  String adUnlockBody(String title) {
    return 'Watch a short video to unlock $title for 1 hour.';
  }

  @override
  String get adUnlockWatch => 'Watch video';

  @override
  String get adUnlockBusy => 'Loading ad…';

  @override
  String get adUnlockFailed => 'Ad unavailable. Try again in a moment.';

  @override
  String get adUnlockHint => 'Watch a short video to unlock.';

  @override
  String adUnlockDuration(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Unlocks for $hours hours',
      one: 'Unlocks for 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get settingsAdChoices => 'Ad choices';

  @override
  String get settingsAdChoicesSub => 'Manage how ads use your data';

  @override
  String get emptyTopicsTitle => 'No topics yet';

  @override
  String get emptyTopicsBody =>
      'Study content will appear here once it is loaded.';

  @override
  String get emptyMistakesTitle => 'No mistakes yet';

  @override
  String get emptyMistakesBody =>
      'You haven\'t answered anything incorrectly. Keep going.';

  @override
  String get emptySavedTitle => 'Nothing saved yet';

  @override
  String get emptySavedBody =>
      'Tap the bookmark icon on a question to keep it here.';

  @override
  String get emptySearchTitle => 'No results';

  @override
  String get emptySearchBody => 'Try a different word or clear your filters.';

  @override
  String get emptyStatsTitle => 'No statistics yet';

  @override
  String get emptyStatsBody =>
      'Complete your first practice session to see your progress.';

  @override
  String get emptyHistoryTitle => 'No sessions yet';

  @override
  String get emptyHistoryBody => 'Your completed sessions will be listed here.';

  @override
  String get emptyMockTitle => 'No mock exams yet';

  @override
  String get emptyMockBody => 'Take your first mock exam to see your score.';

  @override
  String get resultTitleDaily => 'Today\'s challenge complete';

  @override
  String get resultTitlePractice => 'Session complete';

  @override
  String get resultTitleVocab => 'Words practised';

  @override
  String resultAccuracy(int percent) {
    return '$percent% accuracy';
  }

  @override
  String get resultCorrect => 'Correct';

  @override
  String get resultIncorrect => 'Incorrect';

  @override
  String get resultUnanswered => 'Unanswered';

  @override
  String get resultSkipped => 'Skipped';

  @override
  String resultScoreOf(int correct, int total) {
    return '$correct of $total';
  }

  @override
  String resultWeakest(String topic) {
    return 'Focus next on $topic';
  }

  @override
  String get resultPracticeTopic => 'Practice this topic';

  @override
  String resultWordsPracticed(int count) {
    return '$count words practiced';
  }

  @override
  String get resultComeBackTomorrow =>
      'Come back tomorrow to continue your streak.';

  @override
  String get congrats1 => 'Well done';

  @override
  String get congrats2 => 'Great work';

  @override
  String get congrats3 => 'You\'re improving';

  @override
  String get congrats4 => 'Strong session';

  @override
  String get congrats5 => 'Another step closer';

  @override
  String get congrats6 => 'Keep it going';

  @override
  String get mockHubTitle => 'Mock tests';

  @override
  String get mockFreeLabel => 'Included';

  @override
  String get mockBestScore => 'Best score';

  @override
  String get mockAverageScore => 'Average';

  @override
  String get mockCompletedCount => 'Completed';

  @override
  String mockIntroQuestions(int count) {
    return '$count questions';
  }

  @override
  String mockIntroDuration(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get mockIntroRule1 => 'Continuous timer once started.';

  @override
  String get mockIntroRule2 => 'Move freely between questions.';

  @override
  String get mockIntroRule3 => 'Explanations shown after submit.';

  @override
  String get mockStart => 'Start mock exam';

  @override
  String get mockSubmitTitle => 'Submit your exam?';

  @override
  String mockSubmitBody(int answered, int unanswered) {
    return '$answered answered, $unanswered unanswered.';
  }

  @override
  String get mockTimeRemaining => 'Time remaining';

  @override
  String get mockTimeUsed => 'Time used';

  @override
  String get resultTitleMock => 'Mock test complete';

  @override
  String guideArticleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get guideReadMore => 'Read';

  @override
  String get sourcesIntro =>
      'Practice content in this app is based on publicly available material. Tap a source to open the official website.';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupExportBody =>
      'Create a file containing your study progress. Keep it somewhere safe.';

  @override
  String get backupImportBody =>
      'Restore progress from a file you exported earlier. This replaces your current progress.';

  @override
  String get wordListEmptyTitle => 'No words here yet';

  @override
  String get wordListEmptyBody => 'Words you practice will appear here.';

  @override
  String get mockQuestionGrid => 'All questions';

  @override
  String mockLastScore(int percent) {
    return 'Last score $percent%';
  }

  @override
  String get examSimulator => 'Timed practice simulator';

  @override
  String get examSimulatorSub => 'Timed conditions, no hints';

  @override
  String get examDayMode => 'Focus mode';

  @override
  String get examDayModeSub => 'Focused review and a full mock';

  @override
  String get examDayChecklist => 'Before you go';

  @override
  String get strongTopics => 'Your strongest topics';

  @override
  String get weakTopics => 'Topics to review';

  @override
  String get readinessTitle => 'Readiness';

  @override
  String get readinessStrong => 'Strong preparation';

  @override
  String get readinessKeepPracticing => 'Keep practicing';

  @override
  String get readinessMorePractice => 'More preparation recommended';

  @override
  String get readinessDisclaimer => 'Practice estimate only.';

  @override
  String get skillsModuleTitle => 'IELTS Skills';

  @override
  String get skillsTodayTitle => 'Today\'s skills';

  @override
  String skillsWordsOf(int learned, int total) {
    return '$learned of $total words';
  }

  @override
  String get skillsMastered => 'Mastered';

  @override
  String get skillsLearning => 'Learning';

  @override
  String get skillsCategories => 'Categories';

  @override
  String get modeFlashcards => 'Flashcards';

  @override
  String get modeFlashcardsSub => 'Reveal and rate yourself';

  @override
  String get modeQuiz => 'Vocabulary quiz';

  @override
  String get modeQuizSub => 'Multiple choice, both directions';

  @override
  String get modeListening => 'Listening';

  @override
  String get modeListeningSub => 'Hear it, then choose';

  @override
  String get modeSpelling => 'Spelling';

  @override
  String get modeSpellingSub => 'Type what you hear';

  @override
  String get modePhrases => 'Phrases';

  @override
  String get modePhrasesSub => 'High-scoring IELTS speaking & writing phrases';

  @override
  String get modeMyWords => 'My words';

  @override
  String get modeDifficult => 'Words to review';

  @override
  String get modeSmartReview => 'Smart review';

  @override
  String get modeSmartReviewSub => 'Due words first';

  @override
  String get wordPronunciation => 'Pronunciation';

  @override
  String get wordExample => 'Example';

  @override
  String get wordListen => 'Listen';

  @override
  String get wordSave => 'Save word';

  @override
  String get wordSaved => 'Saved';

  @override
  String get wordMastery => 'Mastery';

  @override
  String get wordPractice => 'Practice this word';

  @override
  String get masteryUnseen => 'New';

  @override
  String get masteryLearning => 'Learning';

  @override
  String get masteryFamiliar => 'Familiar';

  @override
  String get masteryStrong => 'Strong';

  @override
  String get masteryMastered => 'Mastered';

  @override
  String get flashcardShowAnswer => 'Show answer';

  @override
  String get flashcardKnow => 'I know this';

  @override
  String get flashcardDontKnow => 'Not yet';

  @override
  String get flashcardDirection => 'Direction';

  @override
  String quizPrompt(String word) {
    return 'What does \"$word\" mean?';
  }

  @override
  String quizPromptReverse(String word) {
    return 'Which English word matches \"$word\"?';
  }

  @override
  String get listeningPrompt => 'What did you hear?';

  @override
  String get listeningReplay => 'Play again';

  @override
  String get spellingPrompt => 'Type what you hear';

  @override
  String spellingCorrectIs(String word) {
    return 'Correct spelling: $word';
  }

  @override
  String get spellingCheck => 'Check';

  @override
  String get pronunciationCaveat =>
      'Pronunciation hints are approximate. Audio is the best guide.';

  @override
  String get searchSkillsHint => 'Search English or Nepali';

  @override
  String get searchQuestionsHint => 'Search questions';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsOverallAccuracy => 'Overall accuracy';

  @override
  String get statsQuestionsAnswered => 'Questions answered';

  @override
  String get statsMockExams => 'Mock tests';

  @override
  String get statsBestScore => 'Best score';

  @override
  String get statsAverageScore => 'Average score';

  @override
  String get statsStudyDays => 'Study days';

  @override
  String get statsCurrentStreak => 'Current streak';

  @override
  String get statsLongestStreak => 'Longest streak';

  @override
  String get statsTopicPerformance => 'Topic performance';

  @override
  String get statsFocusTopics => 'Focus on these topics';

  @override
  String get statsVocabulary => 'Skills & vocab progress';

  @override
  String get statsVocabDetailTitle => 'Vocabulary progress';

  @override
  String get statsVocabLearned => 'Learned';

  @override
  String get statsVocabMastered => 'Mastered';

  @override
  String get statsVocabLearning => 'Still learning';

  @override
  String get statsVocabAccuracy => 'Flashcard accuracy';

  @override
  String statsVocabFocus(String category) {
    return 'Focus on $category vocabulary';
  }

  @override
  String get statsVocabCategories => 'By category';

  @override
  String get statsAchievements => 'Achievements';

  @override
  String get statsHistory => 'Session history';

  @override
  String get statsAdvancedLocked => 'Advanced statistics are part of Premium';

  @override
  String get weeklySummaryTitle => 'This week';

  @override
  String get monthlySummaryTitle => 'This month';

  @override
  String get summaryQuestions => 'Questions';

  @override
  String get summaryStudyDays => 'Study days';

  @override
  String summaryImprovement(int percent) {
    return 'Accuracy improved by $percent%';
  }

  @override
  String summaryDecline(int percent) {
    return 'Accuracy is $percent% lower than last period';
  }

  @override
  String get summarySteady => 'Your accuracy is holding steady.';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementFirstPractice => 'First practice';

  @override
  String get achievementFirstPracticeDesc =>
      'Complete your first practice session';

  @override
  String get achievement100Questions => '100 questions';

  @override
  String get achievement100QuestionsDesc => 'Answer 100 questions';

  @override
  String get achievement500Questions => '500 questions';

  @override
  String get achievement500QuestionsDesc => 'Answer 500 questions';

  @override
  String get achievementFirstMock => 'First mock exam';

  @override
  String get achievementFirstMockDesc => 'Complete a full mock exam';

  @override
  String get achievementPerfectScore => 'Perfect score';

  @override
  String get achievementPerfectScoreDesc => 'Finish a session with 100%';

  @override
  String get achievementStreak7 => '7 day streak';

  @override
  String get achievementStreak7Desc => 'Practice seven days in a row';

  @override
  String get achievementStreak30 => '30 day streak';

  @override
  String get achievementStreak30Desc => 'Practice thirty days in a row';

  @override
  String get achievementTopicMaster => 'Topic master';

  @override
  String get achievementTopicMasterDesc => 'Reach 90% in any topic';

  @override
  String get achievementExamReady => 'Exam ready';

  @override
  String get achievementExamReadyDesc => 'Reach the readiness threshold';

  @override
  String get achievementLocked => 'Locked';

  @override
  String get countdownTitle => 'Your IELTS exam goal';

  @override
  String get countdownDaysLabel => 'days until your goal';

  @override
  String get countdownUnconfirmed => 'The official date is not confirmed yet.';

  @override
  String get countdownSetTarget => 'Set your target date';

  @override
  String get countdownTargetLabel => 'Your target date';

  @override
  String planRecommendation(int count) {
    return 'Your target needs about $count questions per day';
  }

  @override
  String planQuestionsRemaining(int count) {
    return '$count questions remaining';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPreparation => 'Preparation';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsSoundFeedback => 'Sound & feedback';

  @override
  String get settingsPremiumSection => 'Premium';

  @override
  String get settingsData => 'Your data';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsUiLanguage => 'App language';

  @override
  String get settingsQuestionLanguage => 'Explanation language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsDailyGoal => 'Daily goal';

  @override
  String dailyGoalQuestions(int count) {
    return '$count questions per day';
  }

  @override
  String get dailyGoalRecommended => 'Recommended';

  @override
  String get settingsTargetDate => 'Target date';

  @override
  String get settingsTargetDateNone => 'Not set';

  @override
  String get settingsFastMode => 'Fast mode';

  @override
  String get settingsFastModeSub => 'Shorter feedback between questions';

  @override
  String get settingsBilingual => 'Show Nepali and English together';

  @override
  String get settingsNotificationsOn => 'Daily reminder';

  @override
  String get settingsNotificationTime => 'Reminder time';

  @override
  String get settingsFrequency => 'Frequency';

  @override
  String get frequencyDaily => 'Every day';

  @override
  String get frequencyWeekdays => 'Weekdays';

  @override
  String get frequencyCustom => 'Custom';

  @override
  String get frequencyOff => 'Off';

  @override
  String get settingsSounds => 'Sounds';

  @override
  String get settingsHaptics => 'Haptic feedback';

  @override
  String get settingsAutoplayAudio => 'Autoplay question audio';

  @override
  String get settingsPremiumStatusFree => 'Free version';

  @override
  String get settingsPremiumStatusPremium => 'Premium — lifetime';

  @override
  String get settingsRestore => 'Restore purchase';

  @override
  String get settingsExport => 'Export progress';

  @override
  String get settingsImport => 'Import progress';

  @override
  String get settingsExportNote =>
      'Your progress stays on this device and contains no personal data.';

  @override
  String get settingsReset => 'Reset progress';

  @override
  String get settingsResetTitle => 'Reset all progress?';

  @override
  String get settingsResetBody =>
      'This permanently removes your local study progress. Study content is not affected.';

  @override
  String get settingsAbout => 'About this app';

  @override
  String get settingsSources => 'Sources';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsContentVersion => 'Content version';

  @override
  String get paywallTitleBrowse => 'Unlock your full preparation';

  @override
  String get paywallTitleLimit => 'You\'ve completed your free preparation';

  @override
  String get paywallSubtitle => 'Continue with everything unlocked.';

  @override
  String get benefitQuestions => '1,000+ practice questions';

  @override
  String get benefitMocks => 'Unlimited mock tests';

  @override
  String get benefitTopics => 'Every topic';

  @override
  String get benefitSkills => 'Full IELTS Skills & Vocab';

  @override
  String get benefitStats => 'Advanced statistics';

  @override
  String get benefitSmart => 'Smart practice';

  @override
  String get benefitSimulator => 'Timed simulator';

  @override
  String get benefitNoAds => 'No advertisements';

  @override
  String get benefitUpdates => 'Future content updates';

  @override
  String get paywallPriceNote => 'One-time purchase · Lifetime access';

  @override
  String paywallUnlock(String price) {
    return 'Unlock for $price';
  }

  @override
  String get paywallMaybeLater => 'Maybe later';

  @override
  String get paywallRestore => 'Restore purchase';

  @override
  String get purchaseFailed =>
      'The purchase didn\'t complete. You have not been charged.';

  @override
  String get purchaseSuccess => 'Premium unlocked. Thank you.';

  @override
  String get premiumBadge => 'Premium';

  @override
  String get studyGuideTitle => 'Study guide';

  @override
  String get studyGuideNote => 'Key exam notes & tips';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutIndependent =>
      'This application is an independent IELTS preparation tool with English and Nepali explanations. It is not affiliated with British Council, IDP, or Cambridge English.';

  @override
  String get aboutContentKinds =>
      'Questions are independent practice material for IELTS Academic and General Training. They are not official exam papers.';

  @override
  String get aboutReadiness =>
      'The readiness indicator is generated by this app from your practice history. It is not an official prediction of passing.';

  @override
  String get disclaimerTitle => 'Independent practice material';

  @override
  String get disclaimerBody =>
      'IELTS Learning 2027 is an independent exam-preparation app. Practice questions are educational material, not official IELTS papers from British Council, IDP, or Cambridge English. Always verify official test rules at ielts.org.';

  @override
  String get disclaimerBanner =>
      'Independent IELTS Academic & GT prep app with English & Nepali support.';

  @override
  String get disclaimerContinue => 'I understand';

  @override
  String get settingsEarlyAccess => 'Full access · early access';

  @override
  String get settingsEarlyAccessSub =>
      'All features unlocked during the free early-access launch.';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get errorContentLoad => 'We couldn\'t load the study content.';

  @override
  String get offlineNotice =>
      'You\'re offline. Everything except ads still works.';

  @override
  String get audioUnavailable => 'Audio isn\'t available for this item.';

  @override
  String get filterAll => 'All';

  @override
  String get filterWeak => 'Weak areas';

  @override
  String get filterUnseen => 'Not seen yet';

  @override
  String get filterBookmarked => 'Saved';

  @override
  String get filterIncorrect => 'Previously wrong';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyVeryHard => 'Very hard';

  @override
  String get notificationChannelName => 'Study reminders';

  @override
  String get notificationChannelDescription =>
      'Daily reminders to practise IELTS';

  @override
  String get notificationDailyTitle => 'Time to practise';

  @override
  String get notificationDailyBody =>
      'A few questions today keeps you on track.';

  @override
  String get notificationPermissionDeniedTitle => 'Notifications are off';

  @override
  String get notificationPermissionDeniedBody =>
      'Enable notifications in your device Settings to receive study reminders.';

  @override
  String get settingsStudyDays => 'Study days';

  @override
  String get sessionEmptyDeckTitle => 'Nothing to practise yet';

  @override
  String get sessionEmptyDeckBody =>
      'Answer more questions or try a different practice mode.';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get settingsPrivacyBody =>
      'This app stores your study progress locally on your device. No account is required. We do not sell your data. Optional study reminders use local notifications on your device. We do not collect analytics. Speaking practice uses your device\'s speech recognition (Google or Apple) to turn your voice into text.\n\nThe free version shows Google AdMob ads (banners, occasional full-screen ads, and optional rewarded videos to unlock practice mocks). Ad partners may process device and advertising identifiers under their policies. Purchasing premium (when available) removes ads.\n\nFull privacy policy: https://kripas1369.github.io/ielts-learning-2027-legal/privacy.html\nContact: kripask50@gmail.com';

  @override
  String get settingsTermsBody =>
      'This is an independent study tool. It is not affiliated with or endorsed by IELTS, the British Council, IDP, or Cambridge University Press & Assessment. Content is for practice only and does not guarantee any exam result.\n\nFull terms: https://kripas1369.github.io/ielts-learning-2027-legal/terms.html\nContact: kripask50@gmail.com';

  @override
  String get artTitle => 'Der, die, das';

  @override
  String get artModePractice => 'Practice';

  @override
  String get artModeTimed => 'Timed (60 s)';

  @override
  String get artModeWeak => 'Weak words';

  @override
  String get artModeSub => 'Choose the article for each noun';

  @override
  String get artPrompt => 'Which article?';

  @override
  String get artCorrect => 'Correct!';

  @override
  String artWrong(String article) {
    return 'Not quite. It is $article.';
  }

  @override
  String get artNext => 'Next';

  @override
  String artScore(int correct, int answered) {
    return '$correct of $answered correct';
  }

  @override
  String artStreak(int count) {
    return 'Streak: $count';
  }

  @override
  String artTimeLeft(int seconds) {
    return '$seconds s left';
  }

  @override
  String get artFinishTitle => 'Round complete';

  @override
  String get artTimeUp => 'Time is up';

  @override
  String artBestStreak(int count) {
    return 'Best streak: $count';
  }

  @override
  String get artNothingToDrill =>
      'No nouns to drill yet. Answer more vocabulary first.';

  @override
  String get artDrillAgain => 'Drill again';

  @override
  String get artStart => 'Start';

  @override
  String get courseTitle => 'IELTS Band courses';

  @override
  String get courseSub =>
      'Units open in order. Pass each unit to unlock the next; each level opens when the one before is complete.';

  @override
  String courseUnitOf(int number) {
    return 'Unit $number';
  }

  @override
  String get courseLockedHint => 'Pass the previous unit first';

  @override
  String get courseNotStarted => 'Not started';

  @override
  String courseBest(int percent) {
    return 'Best $percent%';
  }

  @override
  String get coursePassedBadge => 'Passed';

  @override
  String get courseLearn => 'You will learn';

  @override
  String get courseGrammar => 'Grammar';

  @override
  String courseExercises(int count) {
    return 'Exercises ($count)';
  }

  @override
  String get courseStartExercises => 'Start exercises';

  @override
  String courseQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get courseResultPassed => 'Unit passed!';

  @override
  String courseResultFailed(int pass) {
    return 'Not yet. You need $pass% to pass.';
  }

  @override
  String courseScore(int percent) {
    return 'You scored $percent%';
  }

  @override
  String get courseRetry => 'Try again';

  @override
  String get courseNextUnit => 'Next unit';

  @override
  String get courseBackToCourse => 'Back to course';

  @override
  String get courseBuilderLink => 'Practise word order';

  @override
  String get courseExplain => 'Explanation';

  @override
  String get sbTitle => 'Sentence builder';

  @override
  String get sbInstruction => 'Tap the words in the correct order.';

  @override
  String get sbMeaning => 'Meaning';

  @override
  String get sbCheck => 'Check';

  @override
  String get sbClear => 'Clear';

  @override
  String get sbNext => 'Next sentence';

  @override
  String get sbCorrect => 'Correct word order!';

  @override
  String get sbWrong => 'Not quite. The correct order is shown above.';

  @override
  String sbRoundScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get sbDone => 'Round complete';

  @override
  String get sbEmpty => 'No sentences yet.';

  @override
  String get sbPracticeAgain => 'Practise again';

  @override
  String get hubCourses => 'IELTS Band courses';

  @override
  String get hubCoursesSub => 'Twelve units with grammar and exercises';

  @override
  String get hubArticles => 'Der, die, das trainer';

  @override
  String get hubArticlesSub => 'Learn each noun\'s gender';

  @override
  String get hubBuilder => 'Sentence builder';

  @override
  String get hubBuilderSub => 'Put the words in the right order';

  @override
  String get courseEmpty => 'No course content yet.';

  @override
  String get courseSeeResult => 'See result';

  @override
  String get hubListening => 'Listening lab';

  @override
  String get hubListeningSub =>
      'Dialogues at normal and slow speed, with quizzes';

  @override
  String get listenTitle => 'Listening lab';

  @override
  String get listenSub =>
      'IELTS Listening Parts 1–4 dialogues and talks. Play each line at normal or slow speed, then check your comprehension.';

  @override
  String get listenEmpty => 'No listening scenarios yet.';

  @override
  String get listenListenTitle => 'Listen';

  @override
  String get listenLineNormal => 'Play line';

  @override
  String get listenLineSlow => 'Play line slowly';

  @override
  String get listenShowTranscript => 'Show transcript';

  @override
  String get listenHideTranscript => 'Hide transcript';

  @override
  String get listenQuestionTitle => 'Understanding';

  @override
  String get listenBlankTitle => 'Fill in the missing word';

  @override
  String get listenCorrect => 'Correct!';

  @override
  String get listenWrong => 'Not quite';

  @override
  String listenAnswerWas(Object word) {
    return 'The answer was: $word';
  }

  @override
  String listenResult(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get listenTryAgain => 'Try again';

  @override
  String get listenAllScenarios => 'All scenarios';

  @override
  String get wordListenSlow => 'Listen slowly';

  @override
  String get hubWriting => 'Writing practice';

  @override
  String get hubWritingSub =>
      'Letters checked by rules: greeting, length, register';

  @override
  String get hubSpeaking => 'Speaking practice';

  @override
  String get hubSpeakingSub =>
      'Say a sentence aloud and see which words were heard';

  @override
  String get todayTitle => 'Today';

  @override
  String todayLevel(String level) {
    return 'Your level: $level';
  }

  @override
  String todayRevisionDue(int count) {
    return 'Review $count words today';
  }

  @override
  String get todayRevisionNone => 'Nothing due for revision today.';

  @override
  String get todayStartRevision => 'Start smart revision';

  @override
  String todayContinue(String title) {
    return 'Continue: $title';
  }

  @override
  String get todayAllUnitsDone => 'Every unit is passed. Try a practice mock.';

  @override
  String get cefrProgressTitle => 'Band course progress';

  @override
  String cefrHeadline(String level) {
    return 'You are working on $level';
  }

  @override
  String get cefrAllDone => 'All four course tiers complete';

  @override
  String cefrLevelRow(String level, int passed, int total, int accuracy) {
    return '$level: $passed of $total units passed · $accuracy% right';
  }

  @override
  String cefrLevelRowNoAccuracy(String level, int passed, int total) {
    return '$level: $passed of $total units passed';
  }

  @override
  String get recoTitle => 'Next steps';

  @override
  String recoReview(int count) {
    return 'Review $count due words';
  }

  @override
  String recoPractice(String topic, int accuracy) {
    return 'Practise $topic ($accuracy% right)';
  }

  @override
  String recoUnit(String unit) {
    return 'Continue $unit';
  }

  @override
  String get recoWriting => 'Write a short letter';

  @override
  String get recoSpeaking => 'Practise speaking aloud';

  @override
  String get courseLockedCourse =>
      'Finish the previous course to unlock this one.';

  @override
  String mockLevelSection(String level) {
    return '$level practice mocks';
  }

  @override
  String get writingTitle => 'Writing practice';

  @override
  String get writingSub =>
      'Write a short letter. Rules check the greeting, closing, length, topic words and register.';

  @override
  String writingLevelSection(String level) {
    return '$level letters';
  }

  @override
  String get writingPlaceholder => 'Write your letter here…';

  @override
  String get writingCheck => 'Check my letter';

  @override
  String get writingShowModel => 'Show model answer';

  @override
  String get writingHideModel => 'Hide model answer';

  @override
  String writingWordCount(int count, int min, int max) {
    return '$count words (aim for $min–$max)';
  }

  @override
  String get writingPassed => 'Your letter meets every rule.';

  @override
  String get writingIssuesTitle => 'To improve';

  @override
  String writingIssueGreeting(String options) {
    return 'Start with a greeting, for example: $options';
  }

  @override
  String writingIssueClosing(String options) {
    return 'End with a closing, for example: $options';
  }

  @override
  String writingIssueShort(int count) {
    return 'Write at least $count words.';
  }

  @override
  String writingIssueLong(int count) {
    return 'Keep it to $count words or fewer.';
  }

  @override
  String writingIssueKeywords(String options) {
    return 'Use at least one of these words: $options';
  }

  @override
  String writingIssueConnector(int count, String options) {
    return 'Use at least $count linking word, for example: $options';
  }

  @override
  String get writingIssueFormal => 'Use the formal form (Sie / Ihnen), not du.';

  @override
  String get writingIssueInformal => 'Use the informal form (du), not Sie.';

  @override
  String get writingModelTitle => 'Model answer';

  @override
  String get speakingTitle => 'Speaking practice';

  @override
  String get speakingSub =>
      'Listen, say the IELTS Speaking response aloud, then see which words were heard. Works offline when your device supports on-device English.';

  @override
  String get speakingListen => 'Listen';

  @override
  String get speakingListenSlow => 'Listen slowly';

  @override
  String get speakingStart => 'Speak now';

  @override
  String get speakingStop => 'Stop';

  @override
  String get speakingListening => 'Listening… speak your answer in English';

  @override
  String get speakingUnavailable =>
      'Speech recognition is not available here. Type what you said below instead.';

  @override
  String get speakingTypeLabel => 'Or type what you said';

  @override
  String get speakingCheckTyped => 'Check typed text';

  @override
  String speakingResult(int percent) {
    return '$percent% of the words were heard';
  }

  @override
  String get speakingPerfect => 'Perfect. Every word was heard.';

  @override
  String speakingMissed(String words) {
    return 'Missed: $words';
  }

  @override
  String speakingExtra(String words) {
    return 'Extra words heard: $words';
  }

  @override
  String speakingHeard(String text) {
    return 'You said: $text';
  }

  @override
  String get speakingNext => 'Next sentence';

  @override
  String get speakingNone => 'No sentences available yet.';

  @override
  String get writingFormalTag => 'Formal · Sie';

  @override
  String get writingInformalTag => 'Informal · du';
}
