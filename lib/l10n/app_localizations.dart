import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fi'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'IELTS Learning 2027'**
  String get appName;

  /// No description provided for @examName.
  ///
  /// In en, this message translates to:
  /// **'IELTS Learning 2027'**
  String get examName;

  /// No description provided for @examYear.
  ///
  /// In en, this message translates to:
  /// **'Band 5–9 · 2027'**
  String get examYear;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get tabPractice;

  /// No description provided for @tabMock.
  ///
  /// In en, this message translates to:
  /// **'Mock test'**
  String get tabMock;

  /// No description provided for @tabSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get tabSkills;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get tabStats;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get actionPause;

  /// No description provided for @actionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get actionResume;

  /// No description provided for @mockPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock exam paused'**
  String get mockPausedTitle;

  /// No description provided for @mockPausedBody.
  ///
  /// In en, this message translates to:
  /// **'Timer paused. Tap resume when ready.'**
  String get mockPausedBody;

  /// No description provided for @mockCompletedBanner.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get mockCompletedBanner;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get actionSubmit;

  /// No description provided for @actionReview.
  ///
  /// In en, this message translates to:
  /// **'Review answers'**
  String get actionReview;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get actionSeeAll;

  /// No description provided for @actionFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get actionFinish;

  /// No description provided for @onboardTitle1.
  ///
  /// In en, this message translates to:
  /// **'Prepare for IELTS 2027'**
  String get onboardTitle1;

  /// No description provided for @onboardBody1.
  ///
  /// In en, this message translates to:
  /// **'Academic & General Training practice with clear English and Nepali explanations.'**
  String get onboardBody1;

  /// No description provided for @onboardTitle2.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get onboardTitle2;

  /// No description provided for @onboardBody2.
  ///
  /// In en, this message translates to:
  /// **'Learn by topic and improve your weak areas.'**
  String get onboardBody2;

  /// No description provided for @onboardTitle3.
  ///
  /// In en, this message translates to:
  /// **'Build Band 7+ vocabulary'**
  String get onboardTitle3;

  /// No description provided for @onboardBody3.
  ///
  /// In en, this message translates to:
  /// **'Academic words, collocations, and speaking phrases with Nepali meanings.'**
  String get onboardBody3;

  /// No description provided for @onboardTitle4.
  ///
  /// In en, this message translates to:
  /// **'Track your progress'**
  String get onboardTitle4;

  /// No description provided for @onboardBody4.
  ///
  /// In en, this message translates to:
  /// **'See where you stand and what to study next.'**
  String get onboardBody4;

  /// No description provided for @onboardTargetDateTitle.
  ///
  /// In en, this message translates to:
  /// **'When is your IELTS exam?'**
  String get onboardTargetDateTitle;

  /// No description provided for @onboardTargetDateBody.
  ///
  /// In en, this message translates to:
  /// **'We turn this into a simple daily plan. You can change it later.'**
  String get onboardTargetDateBody;

  /// No description provided for @onboardTargetDateLater.
  ///
  /// In en, this message translates to:
  /// **'I\'ll decide later'**
  String get onboardTargetDateLater;

  /// No description provided for @onboardStart.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get onboardStart;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @homeStartFirst.
  ///
  /// In en, this message translates to:
  /// **'Start your preparation'**
  String get homeStartFirst;

  /// No description provided for @homeStartFirstBody.
  ///
  /// In en, this message translates to:
  /// **'5 quick questions · 2 min'**
  String get homeStartFirstBody;

  /// No description provided for @homeWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get homeWelcomeBack;

  /// No description provided for @homeHeadlineFirst.
  ///
  /// In en, this message translates to:
  /// **'Ready when you are'**
  String get homeHeadlineFirst;

  /// No description provided for @homePathTitle.
  ///
  /// In en, this message translates to:
  /// **'How to learn'**
  String get homePathTitle;

  /// No description provided for @homePathPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice by topic'**
  String get homePathPractice;

  /// No description provided for @homePathPracticeSub.
  ///
  /// In en, this message translates to:
  /// **'{questions} questions · {topics} topics'**
  String homePathPracticeSub(int questions, int topics);

  /// No description provided for @homePathMock.
  ///
  /// In en, this message translates to:
  /// **'Take a practice mock'**
  String get homePathMock;

  /// No description provided for @homePathMockSub.
  ///
  /// In en, this message translates to:
  /// **'{count} timed practice tests'**
  String homePathMockSub(int count);

  /// No description provided for @homePathSkills.
  ///
  /// In en, this message translates to:
  /// **'IELTS Skills & Vocab'**
  String get homePathSkills;

  /// No description provided for @homePathSkillsSub.
  ///
  /// In en, this message translates to:
  /// **'{words} words · phrases included'**
  String homePathSkillsSub(int words);

  /// No description provided for @homeBrowseTopics.
  ///
  /// In en, this message translates to:
  /// **'Browse topics'**
  String get homeBrowseTopics;

  /// No description provided for @homeHeadlineWeakTopic.
  ///
  /// In en, this message translates to:
  /// **'Your weakest topic is {topic}'**
  String homeHeadlineWeakTopic(String topic);

  /// No description provided for @homeHeadlineStrong.
  ///
  /// In en, this message translates to:
  /// **'{percent}% exam readiness'**
  String homeHeadlineStrong(int percent);

  /// No description provided for @homeHeadlineTodayReady.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge is ready'**
  String get homeHeadlineTodayReady;

  /// No description provided for @homeHeadlineTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal is complete'**
  String get homeHeadlineTodayDone;

  /// No description provided for @homeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTodayTitle;

  /// No description provided for @homeTodayCitizenship.
  ///
  /// In en, this message translates to:
  /// **'IELTS practice'**
  String get homeTodayCitizenship;

  /// No description provided for @homeTodaySkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get homeTodaySkills;

  /// No description provided for @homeTodaysChallenge.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge'**
  String get homeTodaysChallenge;

  /// No description provided for @homeTodaysChallengeSub.
  ///
  /// In en, this message translates to:
  /// **'{count} questions · {minutes} min'**
  String homeTodaysChallengeSub(int count, int minutes);

  /// No description provided for @homeContinuePractice.
  ///
  /// In en, this message translates to:
  /// **'Continue practice'**
  String get homeContinuePractice;

  /// No description provided for @homeQuickPractice.
  ///
  /// In en, this message translates to:
  /// **'5 minutes today'**
  String get homeQuickPractice;

  /// No description provided for @homeMockExam.
  ///
  /// In en, this message translates to:
  /// **'Mock test'**
  String get homeMockExam;

  /// No description provided for @homeSkillsBasics.
  ///
  /// In en, this message translates to:
  /// **'IELTS Skills'**
  String get homeSkillsBasics;

  /// No description provided for @homeRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Practice {topic} today'**
  String homeRecommendation(String topic);

  /// No description provided for @homeRecommendationReason.
  ///
  /// In en, this message translates to:
  /// **'{percent}% accuracy'**
  String homeRecommendationReason(int percent);

  /// No description provided for @homeYourPreparation.
  ///
  /// In en, this message translates to:
  /// **'Your preparation'**
  String get homeYourPreparation;

  /// No description provided for @homeStudyGuide.
  ///
  /// In en, this message translates to:
  /// **'Study guide'**
  String get homeStudyGuide;

  /// No description provided for @homeWeeklySummary.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get homeWeeklySummary;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String streakDays(int count);

  /// No description provided for @streakStart.
  ///
  /// In en, this message translates to:
  /// **'Start a streak'**
  String get streakStart;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {index} of {total}'**
  String questionProgress(int index, int total);

  /// No description provided for @questionVerdictCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get questionVerdictCorrect;

  /// No description provided for @questionVerdictIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get questionVerdictIncorrect;

  /// No description provided for @questionCorrectAnswerIs.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {option}'**
  String questionCorrectAnswerIs(String option);

  /// No description provided for @questionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get questionExplanation;

  /// No description provided for @questionSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get questionSource;

  /// No description provided for @questionListen.
  ///
  /// In en, this message translates to:
  /// **'Listen to the question'**
  String get questionListen;

  /// No description provided for @questionBookmarkAdd.
  ///
  /// In en, this message translates to:
  /// **'Save question'**
  String get questionBookmarkAdd;

  /// No description provided for @questionBookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get questionBookmarkRemove;

  /// No description provided for @questionAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get questionAddNote;

  /// No description provided for @questionNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get questionNoteTitle;

  /// No description provided for @questionReport.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get questionReport;

  /// No description provided for @questionPracticeSimilar.
  ///
  /// In en, this message translates to:
  /// **'Practice similar questions'**
  String get questionPracticeSimilar;

  /// No description provided for @questionExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this session?'**
  String get questionExitTitle;

  /// No description provided for @questionExitBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers so far are saved.'**
  String get questionExitBody;

  /// No description provided for @questionExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get questionExitConfirm;

  /// No description provided for @questionYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get questionYourAnswer;

  /// No description provided for @practiceContentNotice.
  ///
  /// In en, this message translates to:
  /// **'Practice question'**
  String get practiceContentNotice;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportTitle;

  /// No description provided for @reportReasonWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'The answer looks incorrect'**
  String get reportReasonWrongAnswer;

  /// No description provided for @reportReasonTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation problem'**
  String get reportReasonTranslation;

  /// No description provided for @reportReasonTypo.
  ///
  /// In en, this message translates to:
  /// **'Typo'**
  String get reportReasonTypo;

  /// No description provided for @reportReasonOutdated.
  ///
  /// In en, this message translates to:
  /// **'Outdated information'**
  String get reportReasonOutdated;

  /// No description provided for @reportReasonAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'The question is ambiguous'**
  String get reportReasonAmbiguous;

  /// No description provided for @reportComment.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know?'**
  String get reportComment;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Saved on this device.'**
  String get reportSubmitted;

  /// No description provided for @practiceHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceHubTitle;

  /// No description provided for @practiceSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart practice'**
  String get practiceSmart;

  /// No description provided for @practiceSmartSub.
  ///
  /// In en, this message translates to:
  /// **'Targets weak areas'**
  String get practiceSmartSub;

  /// No description provided for @practiceByTopic.
  ///
  /// In en, this message translates to:
  /// **'Practice by topic'**
  String get practiceByTopic;

  /// No description provided for @practiceByTopicSub.
  ///
  /// In en, this message translates to:
  /// **'Pick a topic'**
  String get practiceByTopicSub;

  /// No description provided for @practiceContinueSub.
  ///
  /// In en, this message translates to:
  /// **'Resume last session'**
  String get practiceContinueSub;

  /// No description provided for @practiceQuick.
  ///
  /// In en, this message translates to:
  /// **'5 minutes today'**
  String get practiceQuick;

  /// No description provided for @practiceQuickSub.
  ///
  /// In en, this message translates to:
  /// **'{count} quick questions'**
  String practiceQuickSub(int count);

  /// No description provided for @practiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved questions'**
  String get practiceSaved;

  /// No description provided for @practiceSavedSub.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String practiceSavedSub(int count);

  /// No description provided for @practiceMistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistake bank'**
  String get practiceMistakes;

  /// No description provided for @practiceMistakesSub.
  ///
  /// In en, this message translates to:
  /// **'{count} to review'**
  String practiceMistakesSub(int count);

  /// No description provided for @practiceRandom.
  ///
  /// In en, this message translates to:
  /// **'Random practice'**
  String get practiceRandom;

  /// No description provided for @practiceRandomSub.
  ///
  /// In en, this message translates to:
  /// **'Mixed topics'**
  String get practiceRandomSub;

  /// No description provided for @practiceDifficult.
  ///
  /// In en, this message translates to:
  /// **'Difficult questions'**
  String get practiceDifficult;

  /// No description provided for @practiceDifficultSub.
  ///
  /// In en, this message translates to:
  /// **'Most missed questions'**
  String get practiceDifficultSub;

  /// No description provided for @practiceAllTopics.
  ///
  /// In en, this message translates to:
  /// **'All topics'**
  String get practiceAllTopics;

  /// No description provided for @topicQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String topicQuestionCount(int count);

  /// No description provided for @topicAccuracy.
  ///
  /// In en, this message translates to:
  /// **'{percent}% correct'**
  String topicAccuracy(int percent);

  /// No description provided for @lockedPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get lockedPremium;

  /// No description provided for @lockedWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get lockedWatchAd;

  /// No description provided for @adUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock for 1 hour'**
  String get adUnlockTitle;

  /// No description provided for @adUnlockBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short video to unlock {title} for 1 hour.'**
  String adUnlockBody(String title);

  /// No description provided for @adUnlockWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get adUnlockWatch;

  /// No description provided for @adUnlockBusy.
  ///
  /// In en, this message translates to:
  /// **'Loading ad…'**
  String get adUnlockBusy;

  /// No description provided for @adUnlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Ad unavailable. Try again in a moment.'**
  String get adUnlockFailed;

  /// No description provided for @adUnlockHint.
  ///
  /// In en, this message translates to:
  /// **'Watch a short video to unlock.'**
  String get adUnlockHint;

  /// No description provided for @adUnlockDuration.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{Unlocks for 1 hour} other{Unlocks for {hours} hours}}'**
  String adUnlockDuration(int hours);

  /// No description provided for @settingsAdChoices.
  ///
  /// In en, this message translates to:
  /// **'Ad choices'**
  String get settingsAdChoices;

  /// No description provided for @settingsAdChoicesSub.
  ///
  /// In en, this message translates to:
  /// **'Manage how ads use your data'**
  String get settingsAdChoicesSub;

  /// No description provided for @emptyTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'No topics yet'**
  String get emptyTopicsTitle;

  /// No description provided for @emptyTopicsBody.
  ///
  /// In en, this message translates to:
  /// **'Study content will appear here once it is loaded.'**
  String get emptyTopicsBody;

  /// No description provided for @emptyMistakesTitle.
  ///
  /// In en, this message translates to:
  /// **'No mistakes yet'**
  String get emptyMistakesTitle;

  /// No description provided for @emptyMistakesBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t answered anything incorrectly. Keep going.'**
  String get emptyMistakesBody;

  /// No description provided for @emptySavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get emptySavedTitle;

  /// No description provided for @emptySavedBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on a question to keep it here.'**
  String get emptySavedBody;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different word or clear your filters.'**
  String get emptySearchBody;

  /// No description provided for @emptyStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'No statistics yet'**
  String get emptyStatsTitle;

  /// No description provided for @emptyStatsBody.
  ///
  /// In en, this message translates to:
  /// **'Complete your first practice session to see your progress.'**
  String get emptyStatsBody;

  /// No description provided for @emptyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get emptyHistoryTitle;

  /// No description provided for @emptyHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Your completed sessions will be listed here.'**
  String get emptyHistoryBody;

  /// No description provided for @emptyMockTitle.
  ///
  /// In en, this message translates to:
  /// **'No mock exams yet'**
  String get emptyMockTitle;

  /// No description provided for @emptyMockBody.
  ///
  /// In en, this message translates to:
  /// **'Take your first mock exam to see your score.'**
  String get emptyMockBody;

  /// No description provided for @resultTitleDaily.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge complete'**
  String get resultTitleDaily;

  /// No description provided for @resultTitlePractice.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get resultTitlePractice;

  /// No description provided for @resultTitleVocab.
  ///
  /// In en, this message translates to:
  /// **'Words practised'**
  String get resultTitleVocab;

  /// No description provided for @resultAccuracy.
  ///
  /// In en, this message translates to:
  /// **'{percent}% accuracy'**
  String resultAccuracy(int percent);

  /// No description provided for @resultCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get resultCorrect;

  /// No description provided for @resultIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get resultIncorrect;

  /// No description provided for @resultUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get resultUnanswered;

  /// No description provided for @resultSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get resultSkipped;

  /// No description provided for @resultScoreOf.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total}'**
  String resultScoreOf(int correct, int total);

  /// No description provided for @resultWeakest.
  ///
  /// In en, this message translates to:
  /// **'Focus next on {topic}'**
  String resultWeakest(String topic);

  /// No description provided for @resultPracticeTopic.
  ///
  /// In en, this message translates to:
  /// **'Practice this topic'**
  String get resultPracticeTopic;

  /// No description provided for @resultWordsPracticed.
  ///
  /// In en, this message translates to:
  /// **'{count} words practiced'**
  String resultWordsPracticed(int count);

  /// No description provided for @resultComeBackTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow to continue your streak.'**
  String get resultComeBackTomorrow;

  /// No description provided for @congrats1.
  ///
  /// In en, this message translates to:
  /// **'Well done'**
  String get congrats1;

  /// No description provided for @congrats2.
  ///
  /// In en, this message translates to:
  /// **'Great work'**
  String get congrats2;

  /// No description provided for @congrats3.
  ///
  /// In en, this message translates to:
  /// **'You\'re improving'**
  String get congrats3;

  /// No description provided for @congrats4.
  ///
  /// In en, this message translates to:
  /// **'Strong session'**
  String get congrats4;

  /// No description provided for @congrats5.
  ///
  /// In en, this message translates to:
  /// **'Another step closer'**
  String get congrats5;

  /// No description provided for @congrats6.
  ///
  /// In en, this message translates to:
  /// **'Keep it going'**
  String get congrats6;

  /// No description provided for @mockHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock tests'**
  String get mockHubTitle;

  /// No description provided for @mockFreeLabel.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get mockFreeLabel;

  /// No description provided for @mockBestScore.
  ///
  /// In en, this message translates to:
  /// **'Best score'**
  String get mockBestScore;

  /// No description provided for @mockAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get mockAverageScore;

  /// No description provided for @mockCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get mockCompletedCount;

  /// No description provided for @mockIntroQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String mockIntroQuestions(int count);

  /// No description provided for @mockIntroDuration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String mockIntroDuration(int minutes);

  /// No description provided for @mockIntroRule1.
  ///
  /// In en, this message translates to:
  /// **'Continuous timer once started.'**
  String get mockIntroRule1;

  /// No description provided for @mockIntroRule2.
  ///
  /// In en, this message translates to:
  /// **'Move freely between questions.'**
  String get mockIntroRule2;

  /// No description provided for @mockIntroRule3.
  ///
  /// In en, this message translates to:
  /// **'Explanations shown after submit.'**
  String get mockIntroRule3;

  /// No description provided for @mockStart.
  ///
  /// In en, this message translates to:
  /// **'Start mock exam'**
  String get mockStart;

  /// No description provided for @mockSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit your exam?'**
  String get mockSubmitTitle;

  /// No description provided for @mockSubmitBody.
  ///
  /// In en, this message translates to:
  /// **'{answered} answered, {unanswered} unanswered.'**
  String mockSubmitBody(int answered, int unanswered);

  /// No description provided for @mockTimeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get mockTimeRemaining;

  /// No description provided for @mockTimeUsed.
  ///
  /// In en, this message translates to:
  /// **'Time used'**
  String get mockTimeUsed;

  /// No description provided for @resultTitleMock.
  ///
  /// In en, this message translates to:
  /// **'Mock test complete'**
  String get resultTitleMock;

  /// No description provided for @guideArticleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 article} other{{count} articles}}'**
  String guideArticleCount(int count);

  /// No description provided for @guideReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get guideReadMore;

  /// No description provided for @sourcesIntro.
  ///
  /// In en, this message translates to:
  /// **'Practice content in this app is based on publicly available material. Tap a source to open the official website.'**
  String get sourcesIntro;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupExportBody.
  ///
  /// In en, this message translates to:
  /// **'Create a file containing your study progress. Keep it somewhere safe.'**
  String get backupExportBody;

  /// No description provided for @backupImportBody.
  ///
  /// In en, this message translates to:
  /// **'Restore progress from a file you exported earlier. This replaces your current progress.'**
  String get backupImportBody;

  /// No description provided for @wordListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No words here yet'**
  String get wordListEmptyTitle;

  /// No description provided for @wordListEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Words you practice will appear here.'**
  String get wordListEmptyBody;

  /// No description provided for @mockQuestionGrid.
  ///
  /// In en, this message translates to:
  /// **'All questions'**
  String get mockQuestionGrid;

  /// No description provided for @mockLastScore.
  ///
  /// In en, this message translates to:
  /// **'Last score {percent}%'**
  String mockLastScore(int percent);

  /// No description provided for @examSimulator.
  ///
  /// In en, this message translates to:
  /// **'Timed practice simulator'**
  String get examSimulator;

  /// No description provided for @examSimulatorSub.
  ///
  /// In en, this message translates to:
  /// **'Timed conditions, no hints'**
  String get examSimulatorSub;

  /// No description provided for @examDayMode.
  ///
  /// In en, this message translates to:
  /// **'Focus mode'**
  String get examDayMode;

  /// No description provided for @examDayModeSub.
  ///
  /// In en, this message translates to:
  /// **'Focused review and a full mock'**
  String get examDayModeSub;

  /// No description provided for @examDayChecklist.
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get examDayChecklist;

  /// No description provided for @strongTopics.
  ///
  /// In en, this message translates to:
  /// **'Your strongest topics'**
  String get strongTopics;

  /// No description provided for @weakTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics to review'**
  String get weakTopics;

  /// No description provided for @readinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Readiness'**
  String get readinessTitle;

  /// No description provided for @readinessStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong preparation'**
  String get readinessStrong;

  /// No description provided for @readinessKeepPracticing.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing'**
  String get readinessKeepPracticing;

  /// No description provided for @readinessMorePractice.
  ///
  /// In en, this message translates to:
  /// **'More preparation recommended'**
  String get readinessMorePractice;

  /// No description provided for @readinessDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Practice estimate only.'**
  String get readinessDisclaimer;

  /// No description provided for @skillsModuleTitle.
  ///
  /// In en, this message translates to:
  /// **'IELTS Skills'**
  String get skillsModuleTitle;

  /// No description provided for @skillsTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s skills'**
  String get skillsTodayTitle;

  /// No description provided for @skillsWordsOf.
  ///
  /// In en, this message translates to:
  /// **'{learned} of {total} words'**
  String skillsWordsOf(int learned, int total);

  /// No description provided for @skillsMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get skillsMastered;

  /// No description provided for @skillsLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get skillsLearning;

  /// No description provided for @skillsCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get skillsCategories;

  /// No description provided for @modeFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get modeFlashcards;

  /// No description provided for @modeFlashcardsSub.
  ///
  /// In en, this message translates to:
  /// **'Reveal and rate yourself'**
  String get modeFlashcardsSub;

  /// No description provided for @modeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary quiz'**
  String get modeQuiz;

  /// No description provided for @modeQuizSub.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice, both directions'**
  String get modeQuizSub;

  /// No description provided for @modeListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get modeListening;

  /// No description provided for @modeListeningSub.
  ///
  /// In en, this message translates to:
  /// **'Hear it, then choose'**
  String get modeListeningSub;

  /// No description provided for @modeSpelling.
  ///
  /// In en, this message translates to:
  /// **'Spelling'**
  String get modeSpelling;

  /// No description provided for @modeSpellingSub.
  ///
  /// In en, this message translates to:
  /// **'Type what you hear'**
  String get modeSpellingSub;

  /// No description provided for @modePhrases.
  ///
  /// In en, this message translates to:
  /// **'Phrases'**
  String get modePhrases;

  /// No description provided for @modePhrasesSub.
  ///
  /// In en, this message translates to:
  /// **'High-scoring IELTS speaking & writing phrases'**
  String get modePhrasesSub;

  /// No description provided for @modeMyWords.
  ///
  /// In en, this message translates to:
  /// **'My words'**
  String get modeMyWords;

  /// No description provided for @modeDifficult.
  ///
  /// In en, this message translates to:
  /// **'Words to review'**
  String get modeDifficult;

  /// No description provided for @modeSmartReview.
  ///
  /// In en, this message translates to:
  /// **'Smart review'**
  String get modeSmartReview;

  /// No description provided for @modeSmartReviewSub.
  ///
  /// In en, this message translates to:
  /// **'Due words first'**
  String get modeSmartReviewSub;

  /// No description provided for @wordPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get wordPronunciation;

  /// No description provided for @wordExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get wordExample;

  /// No description provided for @wordListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get wordListen;

  /// No description provided for @wordSave.
  ///
  /// In en, this message translates to:
  /// **'Save word'**
  String get wordSave;

  /// No description provided for @wordSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get wordSaved;

  /// No description provided for @wordMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get wordMastery;

  /// No description provided for @wordPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice this word'**
  String get wordPractice;

  /// No description provided for @masteryUnseen.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get masteryUnseen;

  /// No description provided for @masteryLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get masteryLearning;

  /// No description provided for @masteryFamiliar.
  ///
  /// In en, this message translates to:
  /// **'Familiar'**
  String get masteryFamiliar;

  /// No description provided for @masteryStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get masteryStrong;

  /// No description provided for @masteryMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get masteryMastered;

  /// No description provided for @flashcardShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get flashcardShowAnswer;

  /// No description provided for @flashcardKnow.
  ///
  /// In en, this message translates to:
  /// **'I know this'**
  String get flashcardKnow;

  /// No description provided for @flashcardDontKnow.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get flashcardDontKnow;

  /// No description provided for @flashcardDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get flashcardDirection;

  /// No description provided for @quizPrompt.
  ///
  /// In en, this message translates to:
  /// **'What does \"{word}\" mean?'**
  String quizPrompt(String word);

  /// No description provided for @quizPromptReverse.
  ///
  /// In en, this message translates to:
  /// **'Which English word matches \"{word}\"?'**
  String quizPromptReverse(String word);

  /// No description provided for @listeningPrompt.
  ///
  /// In en, this message translates to:
  /// **'What did you hear?'**
  String get listeningPrompt;

  /// No description provided for @listeningReplay.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get listeningReplay;

  /// No description provided for @spellingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type what you hear'**
  String get spellingPrompt;

  /// No description provided for @spellingCorrectIs.
  ///
  /// In en, this message translates to:
  /// **'Correct spelling: {word}'**
  String spellingCorrectIs(String word);

  /// No description provided for @spellingCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get spellingCheck;

  /// No description provided for @pronunciationCaveat.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation hints are approximate. Audio is the best guide.'**
  String get pronunciationCaveat;

  /// No description provided for @searchSkillsHint.
  ///
  /// In en, this message translates to:
  /// **'Search English or Nepali'**
  String get searchSkillsHint;

  /// No description provided for @searchQuestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search questions'**
  String get searchQuestionsHint;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statsTitle;

  /// No description provided for @statsOverallAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Overall accuracy'**
  String get statsOverallAccuracy;

  /// No description provided for @statsQuestionsAnswered.
  ///
  /// In en, this message translates to:
  /// **'Questions answered'**
  String get statsQuestionsAnswered;

  /// No description provided for @statsMockExams.
  ///
  /// In en, this message translates to:
  /// **'Mock tests'**
  String get statsMockExams;

  /// No description provided for @statsBestScore.
  ///
  /// In en, this message translates to:
  /// **'Best score'**
  String get statsBestScore;

  /// No description provided for @statsAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average score'**
  String get statsAverageScore;

  /// No description provided for @statsStudyDays.
  ///
  /// In en, this message translates to:
  /// **'Study days'**
  String get statsStudyDays;

  /// No description provided for @statsCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get statsCurrentStreak;

  /// No description provided for @statsLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get statsLongestStreak;

  /// No description provided for @statsTopicPerformance.
  ///
  /// In en, this message translates to:
  /// **'Topic performance'**
  String get statsTopicPerformance;

  /// No description provided for @statsFocusTopics.
  ///
  /// In en, this message translates to:
  /// **'Focus on these topics'**
  String get statsFocusTopics;

  /// No description provided for @statsVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Skills & vocab progress'**
  String get statsVocabulary;

  /// No description provided for @statsVocabDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary progress'**
  String get statsVocabDetailTitle;

  /// No description provided for @statsVocabLearned.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get statsVocabLearned;

  /// No description provided for @statsVocabMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get statsVocabMastered;

  /// No description provided for @statsVocabLearning.
  ///
  /// In en, this message translates to:
  /// **'Still learning'**
  String get statsVocabLearning;

  /// No description provided for @statsVocabAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Flashcard accuracy'**
  String get statsVocabAccuracy;

  /// No description provided for @statsVocabFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus on {category} vocabulary'**
  String statsVocabFocus(String category);

  /// No description provided for @statsVocabCategories.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get statsVocabCategories;

  /// No description provided for @statsAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get statsAchievements;

  /// No description provided for @statsHistory.
  ///
  /// In en, this message translates to:
  /// **'Session history'**
  String get statsHistory;

  /// No description provided for @statsAdvancedLocked.
  ///
  /// In en, this message translates to:
  /// **'Advanced statistics are part of Premium'**
  String get statsAdvancedLocked;

  /// No description provided for @weeklySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weeklySummaryTitle;

  /// No description provided for @monthlySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get monthlySummaryTitle;

  /// No description provided for @summaryQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get summaryQuestions;

  /// No description provided for @summaryStudyDays.
  ///
  /// In en, this message translates to:
  /// **'Study days'**
  String get summaryStudyDays;

  /// No description provided for @summaryImprovement.
  ///
  /// In en, this message translates to:
  /// **'Accuracy improved by {percent}%'**
  String summaryImprovement(int percent);

  /// No description provided for @summaryDecline.
  ///
  /// In en, this message translates to:
  /// **'Accuracy is {percent}% lower than last period'**
  String summaryDecline(int percent);

  /// No description provided for @summarySteady.
  ///
  /// In en, this message translates to:
  /// **'Your accuracy is holding steady.'**
  String get summarySteady;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementFirstPractice.
  ///
  /// In en, this message translates to:
  /// **'First practice'**
  String get achievementFirstPractice;

  /// No description provided for @achievementFirstPracticeDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete your first practice session'**
  String get achievementFirstPracticeDesc;

  /// No description provided for @achievement100Questions.
  ///
  /// In en, this message translates to:
  /// **'100 questions'**
  String get achievement100Questions;

  /// No description provided for @achievement100QuestionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Answer 100 questions'**
  String get achievement100QuestionsDesc;

  /// No description provided for @achievement500Questions.
  ///
  /// In en, this message translates to:
  /// **'500 questions'**
  String get achievement500Questions;

  /// No description provided for @achievement500QuestionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Answer 500 questions'**
  String get achievement500QuestionsDesc;

  /// No description provided for @achievementFirstMock.
  ///
  /// In en, this message translates to:
  /// **'First mock exam'**
  String get achievementFirstMock;

  /// No description provided for @achievementFirstMockDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete a full mock exam'**
  String get achievementFirstMockDesc;

  /// No description provided for @achievementPerfectScore.
  ///
  /// In en, this message translates to:
  /// **'Perfect score'**
  String get achievementPerfectScore;

  /// No description provided for @achievementPerfectScoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Finish a session with 100%'**
  String get achievementPerfectScoreDesc;

  /// No description provided for @achievementStreak7.
  ///
  /// In en, this message translates to:
  /// **'7 day streak'**
  String get achievementStreak7;

  /// No description provided for @achievementStreak7Desc.
  ///
  /// In en, this message translates to:
  /// **'Practice seven days in a row'**
  String get achievementStreak7Desc;

  /// No description provided for @achievementStreak30.
  ///
  /// In en, this message translates to:
  /// **'30 day streak'**
  String get achievementStreak30;

  /// No description provided for @achievementStreak30Desc.
  ///
  /// In en, this message translates to:
  /// **'Practice thirty days in a row'**
  String get achievementStreak30Desc;

  /// No description provided for @achievementTopicMaster.
  ///
  /// In en, this message translates to:
  /// **'Topic master'**
  String get achievementTopicMaster;

  /// No description provided for @achievementTopicMasterDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach 90% in any topic'**
  String get achievementTopicMasterDesc;

  /// No description provided for @achievementExamReady.
  ///
  /// In en, this message translates to:
  /// **'Exam ready'**
  String get achievementExamReady;

  /// No description provided for @achievementExamReadyDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach the readiness threshold'**
  String get achievementExamReadyDesc;

  /// No description provided for @achievementLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get achievementLocked;

  /// No description provided for @countdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Your IELTS exam goal'**
  String get countdownTitle;

  /// No description provided for @countdownDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'days until your goal'**
  String get countdownDaysLabel;

  /// No description provided for @countdownUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'The official date is not confirmed yet.'**
  String get countdownUnconfirmed;

  /// No description provided for @countdownSetTarget.
  ///
  /// In en, this message translates to:
  /// **'Set your target date'**
  String get countdownSetTarget;

  /// No description provided for @countdownTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Your target date'**
  String get countdownTargetLabel;

  /// No description provided for @planRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Your target needs about {count} questions per day'**
  String planRecommendation(int count);

  /// No description provided for @planQuestionsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} questions remaining'**
  String planQuestionsRemaining(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsPreparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get settingsPreparation;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsSoundFeedback.
  ///
  /// In en, this message translates to:
  /// **'Sound & feedback'**
  String get settingsSoundFeedback;

  /// No description provided for @settingsPremiumSection.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get settingsPremiumSection;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsData;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsUiLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsUiLanguage;

  /// No description provided for @settingsQuestionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Explanation language'**
  String get settingsQuestionLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingsDailyGoal;

  /// No description provided for @dailyGoalQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count} questions per day'**
  String dailyGoalQuestions(int count);

  /// No description provided for @dailyGoalRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get dailyGoalRecommended;

  /// No description provided for @settingsTargetDate.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get settingsTargetDate;

  /// No description provided for @settingsTargetDateNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsTargetDateNone;

  /// No description provided for @settingsFastMode.
  ///
  /// In en, this message translates to:
  /// **'Fast mode'**
  String get settingsFastMode;

  /// No description provided for @settingsFastModeSub.
  ///
  /// In en, this message translates to:
  /// **'Shorter feedback between questions'**
  String get settingsFastModeSub;

  /// No description provided for @settingsBilingual.
  ///
  /// In en, this message translates to:
  /// **'Show Nepali and English together'**
  String get settingsBilingual;

  /// No description provided for @settingsNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsNotificationTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingsNotificationTime;

  /// No description provided for @settingsFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get settingsFrequency;

  /// No description provided for @frequencyDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get frequencyDaily;

  /// No description provided for @frequencyWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get frequencyWeekdays;

  /// No description provided for @frequencyCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get frequencyCustom;

  /// No description provided for @frequencyOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get frequencyOff;

  /// No description provided for @settingsSounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get settingsSounds;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get settingsHaptics;

  /// No description provided for @settingsAutoplayAudio.
  ///
  /// In en, this message translates to:
  /// **'Autoplay question audio'**
  String get settingsAutoplayAudio;

  /// No description provided for @settingsPremiumStatusFree.
  ///
  /// In en, this message translates to:
  /// **'Free version'**
  String get settingsPremiumStatusFree;

  /// No description provided for @settingsPremiumStatusPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium — lifetime'**
  String get settingsPremiumStatusPremium;

  /// No description provided for @settingsRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get settingsRestore;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export progress'**
  String get settingsExport;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import progress'**
  String get settingsImport;

  /// No description provided for @settingsExportNote.
  ///
  /// In en, this message translates to:
  /// **'Your progress stays on this device and contains no personal data.'**
  String get settingsExportNote;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get settingsReset;

  /// No description provided for @settingsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset all progress?'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your local study progress. Study content is not affected.'**
  String get settingsResetBody;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About this app'**
  String get settingsAbout;

  /// No description provided for @settingsSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get settingsSources;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsTerms;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsAppVersion;

  /// No description provided for @settingsContentVersion.
  ///
  /// In en, this message translates to:
  /// **'Content version'**
  String get settingsContentVersion;

  /// No description provided for @paywallTitleBrowse.
  ///
  /// In en, this message translates to:
  /// **'Unlock your full preparation'**
  String get paywallTitleBrowse;

  /// No description provided for @paywallTitleLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve completed your free preparation'**
  String get paywallTitleLimit;

  /// No description provided for @paywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Continue with everything unlocked.'**
  String get paywallSubtitle;

  /// No description provided for @benefitQuestions.
  ///
  /// In en, this message translates to:
  /// **'1,000+ practice questions'**
  String get benefitQuestions;

  /// No description provided for @benefitMocks.
  ///
  /// In en, this message translates to:
  /// **'Unlimited mock tests'**
  String get benefitMocks;

  /// No description provided for @benefitTopics.
  ///
  /// In en, this message translates to:
  /// **'Every topic'**
  String get benefitTopics;

  /// No description provided for @benefitSkills.
  ///
  /// In en, this message translates to:
  /// **'Full IELTS Skills & Vocab'**
  String get benefitSkills;

  /// No description provided for @benefitStats.
  ///
  /// In en, this message translates to:
  /// **'Advanced statistics'**
  String get benefitStats;

  /// No description provided for @benefitSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart practice'**
  String get benefitSmart;

  /// No description provided for @benefitSimulator.
  ///
  /// In en, this message translates to:
  /// **'Timed simulator'**
  String get benefitSimulator;

  /// No description provided for @benefitNoAds.
  ///
  /// In en, this message translates to:
  /// **'No advertisements'**
  String get benefitNoAds;

  /// No description provided for @benefitUpdates.
  ///
  /// In en, this message translates to:
  /// **'Future content updates'**
  String get benefitUpdates;

  /// No description provided for @paywallPriceNote.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase · Lifetime access'**
  String get paywallPriceNote;

  /// No description provided for @paywallUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock for {price}'**
  String paywallUnlock(String price);

  /// No description provided for @paywallMaybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get paywallMaybeLater;

  /// No description provided for @paywallRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get paywallRestore;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t complete. You have not been charged.'**
  String get purchaseFailed;

  /// No description provided for @purchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Premium unlocked. Thank you.'**
  String get purchaseSuccess;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumBadge;

  /// No description provided for @studyGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Study guide'**
  String get studyGuideTitle;

  /// No description provided for @studyGuideNote.
  ///
  /// In en, this message translates to:
  /// **'Key exam notes & tips'**
  String get studyGuideNote;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutIndependent.
  ///
  /// In en, this message translates to:
  /// **'This application is an independent IELTS preparation tool with English and Nepali explanations. It is not affiliated with British Council, IDP, or Cambridge English.'**
  String get aboutIndependent;

  /// No description provided for @aboutContentKinds.
  ///
  /// In en, this message translates to:
  /// **'Questions are independent practice material for IELTS Academic and General Training. They are not official exam papers.'**
  String get aboutContentKinds;

  /// No description provided for @aboutReadiness.
  ///
  /// In en, this message translates to:
  /// **'The readiness indicator is generated by this app from your practice history. It is not an official prediction of passing.'**
  String get aboutReadiness;

  /// No description provided for @disclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Independent practice material'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'IELTS Learning 2027 is an independent exam-preparation app. Practice questions are educational material, not official IELTS papers from British Council, IDP, or Cambridge English. Always verify official test rules at ielts.org.'**
  String get disclaimerBody;

  /// No description provided for @disclaimerBanner.
  ///
  /// In en, this message translates to:
  /// **'Independent IELTS Academic & GT prep app with English & Nepali support.'**
  String get disclaimerBanner;

  /// No description provided for @disclaimerContinue.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get disclaimerContinue;

  /// No description provided for @settingsEarlyAccess.
  ///
  /// In en, this message translates to:
  /// **'Full access · early access'**
  String get settingsEarlyAccess;

  /// No description provided for @settingsEarlyAccessSub.
  ///
  /// In en, this message translates to:
  /// **'All features unlocked during the free early-access launch.'**
  String get settingsEarlyAccessSub;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// No description provided for @errorContentLoad.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the study content.'**
  String get errorContentLoad;

  /// No description provided for @offlineNotice.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Everything except ads still works.'**
  String get offlineNotice;

  /// No description provided for @audioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Audio isn\'t available for this item.'**
  String get audioUnavailable;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak areas'**
  String get filterWeak;

  /// No description provided for @filterUnseen.
  ///
  /// In en, this message translates to:
  /// **'Not seen yet'**
  String get filterUnseen;

  /// No description provided for @filterBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get filterBookmarked;

  /// No description provided for @filterIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Previously wrong'**
  String get filterIncorrect;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyVeryHard.
  ///
  /// In en, this message translates to:
  /// **'Very hard'**
  String get difficultyVeryHard;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Study reminders'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders to practise IELTS'**
  String get notificationChannelDescription;

  /// No description provided for @notificationDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to practise'**
  String get notificationDailyTitle;

  /// No description provided for @notificationDailyBody.
  ///
  /// In en, this message translates to:
  /// **'A few questions today keeps you on track.'**
  String get notificationDailyBody;

  /// No description provided for @notificationPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notificationPermissionDeniedTitle;

  /// No description provided for @notificationPermissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications in your device Settings to receive study reminders.'**
  String get notificationPermissionDeniedBody;

  /// No description provided for @settingsStudyDays.
  ///
  /// In en, this message translates to:
  /// **'Study days'**
  String get settingsStudyDays;

  /// No description provided for @sessionEmptyDeckTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to practise yet'**
  String get sessionEmptyDeckTitle;

  /// No description provided for @sessionEmptyDeckBody.
  ///
  /// In en, this message translates to:
  /// **'Answer more questions or try a different practice mode.'**
  String get sessionEmptyDeckBody;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'This app stores your study progress locally on your device. No account is required. We do not sell your data. Optional study reminders use local notifications on your device. We do not collect analytics. Speaking practice uses your device\'s speech recognition (Google or Apple) to turn your voice into text.\n\nThe free version shows Google AdMob ads (banners, occasional full-screen ads, and optional rewarded videos to unlock practice mocks). Ad partners may process device and advertising identifiers under their policies. Purchasing premium (when available) removes ads.\n\nFull privacy policy: https://kripas1369.github.io/ielts-learning-2027-legal/privacy.html\nContact: kripask50@gmail.com'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsTermsBody.
  ///
  /// In en, this message translates to:
  /// **'This is an independent study tool. It is not affiliated with or endorsed by IELTS, the British Council, IDP, or Cambridge University Press & Assessment. Content is for practice only and does not guarantee any exam result.\n\nFull terms: https://kripas1369.github.io/ielts-learning-2027-legal/terms.html\nContact: kripask50@gmail.com'**
  String get settingsTermsBody;

  /// No description provided for @artTitle.
  ///
  /// In en, this message translates to:
  /// **'Der, die, das'**
  String get artTitle;

  /// No description provided for @artModePractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get artModePractice;

  /// No description provided for @artModeTimed.
  ///
  /// In en, this message translates to:
  /// **'Timed (60 s)'**
  String get artModeTimed;

  /// No description provided for @artModeWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak words'**
  String get artModeWeak;

  /// No description provided for @artModeSub.
  ///
  /// In en, this message translates to:
  /// **'Choose the article for each noun'**
  String get artModeSub;

  /// No description provided for @artPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which article?'**
  String get artPrompt;

  /// No description provided for @artCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get artCorrect;

  /// No description provided for @artWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. It is {article}.'**
  String artWrong(String article);

  /// No description provided for @artNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get artNext;

  /// No description provided for @artScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {answered} correct'**
  String artScore(int correct, int answered);

  /// No description provided for @artStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak: {count}'**
  String artStreak(int count);

  /// No description provided for @artTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s left'**
  String artTimeLeft(int seconds);

  /// No description provided for @artFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Round complete'**
  String get artFinishTitle;

  /// No description provided for @artTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get artTimeUp;

  /// No description provided for @artBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak: {count}'**
  String artBestStreak(int count);

  /// No description provided for @artNothingToDrill.
  ///
  /// In en, this message translates to:
  /// **'No nouns to drill yet. Answer more vocabulary first.'**
  String get artNothingToDrill;

  /// No description provided for @artDrillAgain.
  ///
  /// In en, this message translates to:
  /// **'Drill again'**
  String get artDrillAgain;

  /// No description provided for @artStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get artStart;

  /// No description provided for @courseTitle.
  ///
  /// In en, this message translates to:
  /// **'IELTS Band courses'**
  String get courseTitle;

  /// No description provided for @courseSub.
  ///
  /// In en, this message translates to:
  /// **'Units open in order. Pass each unit to unlock the next; each level opens when the one before is complete.'**
  String get courseSub;

  /// No description provided for @courseUnitOf.
  ///
  /// In en, this message translates to:
  /// **'Unit {number}'**
  String courseUnitOf(int number);

  /// No description provided for @courseLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Pass the previous unit first'**
  String get courseLockedHint;

  /// No description provided for @courseNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get courseNotStarted;

  /// No description provided for @courseBest.
  ///
  /// In en, this message translates to:
  /// **'Best {percent}%'**
  String courseBest(int percent);

  /// No description provided for @coursePassedBadge.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get coursePassedBadge;

  /// No description provided for @courseLearn.
  ///
  /// In en, this message translates to:
  /// **'You will learn'**
  String get courseLearn;

  /// No description provided for @courseGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get courseGrammar;

  /// No description provided for @courseExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises ({count})'**
  String courseExercises(int count);

  /// No description provided for @courseStartExercises.
  ///
  /// In en, this message translates to:
  /// **'Start exercises'**
  String get courseStartExercises;

  /// No description provided for @courseQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String courseQuestionOf(int current, int total);

  /// No description provided for @courseResultPassed.
  ///
  /// In en, this message translates to:
  /// **'Unit passed!'**
  String get courseResultPassed;

  /// No description provided for @courseResultFailed.
  ///
  /// In en, this message translates to:
  /// **'Not yet. You need {pass}% to pass.'**
  String courseResultFailed(int pass);

  /// No description provided for @courseScore.
  ///
  /// In en, this message translates to:
  /// **'You scored {percent}%'**
  String courseScore(int percent);

  /// No description provided for @courseRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get courseRetry;

  /// No description provided for @courseNextUnit.
  ///
  /// In en, this message translates to:
  /// **'Next unit'**
  String get courseNextUnit;

  /// No description provided for @courseBackToCourse.
  ///
  /// In en, this message translates to:
  /// **'Back to course'**
  String get courseBackToCourse;

  /// No description provided for @courseBuilderLink.
  ///
  /// In en, this message translates to:
  /// **'Practise word order'**
  String get courseBuilderLink;

  /// No description provided for @courseExplain.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get courseExplain;

  /// No description provided for @sbTitle.
  ///
  /// In en, this message translates to:
  /// **'Sentence builder'**
  String get sbTitle;

  /// No description provided for @sbInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap the words in the correct order.'**
  String get sbInstruction;

  /// No description provided for @sbMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get sbMeaning;

  /// No description provided for @sbCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get sbCheck;

  /// No description provided for @sbClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get sbClear;

  /// No description provided for @sbNext.
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get sbNext;

  /// No description provided for @sbCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct word order!'**
  String get sbCorrect;

  /// No description provided for @sbWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. The correct order is shown above.'**
  String get sbWrong;

  /// No description provided for @sbRoundScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String sbRoundScore(int correct, int total);

  /// No description provided for @sbDone.
  ///
  /// In en, this message translates to:
  /// **'Round complete'**
  String get sbDone;

  /// No description provided for @sbEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sentences yet.'**
  String get sbEmpty;

  /// No description provided for @sbPracticeAgain.
  ///
  /// In en, this message translates to:
  /// **'Practise again'**
  String get sbPracticeAgain;

  /// No description provided for @hubCourses.
  ///
  /// In en, this message translates to:
  /// **'IELTS Band courses'**
  String get hubCourses;

  /// No description provided for @hubCoursesSub.
  ///
  /// In en, this message translates to:
  /// **'Twelve units with grammar and exercises'**
  String get hubCoursesSub;

  /// No description provided for @hubArticles.
  ///
  /// In en, this message translates to:
  /// **'Der, die, das trainer'**
  String get hubArticles;

  /// No description provided for @hubArticlesSub.
  ///
  /// In en, this message translates to:
  /// **'Learn each noun\'s gender'**
  String get hubArticlesSub;

  /// No description provided for @hubBuilder.
  ///
  /// In en, this message translates to:
  /// **'Sentence builder'**
  String get hubBuilder;

  /// No description provided for @hubBuilderSub.
  ///
  /// In en, this message translates to:
  /// **'Put the words in the right order'**
  String get hubBuilderSub;

  /// No description provided for @courseEmpty.
  ///
  /// In en, this message translates to:
  /// **'No course content yet.'**
  String get courseEmpty;

  /// No description provided for @courseSeeResult.
  ///
  /// In en, this message translates to:
  /// **'See result'**
  String get courseSeeResult;

  /// No description provided for @hubListening.
  ///
  /// In en, this message translates to:
  /// **'Listening lab'**
  String get hubListening;

  /// No description provided for @hubListeningSub.
  ///
  /// In en, this message translates to:
  /// **'Dialogues at normal and slow speed, with quizzes'**
  String get hubListeningSub;

  /// No description provided for @listenTitle.
  ///
  /// In en, this message translates to:
  /// **'Listening lab'**
  String get listenTitle;

  /// No description provided for @listenSub.
  ///
  /// In en, this message translates to:
  /// **'IELTS Listening Parts 1–4 dialogues and talks. Play each line at normal or slow speed, then check your comprehension.'**
  String get listenSub;

  /// No description provided for @listenEmpty.
  ///
  /// In en, this message translates to:
  /// **'No listening scenarios yet.'**
  String get listenEmpty;

  /// No description provided for @listenListenTitle.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenListenTitle;

  /// No description provided for @listenLineNormal.
  ///
  /// In en, this message translates to:
  /// **'Play line'**
  String get listenLineNormal;

  /// No description provided for @listenLineSlow.
  ///
  /// In en, this message translates to:
  /// **'Play line slowly'**
  String get listenLineSlow;

  /// No description provided for @listenShowTranscript.
  ///
  /// In en, this message translates to:
  /// **'Show transcript'**
  String get listenShowTranscript;

  /// No description provided for @listenHideTranscript.
  ///
  /// In en, this message translates to:
  /// **'Hide transcript'**
  String get listenHideTranscript;

  /// No description provided for @listenQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Understanding'**
  String get listenQuestionTitle;

  /// No description provided for @listenBlankTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the missing word'**
  String get listenBlankTitle;

  /// No description provided for @listenCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get listenCorrect;

  /// No description provided for @listenWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get listenWrong;

  /// No description provided for @listenAnswerWas.
  ///
  /// In en, this message translates to:
  /// **'The answer was: {word}'**
  String listenAnswerWas(Object word);

  /// No description provided for @listenResult.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String listenResult(int correct, int total);

  /// No description provided for @listenTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get listenTryAgain;

  /// No description provided for @listenAllScenarios.
  ///
  /// In en, this message translates to:
  /// **'All scenarios'**
  String get listenAllScenarios;

  /// No description provided for @wordListenSlow.
  ///
  /// In en, this message translates to:
  /// **'Listen slowly'**
  String get wordListenSlow;

  /// No description provided for @hubWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing practice'**
  String get hubWriting;

  /// No description provided for @hubWritingSub.
  ///
  /// In en, this message translates to:
  /// **'Letters checked by rules: greeting, length, register'**
  String get hubWritingSub;

  /// No description provided for @hubSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking practice'**
  String get hubSpeaking;

  /// No description provided for @hubSpeakingSub.
  ///
  /// In en, this message translates to:
  /// **'Say a sentence aloud and see which words were heard'**
  String get hubSpeakingSub;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @todayLevel.
  ///
  /// In en, this message translates to:
  /// **'Your level: {level}'**
  String todayLevel(String level);

  /// No description provided for @todayRevisionDue.
  ///
  /// In en, this message translates to:
  /// **'Review {count} words today'**
  String todayRevisionDue(int count);

  /// No description provided for @todayRevisionNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing due for revision today.'**
  String get todayRevisionNone;

  /// No description provided for @todayStartRevision.
  ///
  /// In en, this message translates to:
  /// **'Start smart revision'**
  String get todayStartRevision;

  /// No description provided for @todayContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue: {title}'**
  String todayContinue(String title);

  /// No description provided for @todayAllUnitsDone.
  ///
  /// In en, this message translates to:
  /// **'Every unit is passed. Try a practice mock.'**
  String get todayAllUnitsDone;

  /// No description provided for @cefrProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Band course progress'**
  String get cefrProgressTitle;

  /// No description provided for @cefrHeadline.
  ///
  /// In en, this message translates to:
  /// **'You are working on {level}'**
  String cefrHeadline(String level);

  /// No description provided for @cefrAllDone.
  ///
  /// In en, this message translates to:
  /// **'All four course tiers complete'**
  String get cefrAllDone;

  /// No description provided for @cefrLevelRow.
  ///
  /// In en, this message translates to:
  /// **'{level}: {passed} of {total} units passed · {accuracy}% right'**
  String cefrLevelRow(String level, int passed, int total, int accuracy);

  /// No description provided for @cefrLevelRowNoAccuracy.
  ///
  /// In en, this message translates to:
  /// **'{level}: {passed} of {total} units passed'**
  String cefrLevelRowNoAccuracy(String level, int passed, int total);

  /// No description provided for @recoTitle.
  ///
  /// In en, this message translates to:
  /// **'Next steps'**
  String get recoTitle;

  /// No description provided for @recoReview.
  ///
  /// In en, this message translates to:
  /// **'Review {count} due words'**
  String recoReview(int count);

  /// No description provided for @recoPractice.
  ///
  /// In en, this message translates to:
  /// **'Practise {topic} ({accuracy}% right)'**
  String recoPractice(String topic, int accuracy);

  /// No description provided for @recoUnit.
  ///
  /// In en, this message translates to:
  /// **'Continue {unit}'**
  String recoUnit(String unit);

  /// No description provided for @recoWriting.
  ///
  /// In en, this message translates to:
  /// **'Write a short letter'**
  String get recoWriting;

  /// No description provided for @recoSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Practise speaking aloud'**
  String get recoSpeaking;

  /// No description provided for @courseLockedCourse.
  ///
  /// In en, this message translates to:
  /// **'Finish the previous course to unlock this one.'**
  String get courseLockedCourse;

  /// No description provided for @mockLevelSection.
  ///
  /// In en, this message translates to:
  /// **'{level} practice mocks'**
  String mockLevelSection(String level);

  /// No description provided for @writingTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing practice'**
  String get writingTitle;

  /// No description provided for @writingSub.
  ///
  /// In en, this message translates to:
  /// **'Write a short letter. Rules check the greeting, closing, length, topic words and register.'**
  String get writingSub;

  /// No description provided for @writingLevelSection.
  ///
  /// In en, this message translates to:
  /// **'{level} letters'**
  String writingLevelSection(String level);

  /// No description provided for @writingPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write your letter here…'**
  String get writingPlaceholder;

  /// No description provided for @writingCheck.
  ///
  /// In en, this message translates to:
  /// **'Check my letter'**
  String get writingCheck;

  /// No description provided for @writingShowModel.
  ///
  /// In en, this message translates to:
  /// **'Show model answer'**
  String get writingShowModel;

  /// No description provided for @writingHideModel.
  ///
  /// In en, this message translates to:
  /// **'Hide model answer'**
  String get writingHideModel;

  /// No description provided for @writingWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words (aim for {min}–{max})'**
  String writingWordCount(int count, int min, int max);

  /// No description provided for @writingPassed.
  ///
  /// In en, this message translates to:
  /// **'Your letter meets every rule.'**
  String get writingPassed;

  /// No description provided for @writingIssuesTitle.
  ///
  /// In en, this message translates to:
  /// **'To improve'**
  String get writingIssuesTitle;

  /// No description provided for @writingIssueGreeting.
  ///
  /// In en, this message translates to:
  /// **'Start with a greeting, for example: {options}'**
  String writingIssueGreeting(String options);

  /// No description provided for @writingIssueClosing.
  ///
  /// In en, this message translates to:
  /// **'End with a closing, for example: {options}'**
  String writingIssueClosing(String options);

  /// No description provided for @writingIssueShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least {count} words.'**
  String writingIssueShort(int count);

  /// No description provided for @writingIssueLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it to {count} words or fewer.'**
  String writingIssueLong(int count);

  /// No description provided for @writingIssueKeywords.
  ///
  /// In en, this message translates to:
  /// **'Use at least one of these words: {options}'**
  String writingIssueKeywords(String options);

  /// No description provided for @writingIssueConnector.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} linking word, for example: {options}'**
  String writingIssueConnector(int count, String options);

  /// No description provided for @writingIssueFormal.
  ///
  /// In en, this message translates to:
  /// **'Use the formal form (Sie / Ihnen), not du.'**
  String get writingIssueFormal;

  /// No description provided for @writingIssueInformal.
  ///
  /// In en, this message translates to:
  /// **'Use the informal form (du), not Sie.'**
  String get writingIssueInformal;

  /// No description provided for @writingModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Model answer'**
  String get writingModelTitle;

  /// No description provided for @speakingTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaking practice'**
  String get speakingTitle;

  /// No description provided for @speakingSub.
  ///
  /// In en, this message translates to:
  /// **'Listen, say the IELTS Speaking response aloud, then see which words were heard. Works offline when your device supports on-device English.'**
  String get speakingSub;

  /// No description provided for @speakingListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get speakingListen;

  /// No description provided for @speakingListenSlow.
  ///
  /// In en, this message translates to:
  /// **'Listen slowly'**
  String get speakingListenSlow;

  /// No description provided for @speakingStart.
  ///
  /// In en, this message translates to:
  /// **'Speak now'**
  String get speakingStart;

  /// No description provided for @speakingStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get speakingStop;

  /// No description provided for @speakingListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak your answer in English'**
  String get speakingListening;

  /// No description provided for @speakingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is not available here. Type what you said below instead.'**
  String get speakingUnavailable;

  /// No description provided for @speakingTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Or type what you said'**
  String get speakingTypeLabel;

  /// No description provided for @speakingCheckTyped.
  ///
  /// In en, this message translates to:
  /// **'Check typed text'**
  String get speakingCheckTyped;

  /// No description provided for @speakingResult.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the words were heard'**
  String speakingResult(int percent);

  /// No description provided for @speakingPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect. Every word was heard.'**
  String get speakingPerfect;

  /// No description provided for @speakingMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed: {words}'**
  String speakingMissed(String words);

  /// No description provided for @speakingExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra words heard: {words}'**
  String speakingExtra(String words);

  /// No description provided for @speakingHeard.
  ///
  /// In en, this message translates to:
  /// **'You said: {text}'**
  String speakingHeard(String text);

  /// No description provided for @speakingNext.
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get speakingNext;

  /// No description provided for @speakingNone.
  ///
  /// In en, this message translates to:
  /// **'No sentences available yet.'**
  String get speakingNone;

  /// No description provided for @writingFormalTag.
  ///
  /// In en, this message translates to:
  /// **'Formal · Sie'**
  String get writingFormalTag;

  /// No description provided for @writingInformalTag.
  ///
  /// In en, this message translates to:
  /// **'Informal · du'**
  String get writingInformalTag;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fi', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'fi':
      return AppL10nFi();
    case 'fr':
      return AppL10nFr();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
