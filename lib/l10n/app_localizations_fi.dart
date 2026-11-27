// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppL10nFi extends AppL10n {
  AppL10nFi([String locale = 'fi']) : super(locale);

  @override
  String get appName => 'IELTS Learning 2027';

  @override
  String get examName => 'IELTS Learning 2027';

  @override
  String get examYear => 'Band 5–9 · २०२७';

  @override
  String get tabHome => 'होम';

  @override
  String get tabPractice => 'अभ्यास';

  @override
  String get tabMock => 'मोक टेस्ट';

  @override
  String get tabSkills => 'सीपहरू';

  @override
  String get tabStats => 'तथ्यांक';

  @override
  String get tabSettings => 'सेटिङ';

  @override
  String get actionNext => 'अर्को';

  @override
  String get actionBack => 'पछाडि';

  @override
  String get actionDone => 'सकियो';

  @override
  String get actionStart => 'सुरु गर्नुहोस्';

  @override
  String get actionContinue => 'जारी राख्नुहोस्';

  @override
  String get actionSkip => 'छोड्नुहोस्';

  @override
  String get actionClose => 'बन्द गर्नुहोस्';

  @override
  String get actionPause => 'रोक्नुहोस्';

  @override
  String get actionResume => 'फेरि सुरु';

  @override
  String get mockPausedTitle => 'Mock exam paused';

  @override
  String get mockPausedBody =>
      'Take a break — the countdown is frozen. Tap resume when you are ready.';

  @override
  String get mockCompletedBanner => 'COMPLETED';

  @override
  String get actionRetry => 'फेरि प्रयास';

  @override
  String get actionCancel => 'रद्द';

  @override
  String get actionConfirm => 'ठीक छ';

  @override
  String get actionSave => 'सेभ';

  @override
  String get actionSubmit => 'पेश गर्नुहोस्';

  @override
  String get actionReview => 'उत्तर हेर्नुहोस्';

  @override
  String get actionSearch => 'खोज्नुहोस्';

  @override
  String get actionSeeAll => 'सबै हेर्नुहोस्';

  @override
  String get actionFinish => 'समाप्त';

  @override
  String get onboardTitle1 => 'IELTS Learning 2027 सँग तयारी गर्नुहोस्';

  @override
  String get onboardBody1 =>
      'Academic र General Training अभ्यास — अंग्रेजी र नेपाली व्याख्यासहित।';

  @override
  String get onboardTitle2 => 'अभ्यास';

  @override
  String get onboardBody2 => 'विषयअनुसार सिक्नुहोस् र कमजोर भाग सुधार्नुहोस्।';

  @override
  String get onboardTitle3 => 'IELTS शब्दभण्डार बनाउनुहोस्';

  @override
  String get onboardBody3 =>
      'Academic शब्द र Speaking वाक्यहरू — नेपाली अर्थसहित।';

  @override
  String get onboardTitle4 => 'प्रगति हेर्नुहोस्';

  @override
  String get onboardBody4 =>
      'तपाईं कहाँ हुनुहुन्छ र अब के सिक्ने भनेर हेर्नुहोस्।';

  @override
  String get onboardTargetDateTitle => 'तपाईंको IELTS परीक्षा कहिले?';

  @override
  String get onboardTargetDateBody =>
      'यसलाई दैनिक योजनामा बदल्छौँ। पछि पनि परिवर्तन गर्न सकिन्छ।';

  @override
  String get onboardTargetDateLater => 'पछि निर्णय गर्छु';

  @override
  String get onboardStart => 'सिक्न सुरु गर्नुहोस्';

  @override
  String get greetingMorning => 'शुभ प्रभात';

  @override
  String get greetingAfternoon => 'नमस्कार';

  @override
  String get greetingEvening => 'शुभ सन्ध्या';

  @override
  String get homeStartFirst => 'सिक्न सुरु गर्नुहोस्';

  @override
  String get homeStartFirstBody => '५ वटा छिटो प्रश्न — करिब २ मिनेट।';

  @override
  String get homeWelcomeBack => 'फेरि स्वागत छ';

  @override
  String get homeHeadlineFirst => 'तयार हुँदा सुरु गर्नुहोस्';

  @override
  String get homePathTitle => 'कसरी सिक्ने';

  @override
  String get homePathPractice => 'विषयअनुसार अभ्यास';

  @override
  String homePathPracticeSub(int questions, int topics) {
    return '$questions questions · $topics topics';
  }

  @override
  String get homePathMock => 'मोक टेस्ट दिनुहोस्';

  @override
  String homePathMockSub(int count) {
    return '$count timed practice tests';
  }

  @override
  String get homePathSkills => 'IELTS सीप र शब्दभण्डार';

  @override
  String homePathSkillsSub(int words) {
    return '$words शब्द · वाक्य पनि';
  }

  @override
  String get homeBrowseTopics => 'विषय हेर्नुहोस्';

  @override
  String homeHeadlineWeakTopic(String topic) {
    return 'Your weakest topic is $topic';
  }

  @override
  String homeHeadlineStrong(int percent) {
    return 'You\'re preparing well — $percent% readiness';
  }

  @override
  String get homeHeadlineTodayReady => 'Today\'s challenge is ready';

  @override
  String get homeHeadlineTodayDone => 'Today\'s goal is complete';

  @override
  String get homeTodayTitle => 'आज';

  @override
  String get homeTodayCitizenship => 'IELTS अभ्यास';

  @override
  String get homeTodaySkills => 'सीपहरू';

  @override
  String get homeTodaysChallenge => 'आजको चुनौती';

  @override
  String homeTodaysChallengeSub(int count, int minutes) {
    return '$count questions · about $minutes minutes';
  }

  @override
  String get homeContinuePractice => 'Continue practice';

  @override
  String get homeQuickPractice => '5 minutes today';

  @override
  String get homeMockExam => 'मोक टेस्ट';

  @override
  String get homeSkillsBasics => 'IELTS सीप';

  @override
  String homeRecommendation(String topic) {
    return 'Practice $topic today';
  }

  @override
  String homeRecommendationReason(int percent) {
    return 'Your accuracy here is $percent%';
  }

  @override
  String get homeYourPreparation => 'Your preparation';

  @override
  String get homeStudyGuide => 'अध्ययन गाइड';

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
  String get practiceContentNotice =>
      'Independent practice material. Not an official exam question.';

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
  String get practiceSmartSub => 'Focuses on your weak areas';

  @override
  String get practiceByTopic => 'Practice by topic';

  @override
  String get practiceByTopicSub => 'Choose what to study';

  @override
  String get practiceContinueSub => 'Pick up where you stopped';

  @override
  String get practiceQuick => '5 minutes today';

  @override
  String practiceQuickSub(int count) {
    return 'A short $count question session';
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
  String get practiceRandomSub => 'Mixed questions from the full bank';

  @override
  String get practiceDifficult => 'Difficult questions';

  @override
  String get practiceDifficultSub => 'The ones most people get wrong';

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
  String get adUnlockHint =>
      'Watch a short video. You’ll have access for the time shown below.';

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
  String get emptyMockTitle => 'अहिले मोक टेस्ट छैन';

  @override
  String get emptyMockBody => 'स्कोर हेर्न पहिलो मोक टेस्ट दिनुहोस्।';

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
  String get mockHubTitle => 'मोक टेस्ट';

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
  String get mockIntroRule1 => 'The timer runs continuously once you start.';

  @override
  String get mockIntroRule2 => 'You can move between questions freely.';

  @override
  String get mockIntroRule3 => 'Explanations appear after you submit.';

  @override
  String get mockStart => 'मोक टेस्ट सुरु';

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
  String get resultTitleMock => 'मोक टेस्ट सकियो';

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
  String get readinessDisclaimer =>
      'An app-generated indicator based on your practice. Not a prediction of passing.';

  @override
  String get skillsModuleTitle => 'IELTS सीपहरू';

  @override
  String get skillsTodayTitle => 'आजको सीप अभ्यास';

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
  String get modePhrasesSub => 'उच्च Band का IELTS वाक्य र वाक्यांश';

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
    return '\"$word\" को सही अंग्रेजी शब्द कुन हो?';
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
  String get searchSkillsHint => 'अंग्रेजी वा नेपाली खोज्नुहोस्';

  @override
  String get searchQuestionsHint => 'Search questions';

  @override
  String get statsTitle => 'तथ्यांक';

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
  String get statsVocabulary => 'सीप र शब्दभण्डार प्रगति';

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
  String get countdownTitle => 'तपाईंको IELTS लक्ष्य';

  @override
  String get countdownDaysLabel => 'दिन बाँकी (लक्ष्य)';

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
  String get settingsTitle => 'सेटिङ';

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
  String get settingsUiLanguage => 'एपको भाषा';

  @override
  String get settingsQuestionLanguage => 'व्याख्या भाषा';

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
  String get settingsTargetDate => 'लक्ष्य मिति';

  @override
  String get settingsTargetDateNone => 'Not set';

  @override
  String get settingsFastMode => 'Fast mode';

  @override
  String get settingsFastModeSub => 'Shorter feedback between questions';

  @override
  String get settingsBilingual => 'नेपाली र अंग्रेजी सँगै देखाउनुहोस्';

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
  String get benefitMocks => 'असीमित मोक टेस्ट';

  @override
  String get benefitTopics => 'Every topic';

  @override
  String get benefitSkills => 'पूर्ण IELTS सीप र शब्दभण्डार';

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
  String get studyGuideNote =>
      'Short summaries for practice only. Always verify facts on official public websites.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutIndependent =>
      'यो स्वतन्त्र IELTS तयारी एप हो। British Council, IDP वा Cambridge English सँग सम्बन्धित छैन।';

  @override
  String get aboutContentKinds =>
      'प्रश्नहरू IELTS Academic र General Training का स्वतन्त्र अभ्यास सामग्री हुन्, आधिकारिक परीक्षा प्रश्न होइनन्।';

  @override
  String get aboutReadiness =>
      'The readiness indicator is generated by this app from your practice history. It is not an official prediction of passing.';

  @override
  String get disclaimerTitle => 'स्वतन्त्र अभ्यास सामग्री';

  @override
  String get disclaimerBody =>
      'IELTS Learning 2027 स्वतन्त्र परीक्षा तयारी एप हो। अभ्यास प्रश्नहरू शैक्षिक सामग्री हुन्, British Council, IDP वा Cambridge का आधिकारिक परीक्षा होइनन्। आधिकारिक नियम ielts.org मा हेर्नुहोस्।';

  @override
  String get disclaimerBanner =>
      'अंग्रेजी र नेपाली व्याख्यासहितको स्वतन्त्र IELTS तयारी एप।';

  @override
  String get disclaimerContinue => 'मैले बुझें';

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
      'IELTS अभ्यासका लागि दैनिक सम्झना';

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
      'यो एपले तपाईंको प्रगति उपकरणमै स्थानीय रूपमा राख्छ। खाता चाहिँदैन।\n\nगोपनीयता: https://kripas1369.github.io/ielts-learning-2027-legal/privacy.html\nसम्पर्क: kripask50@gmail.com';

  @override
  String get settingsTermsBody =>
      'यो स्वतन्त्र अध्ययन उपकरण हो। सामग्री अभ्यासका लागि मात्र।\n\nसर्तहरू: https://kripas1369.github.io/ielts-learning-2027-legal/terms.html\nसम्पर्क: kripask50@gmail.com';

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
  String get courseTitle => 'IELTS Band कोर्सहरू';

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
  String get hubCourses => 'IELTS Band कोर्सहरू';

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
      'IELTS Listening संवाद र व्याख्यान। सामान्य वा सुस्त गतिमा सुनेर प्रश्नको उत्तर दिनुहोस्।';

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
  String get cefrProgressTitle => 'Band कोर्स प्रगति';

  @override
  String cefrHeadline(String level) {
    return 'You are working on $level';
  }

  @override
  String get cefrAllDone => 'सबै चार तह पूरा भयो';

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
      'सुन्नुहोस्, अंग्रेजीमा बोल्नुहोस् र कुन शब्द सुनिए हेर्नुहोस्। अफलाइन अंग्रेजी पहिचान उपलब्ध हुँदा काम गर्छ।';

  @override
  String get speakingListen => 'Listen';

  @override
  String get speakingListenSlow => 'Listen slowly';

  @override
  String get speakingStart => 'Speak now';

  @override
  String get speakingStop => 'Stop';

  @override
  String get speakingListening => 'सुन्दैछ… अंग्रेजीमा बोल्नुहोस्';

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
