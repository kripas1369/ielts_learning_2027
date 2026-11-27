# contracts.md — ViewState + callbacks

The API between the two studios. Claude builds screens against these shapes. Cursor implements the real ones in `lib/features/*/application/` and maps domain → ViewState.

Until Cursor's versions exist, Claude creates **identical** immutable fixture classes in `lib/features/*/presentation/state/` plus a `*_fixtures.dart` with sample values, so screens compile and can be previewed. When Cursor ships the real state, the fixture file is deleted and only the import changes.

Rules for both sides:
- ViewStates are immutable, `const`-constructible, and contain **display-ready** values (already formatted percentages, already localized-by-key identifiers).
- No domain objects, no repositories, no `Future`s inside state.
- Text that varies (congratulations, headlines, recommendation reasons) is passed as an **l10n key + args**, never as an English sentence.
- Every screen state carries `UiStatus status` and optional `String? errorKey`.

```dart
enum UiStatus { loading, data, empty, error }
```

Shared value types:

```dart
enum Correctness { unanswered, correct, incorrect }
enum ReadinessBand { strong, keepPracticing, morePractice }
enum MasteryLevel { unseen, learning, familiar, strong, mastered }
enum SessionKind { daily, topic, smart, quick, saved, mistakes, random, difficult, vocabToday, vocabQuiz, listening, spelling, flashcards }
enum LockReason { none, premium }
```

---

## Home

```dart
class HomeViewState {
  final UiStatus status;
  final bool isNewUser;
  final bool isPremium;
  final String examNameKey;          // or resolved exam name from config
  final int examYear;
  final String greetingKey;          // morning/afternoon/evening
  final String headlineKey;          // welcomeBack | weakTopic | strongPerformance | startFirst
  final String? headlineArg;         // e.g. topic title
  final int todayQuestionsDone, todayQuestionsGoal;
  final int? todayWordsDone, todayWordsGoal;   // null when language module disabled
  final bool todayComplete;
  final int streakDays;
  final bool streakIncrementedToday;
  final int readinessPercent;
  final ReadinessBand readinessBand;
  final String? continueLabelKey;    // null when nothing to continue
  final String? recommendedTopicTitle;
  final int? recommendedTopicAccuracy;
  final int? daysUntilExam;          // null when date unconfirmed
  final bool showAdSlot;
}
```

Callbacks: `onStartToday`, `onContinue`, `onOpenMock`, `onOpenFinnish`, `onOpenTopics`, `onOpenStats`, `onOpenCountdown`, `onOpenStudyGuide`, `onOpenRecommendedTopic`, `onOpenPremium`, `onOpenWeeklySummary`.

---

## Question player

```dart
class QuestionViewState {
  final UiStatus status;
  final int index, total;            // display as index+1 / total
  final SessionKind kind;
  final bool examMode;               // strips chrome, hides correctness until end
  final bool fastMode;
  final String stem;
  final String? bilingualStem;       // secondary language line, null when off
  final List<AnswerOptionViewState> options;
  final String? selectedOptionId;
  final Correctness correctness;
  final bool revealed;
  final String? explanation;
  final String? sourceTitle, sourceUrl;
  final String? imageAsset, imageAlt;
  final bool audioAvailable, audioPlaying;
  final bool bookmarked;
  final bool hasNote;
  final List<WordHelpChip> wordHelp; // empty in exam mode
  final int? secondsRemaining;       // exam/mock only
  final bool canGoBack, canGoNext, isLast;
}

class AnswerOptionViewState {
  final String id;                   // "A".."D"
  final String text;
  final bool isSelected, isCorrect, showAsCorrect, showAsIncorrect, isEnabled;
}

class WordHelpChip { final String id, finnish; }
```

Callbacks: `onSelect(String optionId)`, `onNext`, `onPrevious`, `onFinish`, `onToggleBookmark`, `onOpenNote`, `onReport`, `onPlayAudio`, `onOpenWord(String id)`, `onPracticeSimilar`, `onExit`, `onHapticSuccess`, `onHapticError`.

---

## Practice hub / topics / lists

```dart
class PracticeHubViewState {
  final UiStatus status;
  final bool isPremium, showAdSlot;
  final int quickSessionSize;                 // "5 minutes" ≈ N questions
  final String? continueLabelKey;
  final int mistakeCount, savedCount;
  final List<PracticeModeViewState> modes;
}

class PracticeModeViewState {
  final SessionKind kind;
  final String titleKey, subtitleKey;
  final String? subtitleArg;
  final LockReason lock;
}

class TopicListViewState {
  final UiStatus status;
  final List<TopicRowViewState> topics;
}

class TopicRowViewState {
  final String id, title;
  final int questionCount, answeredCount, accuracyPercent, progressPercent;
  final LockReason lock;
}
```

Callbacks: `onStartMode(SessionKind)`, `onOpenTopic(String id)`, `onOpenMistakes`, `onOpenSaved`, `onOpenSearch`, `onOpenPremium`.

---

## Session result (practice / daily / Finnish)

```dart
class SessionResultViewState {
  final SessionKind kind;
  final int correct, incorrect, skipped, total, accuracyPercent;
  final String congratulationKey;     // rotated by state, never repeated back-to-back
  final int streakDays;
  final bool streakIncremented;
  final int? wordsLearned;            // Finnish sessions
  final String? weakestTopicTitle;
  final bool showReview;
  final bool celebrate;               // high score, subtle only
}
```

Callbacks: `onContinuePracticing`, `onReview`, `onDone`, `onPracticeWeakTopic`.

---

## Mock exam

```dart
class MockHubViewState {
  final UiStatus status;
  final bool isPremium, showAdSlot;
  final List<MockCardViewState> mocks;
  final int? bestScorePercent, averageScorePercent, completedCount;
  final bool simulatorLocked, examDayLocked;
}

class MockCardViewState {
  final String id, title;
  final int questionCount, durationMinutes;
  final LockReason lock;
  final int? lastScorePercent;
}

class MockResultViewState {
  final int scorePercent, correct, incorrect, unanswered, total;
  final int durationUsedSeconds;
  final ReadinessBand band;
  final List<TopicScoreViewState> weakTopics, strongTopics;
}

class TopicScoreViewState { final String id, title; final int accuracyPercent; }
```

Callbacks: `onStartMock(String id)`, `onOpenSimulator`, `onOpenExamDay`, `onSubmit`, `onConfirmSubmit`, `onReview`, `onPracticeTopic(String id)`, `onDone`, `onOpenPremium`.

---

## Language Basics (Finnish)

```dart
class LanguageBasicsViewState {
  final UiStatus status;
  final String moduleTitle;                  // "Finnish Basics" — from config, never hardcoded
  final bool isPremium, showAdSlot;
  final int todayWordsDone, todayWordsGoal;
  final int wordsLearned, wordsMastered, wordsLearning, totalWords;
  final int accuracyPercent, streakDays;
  final int savedCount, difficultCount;
  final List<VocabModeViewState> modes;
  final List<TopicRowViewState> categoriesPreview;
  final bool listeningAvailable;             // false → hide the mode entirely
}

class VocabModeViewState {
  final SessionKind kind; final String titleKey, subtitleKey; final LockReason lock;
}

class WordViewState {
  final String id, finnish, gloss;
  final String? pronunciation, exampleFinnish, exampleGloss;
  final bool audioAvailable, audioPlaying, saved;
  final MasteryLevel mastery;
  final String? imageAsset, imageAlt;
}

class FlashcardViewState {
  final int index, total;
  final WordViewState word;
  final bool revealed, reverseDirection;
}

class SpellingViewState {
  final int index, total;
  final WordViewState word;
  final String input;
  final bool submitted, isCorrect;
  final String? correctSpelling;
}
```

Callbacks: `onStartMode`, `onOpenCategory`, `onOpenWord`, `onToggleSave`, `onPlayAudio`, `onReveal`, `onKnow`, `onDontKnow`, `onToggleDirection`, `onInputChanged`, `onSubmitSpelling`, `onOpenSearch`, `onOpenPremium`.

---

## Statistics

```dart
class StatsViewState {
  final UiStatus status;
  final bool isPremium;
  final int overallAccuracyPercent, questionsAnswered, mockCount;
  final int? bestScorePercent, averageScorePercent;
  final int studyDays, currentStreak, longestStreak;
  final int readinessPercent; final ReadinessBand band;
  final List<TopicScoreViewState> topicScores, focusTopics;
  final VocabStatsViewState? vocab;
  final List<AchievementViewState> recentAchievements;
  final bool advancedLocked;
}

class VocabStatsViewState {
  final int learned, mastered, learning, total, accuracyPercent;
  final List<TopicScoreViewState> categoryScores;
  final String? focusCategoryTitle;
}

class AchievementViewState {
  final String id, titleKey, descriptionKey, iconKey;
  final bool unlocked; final int? progress, target;
}
```

Callbacks: `onOpenTopics`, `onOpenVocabStats`, `onOpenAchievements`, `onOpenHistory`, `onPracticeTopic`, `onOpenPremium`.

---

## Countdown / summaries / study plan

```dart
class CountdownViewState {
  final String examName; final int examYear;
  final int? daysRemaining;              // null → unconfirmed date copy
  final DateTime? personalTargetDate;
  final int? recommendedDailyQuestions;
  final int questionsRemaining;
}

class PeriodSummaryViewState {
  final bool isWeek;
  final int questions, accuracyPercent, mockCount, studyDays, streakDays;
  final int? improvementPercent;          // signed
  final String? messageKey;
  final List<TopicScoreViewState> movers;
}
```

---

## Settings

```dart
class SettingsViewState {
  final String uiLanguageCode;           // en | fi | fr
  final String questionLanguageCode;     // en | fi
  final ThemeModeOption theme;           // system | light | dark
  final bool notificationsEnabled; final String? notificationTimeLabel;
  final NotificationFrequency frequency; // daily | weekdays | custom | off
  final int dailyGoal; final List<int> dailyGoalOptions;
  final bool soundsEnabled, hapticsEnabled, autoplayAudio, bilingualPractice, fastMode;
  final bool isPremium; final String? premiumStatusKey;
  final String appVersion, contentVersion;
  final DateTime? personalTargetDate;
}
```

Callbacks: `onChangeUiLanguage`, `onChangeQuestionLanguage`, `onChangeTheme`, `onToggleNotifications`, `onPickNotificationTime`, `onChangeFrequency`, `onChangeDailyGoal`, `onToggleSounds`, `onToggleHaptics`, `onToggleAutoplay`, `onToggleBilingual`, `onToggleFastMode`, `onRestorePurchase`, `onOpenPremium`, `onExportProgress`, `onImportProgress`, `onResetProgress`, `onOpenAbout`, `onOpenSources`, `onOpenPrivacy`, `onOpenTerms`, `onOpenSupport`, `onPickTargetDate`.

---

## Premium

```dart
class PaywallViewState {
  final bool limitReached;
  final String? limitContextKey;     // questions | mocks | vocabulary | topics | stats | simulator
  final String priceLabel;           // from config, e.g. "$9.99"
  final List<String> benefitKeys;
  final PurchasePhase phase;         // idle | purchasing | restoring | success | failure
  final String? errorKey;
}
```

Callbacks: `onUnlock`, `onRestore`, `onMaybeLater`, `onOpenTerms`, `onOpenPrivacy`.

---

## Search

```dart
class SearchViewState {
  final UiStatus status;
  final String query;
  final List<FilterChipViewState> filters;
  final List<SearchResultViewState> results;
}

class FilterChipViewState { final String id, labelKey; final bool selected; }
class SearchResultViewState {
  final String id, primaryText; final String? secondaryText, topicTitle;
  final Correctness? previousResult; final bool bookmarked;
}
```

---

## Gap protocol

If a screen needs something not in this file, Claude appends to `design/gaps.md`:

```
## HomeScreen
- Need `monthlyImprovementPercent` to render the trend arrow. Currently faking with null.
```

Claude does **not** compute it, guess it, or read it from a repository.
