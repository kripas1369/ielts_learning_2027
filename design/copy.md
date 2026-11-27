# copy.md — l10n key inventory (en / fi / fr)

Cursor owns `lib/l10n/app_en.arb`, `app_fi.arb`, `app_fr.arb`. This file is the **requested key list** from the UI side, with the English reference wording and the tone rules.

Claude uses `l10n.<key>`. If a key is missing, log it in `design/gaps.md`.

---

## Tone rules

- Adult, warm, direct. No baby talk, no exclamation spam, no emoji in body copy.
- Never claim official exam questions. Never imply government endorsement.
- Never promise passing. Readiness is always framed as an app-generated indicator.
- Finnish and French are real translations, not machine leftovers. Finnish institutional terms
  (eduskunta, yhdenvertaisuus) must be correct, not literal.
- Keep button labels under ~18 characters where possible; Finnish and French run long.

---

## Chrome and navigation

```
appName, examName, examYear
tabHome, tabPractice, tabMock, tabFinnish, tabStats, tabSettings
actionNext, actionBack, actionDone, actionStart, actionContinue, actionSkip, actionClose,
actionRetry, actionCancel, actionConfirm, actionSave, actionSubmit, actionReview, actionSearch
```

## Onboarding

```
onboardTitle1  Prepare for Finland Citizenship Test 2027
onboardBody1   An independent study tool for your citizenship preparation.
onboardTitle2  Practice
onboardBody2   Learn by topic and improve your weak areas.
onboardTitle3  Improve your Finnish
onboardBody3   Everyday words and phrases you will actually use.
onboardTitle4  Track your progress
onboardBody4   See where you stand and what to study next.
onboardTargetDateTitle   When is your exam?
onboardTargetDateBody    We'll turn this into a simple daily plan. You can change it later.
onboardTargetDateLater   I'll decide later
onboardStart             Start Preparing
```

## Home

```
greetingMorning, greetingAfternoon, greetingEvening
homeStartFirst           Start your preparation
homeWelcomeBack          Welcome back
homeHeadlineWeakTopic    Your weakest topic is {topic}
homeHeadlineStrong       You're preparing well — {percent}% readiness
homeHeadlineTodayReady   Today's challenge is ready
homeTodayTitle           Today
homeTodayCitizenship     Citizenship
homeTodayFinnish         Finnish
homeTodayComplete        Today's goal complete
homeContinuePractice     Continue practice
homeTodaysChallenge      Today's Challenge
homeQuickPractice        5 minutes today
homeMockExam             Mock exam
homeFinnishBasics        Finnish Basics
homeRecommendation       Practice {topic} today
homeRecommendationReason Your accuracy here is {percent}%
homeYourPreparation      Your preparation
homeStudyGuide           Study guide
streakDays               {count} day streak
streakStarted            Streak started
```

## Question player

```
questionProgress         Question {index} of {total}
questionVerdictCorrect   Correct
questionVerdictIncorrect Not quite
questionCorrectAnswerIs  Correct answer: {option}
questionExplanation      Explanation
questionSource           Source
questionListen           Listen to the question
questionBookmarkAdd      Save question
questionBookmarkRemove   Remove from saved
questionAddNote          Add a note
questionReport           Report an issue
questionPracticeSimilar  Practice similar questions
questionExitTitle        Leave this session?
questionExitBody         Your answers so far are saved.
questionFinish           Finish
practiceContentNotice    Practice question based on official study material
```

## Practice

```
practiceHubTitle
practiceSmart            Smart Practice
practiceSmartSub         Focuses on your weak areas
practiceByTopic          Practice by topic
practiceByTopicSub       Choose what to study
practiceContinue         Continue where you left off
practiceQuick            5 Minutes Today
practiceQuickSub         A short {count}-question session
practiceSaved            Saved questions
practiceMistakes         Mistake bank
practiceMistakesSub      {count} to review
practiceRandom           Random practice
practiceDifficult        Difficult questions
topicQuestionCount       {count} questions
topicAccuracy            {percent}% correct
lockedPremium            Premium
emptyTopicsTitle         No topics available
emptyMistakesTitle       No mistakes yet
emptyMistakesBody        You haven't answered anything incorrectly. Keep going.
emptySavedTitle          Nothing saved yet
emptySavedBody           Tap the bookmark icon on a question to save it here.
emptySearchTitle         No results
```

## Results

```
resultTitleDaily         Today's challenge complete
resultAccuracy           {percent}% accuracy
resultCorrect            Correct
resultIncorrect          Incorrect
resultUnanswered         Unanswered
resultSkipped            Skipped
resultWeakest            Focus next on {topic}
resultWordsLearned       {count} words practiced
congrats1                Well done
congrats2                Great work
congrats3                You're improving
congrats4                Strong session
congrats5                Another step closer
congrats6                Keep it going
resultComeBackTomorrow   Come back tomorrow to continue your streak.
```

## Mock exam

```
mockHubTitle, mockFree, mockLocked, mockBestScore, mockAverageScore, mockCompletedCount
mockIntroQuestions       {count} questions
mockIntroDuration        {minutes} minutes
mockIntroRule1           The timer runs continuously once you start.
mockIntroRule2           You can move between questions.
mockIntroRule3           Explanations appear after you submit.
mockSubmitTitle          Submit your exam?
mockSubmitBody           {answered} answered, {unanswered} unanswered.
mockTimeRemaining        Time remaining
mockQuestionGrid         All questions
examSimulator            Exam simulator
examDayMode              Exam-day mode
examDayChecklist         Checklist
readinessStrong          Strong preparation
readinessKeepPracticing  Keep practicing
readinessMorePractice    More preparation recommended
readinessDisclaimer      This is an app-generated preparation indicator, not a prediction of passing.
```

## Finnish Basics

```
finnishModuleTitle       Finnish Basics
finnishTodayTitle        Today's Finnish
finnishWordsLearned      {learned} of {total} words
finnishMastered          Mastered
finnishLearning          Learning
modeFlashcards           Flashcards
modeQuiz                 Vocabulary quiz
modeListening            Listening
modeSpelling             Spelling
modePhrases              Phrases
modeMyWords              My words
modeDifficult            Words to review
modeSmartReview          Smart review
wordPronunciation        Pronunciation
wordExample              Example
wordListen               Listen
wordSave                 Save word
wordMastery              Mastery
flashcardShowAnswer      Show answer
flashcardKnow            I know this
flashcardDontKnow        Not yet
quizPrompt               What does "{word}" mean?
quizPromptReverse        How do you say "{word}" in Finnish?
listeningPrompt          What did you hear?
spellingPrompt           Type what you hear
spellingCorrect          Correct spelling: {word}
pronunciationCaveat      Pronunciation hints are approximate. Audio is the best guide.
searchFinnishHint        Search Finnish or English
```

## Statistics

```
statsOverallAccuracy, statsQuestionsAnswered, statsMockExams, statsBestScore,
statsAverageScore, statsStudyDays, statsCurrentStreak, statsLongestStreak
statsTopicPerformance    Topic performance
statsFocusTopics         Focus on these topics
statsVocabulary          Finnish progress
statsAchievements        Achievements
statsHistory             Session history
statsAdvancedLocked      Advanced statistics are part of Premium
emptyStatsTitle          No statistics yet
emptyStatsBody           Complete your first practice session to see your progress.
weeklySummaryTitle       This week
monthlySummaryTitle      This month
summaryImprovement       Accuracy improved by {percent}%
summaryDecline           Accuracy is {percent}% lower than last period
achievementFirstPractice, achievement100Questions, achievement500Questions,
achievementFirstMock, achievementPerfectScore, achievementStreak7,
achievementStreak30, achievementTopicMaster, achievementExamReady   (+ matching *Desc keys)
```

## Countdown and plan

```
countdownTitle           Finland Citizenship Test {year}
countdownDays            {count}
countdownDaysLabel       days until your exam
countdownUnconfirmed     The official date is not confirmed yet.
countdownSetTarget       Set your target date
planRecommendation       Your target needs about {count} questions per day
planQuestionsRemaining   {count} questions remaining
```

## Settings

```
settingsPreparation, settingsLanguageSection, settingsAppearance, settingsNotifications,
settingsSoundFeedback, settingsPremiumSection, settingsData, settingsAboutSection
settingsUiLanguage       App language
settingsQuestionLanguage Question language
settingsTheme            Appearance
themeSystem, themeLight, themeDark
settingsDailyGoal        Daily goal
dailyGoalQuestions       {count} questions per day
settingsFastMode         Fast mode
settingsFastModeSub      Shorter feedback between questions
settingsBilingual        Show Finnish and English together
settingsNotificationsOn  Daily reminder
settingsNotificationTime Reminder time
settingsFrequency        Frequency
frequencyDaily, frequencyWeekdays, frequencyCustom, frequencyOff
settingsSounds, settingsHaptics, settingsAutoplayAudio
settingsPremiumStatusFree     Free version
settingsPremiumStatusPremium  Premium — lifetime
settingsRestore          Restore purchase
settingsExport           Export progress
settingsImport           Import progress
settingsExportNote       Your progress stays on this device and contains no personal data.
settingsReset            Reset progress
settingsResetTitle       Reset all progress?
settingsResetBody        This permanently removes your local study progress. Content and your purchase are not affected.
settingsAbout, settingsSources, settingsPrivacy, settingsTerms, settingsSupport
settingsAppVersion       App version
settingsContentVersion   Content version
```

## Premium

```
paywallTitleBrowse       Unlock your full preparation
paywallTitleLimit        You've completed your free preparation
paywallSubtitle          Continue with everything unlocked.
benefitQuestions         1,000+ practice questions
benefitMocks             Unlimited mock exams
benefitTopics            All topics
benefitFinnish           Full Finnish Basics
benefitStats             Advanced statistics
benefitSmart             Smart practice
benefitSimulator         Exam simulator
benefitNoAds             No advertisements
benefitUpdates           Future content updates
paywallPriceNote         One-time purchase · Lifetime access
paywallUnlock            Unlock for {price}
paywallMaybeLater        Maybe later
paywallRestore           Restore purchase
purchaseFailed           The purchase didn't complete. You have not been charged.
purchaseSuccess          Premium unlocked. Thank you.
```

## Legal and states

```
aboutIndependent   This application is an independent study and practice tool. It is not affiliated
                   with, endorsed by, or produced by the Finnish government.
aboutContentKinds  Questions are practice material created for preparation and based on publicly
                   available study material. They are not official exam questions.
aboutReadiness     The readiness indicator is generated by this app from your practice history. It
                   is not an official prediction of passing.
errorGeneric       Something went wrong.
errorContentLoad   We couldn't load the study content.
offlineNotice      You're offline. Everything except ads still works.
audioUnavailable   Audio isn't available for this item.
```
