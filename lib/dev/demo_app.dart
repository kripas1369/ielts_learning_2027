import 'package:flutter/material.dart';

import '../core/config/app_flags.dart';
import '../core/config/premium_access.dart';
import '../app.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/answer_option.dart';
import '../core/widgets/inputs.dart';
import '../core/widgets/indicators.dart';
import '../core/widgets/inset_list.dart';
import '../core/widgets/misc.dart';
import '../core/widgets/sheets.dart';
import '../features/countdown/presentation/screens/countdown_screen.dart';
import '../features/skills/presentation/screens/skills_dashboard_screen.dart';
import '../features/skills/presentation/screens/phrases_screen.dart';
import '../features/skills/presentation/screens/vocab_quiz_screen.dart';
import '../features/skills/presentation/screens/word_detail_sheet.dart';
import '../features/skills/presentation/screens/word_list_screen.dart';
import '../features/skills/presentation/state/skills_view_state.dart';
import '../features/guide/presentation/screens/study_guide_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/home/presentation/state/home_view_state.dart';
import '../features/mock/presentation/screens/mock_hub_screen.dart';
import '../features/mock/presentation/screens/mock_intro_screen.dart';
import '../features/mock/presentation/state/mock_view_state.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/practice/presentation/screens/practice_hub_screen.dart';
import '../features/practice/presentation/screens/question_list_screen.dart';
import '../features/practice/presentation/screens/topic_list_screen.dart';
import '../features/practice/presentation/state/practice_view_state.dart';
import '../features/premium/presentation/screens/paywall_screen.dart';
import '../features/session/presentation/screens/question_detail_screen.dart';
import '../features/session/presentation/screens/session_result_screen.dart';
import '../features/session/presentation/state/session_view_state.dart';
import '../features/settings/presentation/screens/about_screen.dart';
import '../features/settings/presentation/screens/data_screens.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/settings/presentation/sources_page.dart';
import '../features/settings/presentation/state/settings_view_state.dart';
import '../features/shell/presentation/screens/root_shell.dart';
import '../features/stats/presentation/screens/history_screen.dart';
import '../features/stats/presentation/screens/stats_screen.dart';
import '../features/stats/presentation/state/stats_view_state.dart';
import '../l10n/app_localizations.dart';
import 'demo_sessions.dart';
import 'preview_controller.dart';

/// Runs the whole interface on fixture data.
///
/// Replace this with the real router once providers exist; every screen below
/// already takes plain view state and callbacks.
class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  final PreviewController _controller = PreviewController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PreviewScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => IeltsLearningApp(
          themeMode: _controller.themeMode,
          locale: _controller.locale,
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: _controller.textScale,
            maxScaleFactor: _controller.textScale,
            child: const DemoShell(),
          ),
        ),
      ),
    );
  }
}

class DemoShell extends StatefulWidget {
  const DemoShell({super.key});

  @override
  State<DemoShell> createState() => _DemoShellState();
}

class _DemoShellState extends State<DemoShell> {
  int _index = 0;

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _openPaywall(BuildContext context) {
    if (AppFlags.fullFreeForTesting) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (context) => PaywallScreen(
          trigger: PaywallTrigger.browse,
          price: '\$9.99',
          onPurchase: () => Navigator.of(context).pop(),
          onRestore: () {},
          onDismiss: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _startSession(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DemoQuestionSession()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = PreviewScope.of(context);
    final premium = PremiumAccess.isPremium(preview.premium);

    return Stack(
      children: [
        RootShell(
          currentIndex: _index,
          onSelect: (i) => setState(() => _index = i),
          body: IndexedStack(
            index: _index,
            children: [
              _homeTab(premium),
              _practiceTab(premium),
              _mockTab(premium),
              _skillsTab(premium),
              _statsTab(premium),
              _settingsTab(preview),
            ],
          ),
        ),
        Positioned(
          right: AppSpace.base,
          bottom: 96,
          child: _PreviewButton(onTap: () => _openPreviewSheet(context)),
        ),
      ],
    );
  }

  Widget _homeTab(bool premium) {
    return Builder(
      builder: (context) => HomeScreen(
        state: premium ? HomeFixtures.premiumReady : HomeFixtures.returning,
        onStartDailyChallenge: () => _startSession(context),
        onContinueSession: () => _startSession(context),
        onOpenMock: () => setState(() => _index = 2),
        onOpenSkills: () => setState(() => _index = 3),
        onOpenTopic: (_) => _startSession(context),
        onOpenTopics: () => _push(
          context,
          _practiceTab(premium),
        ),
        onOpenStudyGuide: () => _push(context, _studyGuideScreen(context)),
        onOpenSaved: () => _push(context, _savedScreen(context)),
        onOpenMistakes: () => _push(context, _mistakesScreen(context)),
        onOpenCountdown: () => _push(context, _countdownScreen(context)),
        onOpenStats: () => setState(() => _index = 4),
        onOpenSearch: () => _push(context, _searchScreen(context)),
      ),
    );
  }

  Widget _practiceTab(bool premium) {
    return Builder(
      builder: (context) => PracticeHubScreen(
        state: PracticeHubViewState(
          topics: PremiumAccess.unlockTopics(PracticeFixtures.topics),
          resumeTitle: PracticeFixtures.hub.resumeTitle,
          resumeProgress: PracticeFixtures.hub.resumeProgress,
          savedCount: PracticeFixtures.hub.savedCount,
          mistakeCount: PracticeFixtures.hub.mistakeCount,
          isPremium: premium,
          adVisible: PremiumAccess.showAds(purchasedPremium: premium),
        ),
        onSmartPractice: () => _startSession(context),
        onResume: () => _startSession(context),
        onQuickSession: () => _startSession(context),
        onOpenTopics: () => _push(
          context,
          _DemoTopicList(premium: premium, onPaywall: _openPaywall),
        ),
        onOpenTopic: (_) => _startSession(context),
        onOpenMistakes: () => _push(context, _mistakesScreen(context)),
        onOpenSaved: () => _push(context, _savedScreen(context)),
        onRandomPractice: () => _startSession(context),
        onDifficultPractice: () => _startSession(context),
        onOpenSearch: () => _push(context, _searchScreen(context)),
        onOpenStudyGuide: () => _push(context, _studyGuideScreen(context)),
        onOpenPaywall: () => _openPaywall(context),
      ),
    );
  }

  Widget _mockTab(bool premium) {
    return Builder(
      builder: (context) => MockHubScreen(
        state: MockHubViewState(
          mocks: PremiumAccess.unlockMocks(MockFixtures.hub.mocks),
          bestScorePercent: MockFixtures.hub.bestScorePercent,
          averageScorePercent: MockFixtures.hub.averageScorePercent,
          completedCount: MockFixtures.hub.completedCount,
          isPremium: premium,
          adVisible: PremiumAccess.showAds(purchasedPremium: premium),
        ),
        onOpenMock: (id) => _push(
          context,
          MockIntroScreen(
            mock: MockFixtures.hub.mocks.firstWhere((m) => m.id == id),
            onStart: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DemoQuestionSession(
                    mode: SessionMode.exam,
                    adVisible: false,
                  ),
                ),
              );
            },
            onCancel: () => Navigator.of(context).pop(),
          ),
        ),
        onOpenSimulator: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const DemoQuestionSession(
              mode: SessionMode.exam,
              adVisible: false,
            ),
          ),
        ),
        onOpenExamDayMode: () => _push(context, _examDayScreen()),
        onUnlockContent: (id, title) => _openPaywall(context),
      ),
    );
  }

  Widget _skillsTab(bool premium) {
    return _DemoSkillsTab(premium: premium, onPaywall: _openPaywall);
  }

  Widget _statsTab(bool premium) {
    return Builder(
      builder: (context) => StatsScreen(
        state: StatsViewState(
          hasData: StatsFixtures.populated.hasData,
          overallAccuracy: StatsFixtures.populated.overallAccuracy,
          questionsAnswered: StatsFixtures.populated.questionsAnswered,
          mockCount: StatsFixtures.populated.mockCount,
          bestScorePercent: StatsFixtures.populated.bestScorePercent,
          averageScorePercent: StatsFixtures.populated.averageScorePercent,
          studyDays: StatsFixtures.populated.studyDays,
          currentStreak: StatsFixtures.populated.currentStreak,
          longestStreak: StatsFixtures.populated.longestStreak,
          topics: StatsFixtures.populated.topics,
          vocabLearned: StatsFixtures.populated.vocabLearned,
          vocabTotal: StatsFixtures.populated.vocabTotal,
          achievements: StatsFixtures.populated.achievements,
          history: StatsFixtures.populated.history,
          isPremium: premium,
          adVisible: PremiumAccess.showAds(purchasedPremium: premium),
        ),
        onOpenTopic: (title) {
          final topic = StatsFixtures.populated.topics.firstWhere(
            (t) => t.title == title,
            orElse: () => StatsFixtures.populated.topics.first,
          );
          _push(
            context,
            TopicDetailScreen(
              title: topic.title,
              accuracyPercent: topic.percent,
              answeredCount: 64,
              questionCount: 92,
              mistakeCount: 11,
              onPractice: () {
                Navigator.of(context).pop();
                _startSession(context);
              },
              onReviewMistakes: () => _push(context, _mistakesScreen(context)),
            ),
          );
        },
        onOpenAchievements: () => _push(
          context,
          AchievementsScreen(
            achievements: StatsFixtures.populated.achievements,
          ),
        ),
        onOpenHistory: () => _push(context, _historyScreen(context)),
        onOpenSummary: () => _push(
          context,
          PeriodSummaryScreen(
            summary: StatsFixtures.week,
            onDone: () => Navigator.of(context).pop(),
          ),
        ),
        onOpenPaywall: () => _openPaywall(context),
        onStartPractice: () => _startSession(context),
      ),
    );
  }

  Widget _settingsTab(PreviewController preview) {
    return Builder(
      builder: (context) => SettingsScreen(
        state: SettingsViewState(
          uiLanguageCode: preview.languageCode,
          questionLanguageCode: preview.languageCode,
          themeMode: preview.themeMode,
          dailyGoal: 10,
          recommendedGoal: 15,
          targetDateLabel: SettingsFixtures.free.targetDateLabel,
          isPremium: PremiumAccess.isPremium(preview.premium),
        ),
        onUiLanguageChanged: preview.setLanguage,
        onQuestionLanguageChanged: (_) {},
        onThemeChanged: preview.setThemeMode,
        onDailyGoalChanged: (_) {},
        onToggleBilingual: (_) {},
        onToggleFastMode: (_) {},
        onToggleReminders: (_) {},
        onToggleSounds: (_) {},
        onToggleHaptics: (_) {},
        onToggleAutoplay: (_) {},
        onOpenNotifications: () => _push(
          context,
          NotificationSettingsScreen(
            state: SettingsFixtures.free,
            onToggleReminders: (_) {},
            onTimeChanged: (_) {},
            onFrequencyChanged: (_) {},
          ),
        ),
        onOpenBackup: () => _push(
          context,
          BackupScreen(
            onExport: () {},
            onImport: () {},
            lastBackupLabel: 'Last export: 14 August 2026',
          ),
        ),
        onOpenTargetDate: () => _push(context, _countdownScreen(context)),
        onOpenPaywall: () => _openPaywall(context),
        onRestorePurchase: () => preview.setPremium(true),
        onReset: () {},
        onOpenAbout: () => _push(
          context,
          const AboutScreen(appVersion: '0.1.0', contentVersion: '2027.1'),
        ),
        onOpenSources: () => _push(
          context,
          SourcesScreen(
            sources: SourcesPage.sources,
            onOpenUrl: (_) {},
          ),
        ),
        onOpenPrivacy: () {},
        onOpenTerms: () {},
        onOpenSupport: () {},
      ),
    );
  }

  Widget _mistakesScreen(BuildContext context) {
    final l = AppL10n.of(context);
    return QuestionListScreen(
      title: l.practiceMistakes,
      items: PracticeFixtures.mistakes,
      emptyTitle: l.emptyMistakesTitle,
      emptyBody: l.emptyMistakesBody,
      emptyIcon: Icons.replay_rounded,
      practiceAllLabel: l.actionStart,
      onPracticeAll: () => _startSession(context),
      onOpenQuestion: (id) => _openQuestionDetail(context, id),
    );
  }

  Widget _savedScreen(BuildContext context) {
    final l = AppL10n.of(context);
    return QuestionListScreen(
      title: l.practiceSaved,
      items: PracticeFixtures.saved,
      emptyTitle: l.emptySavedTitle,
      emptyBody: l.emptySavedBody,
      emptyIcon: Icons.bookmark_border_rounded,
      practiceAllLabel: l.actionStart,
      onPracticeAll: () => _startSession(context),
      onOpenQuestion: (id) => _openQuestionDetail(context, id),
    );
  }

  Widget _historyScreen(BuildContext context) {
    return SessionHistoryScreen(
      items: StatsFixtures.populated.history,
      onOpenSession: (_) => _push(
        context,
        SessionResultScreen(
          state: SessionFixtures.result,
          onDone: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Widget _studyGuideScreen(BuildContext context) {
    return Builder(
      builder: (context) => StudyGuideScreen(
        sections: PremiumAccess.unlockGuideSections(GuideFixtures.sections),
        onOpenArticle: (article) => _push(
          context,
          GuideArticleScreen(
            article: article,
            onPracticeTopic: () {
              Navigator.of(context).pop();
              _startSession(context);
            },
          ),
        ),
        onOpenPaywall: () => _openPaywall(context),
      ),
    );
  }

  void _openQuestionDetail(BuildContext context, String id) {
    final source = SessionFixtures.deck().firstWhere(
      (q) => q.id == id,
      orElse: SessionFixtures.deck().first.copyWith,
    );
    // The detail screen reads correctness off the option states, which the
    // engine will have resolved before this screen is reached.
    final question = source.copyWith(
      options: [
        for (final (i, option) in source.options.indexed)
          option.copyWith(
            state: i == 0
                ? AnswerVisualState.correct
                : AnswerVisualState.disabled,
          ),
      ],
    );
    _push(
      context,
      QuestionDetailScreen(
        question: question,
        yourAnswerText: question.options.last.text,
        note: 'Parliament has 200 members.',
        onToggleBookmark: () {},
        onEditNote: () {},
        onPracticeSimilar: () {
          Navigator.of(context).pop();
          _startSession(context);
        },
      ),
    );
  }

  Widget _searchScreen(BuildContext context) {
    return const _DemoSearchScreen();
  }

  Widget _countdownScreen(BuildContext context) {
    return Builder(
      builder: (context) => CountdownScreen(
        daysRemaining: 42,
        officialDateConfirmed: false,
        targetDateLabel: '12 December 2027',
        questionsPerDay: 18,
        questionsRemaining: 756,
        onSetTargetDate: () {},
        onStartPractice: () {
          Navigator.of(context).pop();
          _startSession(context);
        },
      ),
    );
  }

  Widget _examDayScreen() {
    return ExamDayScreen(
      readinessPercent: 68,
      readinessBand: ReadinessBand.keepPracticing,
      strongTopics: const [
        'Society and government',
        'History and culture',
      ],
      weakTopics: const [
        'Everyday life and services',
        'Working life and taxation',
      ],
      onStartReview: () {},
    );
  }

  void _openPreviewSheet(BuildContext context) {
    final preview = PreviewScope.of(context);
    showAppSheet<void>(
      context: context,
      title: 'Preview',
      child: StatefulBuilder(
        builder: (context, setSheetState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InsetGroup(
              header: 'State',
              children: [
                InsetRow(
                  title: 'Full free mode',
                  value: AppFlags.fullFreeForTesting ? 'On' : 'Off',
                  subtitle: 'Edit AppFlags.fullFreeForTesting',
                ),
                InsetRow(
                  title: 'Premium preview',
                  trailing: Switch(
                    value: preview.premium,
                    onChanged: AppFlags.fullFreeForTesting
                        ? null
                        : (v) {
                            preview.setPremium(v);
                            setSheetState(() {});
                          },
                  ),
                ),
                InsetRow(
                  title: 'Text scale',
                  value: '${preview.textScale.toStringAsFixed(1)}x',
                  onTap: () {
                    const steps = [1.0, 1.3, 1.6, 2.0];
                    final next = steps[(steps.indexOf(preview.textScale) + 1) %
                        steps.length];
                    preview.setTextScale(next);
                    setSheetState(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpace.l),
            InsetGroup(
              header: 'Screens',
              children: [
                InsetRow(
                  title: 'Onboarding',
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(
                      context,
                      OnboardingScreen(
                        onFinish: () => Navigator.of(context).pop(),
                        onPickTargetDate: () {},
                      ),
                    );
                  },
                ),
                InsetRow(
                  title: 'Splash',
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(context, const SplashScreen());
                  },
                ),
                InsetRow(
                  title: 'Session result',
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(
                      context,
                      SessionResultScreen(
                        state: SessionFixtures.result,
                        onDone: () => Navigator.of(context).pop(),
                        onReviewAnswers: () {},
                        onPracticeWeakTopic: () {},
                      ),
                    );
                  },
                ),
                InsetRow(
                  title: 'Paywall',
                  onTap: () {
                    Navigator.of(context).pop();
                    _openPaywall(context);
                  },
                ),
                InsetRow(
                  title: 'Flashcards',
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(context, const DemoFlashcards());
                  },
                ),
                InsetRow(
                  title: 'Listening quiz',
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(
                      context,
                      const DemoVocabQuiz(kind: VocabQuizKind.listening),
                    );
                  },
                ),
                InsetRow(
                  title: 'Spelling',
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(context, const DemoSpelling());
                  },
                ),
                InsetRow(
                  title: 'Study guide',
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(context, _studyGuideScreen(context));
                  },
                ),
                InsetRow(
                  title: 'Question detail',
                  onTap: () {
                    Navigator.of(context).pop();
                    _openQuestionDetail(context, SessionFixtures.deck().first.id);
                  },
                ),
                InsetRow(
                  title: 'Exam session',
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(
                      context,
                      const DemoQuestionSession(
                        mode: SessionMode.exam,
                        adVisible: false,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewButton extends StatelessWidget {
  const _PreviewButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.textPrimary,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.tune_rounded, size: 20, color: c.surface),
        ),
      ),
    );
  }
}

class _DemoTopicList extends StatefulWidget {
  const _DemoTopicList({required this.premium, required this.onPaywall});

  final bool premium;
  final void Function(BuildContext) onPaywall;

  @override
  State<_DemoTopicList> createState() => _DemoTopicListState();
}

class _DemoTopicListState extends State<_DemoTopicList> {
  TopicFilter _filter = TopicFilter.all;

  @override
  Widget build(BuildContext context) {
    return TopicListScreen(
      topics: PremiumAccess.unlockTopics(PracticeFixtures.topics),
      filter: _filter,
      onFilterChanged: (f) => setState(() => _filter = f),
      onOpenTopic: (_) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const DemoQuestionSession()),
      ),
      onOpenPaywall: () => widget.onPaywall(context),
    );
  }
}

class _DemoSkillsTab extends StatefulWidget {
  const _DemoSkillsTab({required this.premium, required this.onPaywall});

  final bool premium;
  final void Function(BuildContext) onPaywall;

  @override
  State<_DemoSkillsTab> createState() => _DemoSkillsTabState();
}

class _DemoSkillsTabState extends State<_DemoSkillsTab> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final base = SkillsFixtures.dashboard;
    return SkillsDashboardScreen(
      state: SkillsDashboardViewState(
        totalWords: base.totalWords,
        learnedWords: base.learnedWords,
        masteredWords: base.masteredWords,
        categories: PremiumAccess.unlockCategories(base.categories),
        wordOfDay: base.wordOfDay.copyWith(saved: _saved),
        todayDone: base.todayDone,
        todayGoal: base.todayGoal,
        dueForReview: base.dueForReview,
        savedWords: base.savedWords,
        difficultWords: base.difficultWords,
        isPremium: widget.premium,
        adVisible: PremiumAccess.showAds(purchasedPremium: widget.premium),
      ),
      onPlayAudio: (_) => AppHaptics.select(),
      onOpenWord: (id) => _openWord(
        SkillsFixtures.deck.firstWhere(
          (w) => w.id == id,
          orElse: () => base.wordOfDay,
        ),
      ),
      onToggleSaveWord: (_) => setState(() => _saved = !_saved),
      onStartMode: (mode) {
        switch (mode) {
          case SkillsMode.flashcards:
          case SkillsMode.smartReview:
            _open(const DemoFlashcards());
          case SkillsMode.myWords:
            _openWordList(
              l10n(context).modeMyWords,
              SkillsFixtures.deck.where((w) => w.saved).toList(),
            );
          case SkillsMode.difficult:
            _openWordList(
              l10n(context).modeDifficult,
              SkillsFixtures.deck
                  .where((w) => w.mastery.fraction < 0.5)
                  .toList(),
            );
          case SkillsMode.quiz:
            _open(const DemoVocabQuiz());
          case SkillsMode.listening:
            _open(const DemoVocabQuiz(kind: VocabQuizKind.listening));
          case SkillsMode.spelling:
            _open(const DemoSpelling());
          case SkillsMode.phrases:
            _open(const _DemoPhrases());
        }
      },
      onOpenCategory: (id) {
        final category = base.categories.firstWhere(
          (c) => c.id == id,
          orElse: () => base.categories.first,
        );
        _openWordList(category.title, SkillsFixtures.deck);
      },
      onOpenAllCategories: () => _open(
        VocabCategoryListScreen(
          categories: PremiumAccess.unlockCategories(base.categories),
          onOpenCategory: (category) =>
              _openWordList(category.title, SkillsFixtures.deck),
          onOpenPaywall: () => widget.onPaywall(context),
        ),
      ),
      onOpenSearch: () => _open(const _DemoVocabSearch()),
      onOpenPaywall: () => widget.onPaywall(context),
    );
  }

  AppL10n l10n(BuildContext context) => AppL10n.of(context);

  void _openWord(VocabWordViewState word) {
    showWordDetailSheet(
      context: context,
      word: word,
      onPlayAudio: AppHaptics.select,
      onToggleSave: () => setState(() => _saved = !_saved),
      onPractice: () => _open(const DemoFlashcards()),
    );
  }

  void _openWordList(String title, List<VocabWordViewState> words) {
    _open(
      Builder(
        builder: (context) => WordListScreen(
          title: title,
          words: words,
          practiceLabel: AppL10n.of(context).actionStart,
          onPracticeAll: () => _open(const DemoFlashcards()),
          onOpenWord: _openWord,
          onPlayAudio: (_) => AppHaptics.select(),
        ),
      ),
    );
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

class _DemoVocabSearch extends StatefulWidget {
  const _DemoVocabSearch();

  @override
  State<_DemoVocabSearch> createState() => _DemoVocabSearchState();
}

class _DemoVocabSearchState extends State<_DemoVocabSearch> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final all = SkillsFixtures.deck;
    final results = _query.isEmpty
        ? all
        : all.where((w) {
            final q = _query.toLowerCase();
            return w.term.toLowerCase().contains(q) ||
                w.gloss.toLowerCase().contains(q);
          }).toList();

    return WordListScreen(
      title: l.actionSearch,
      words: results,
      searchQuery: _query,
      onSearchChanged: (q) => setState(() => _query = q),
      onOpenWord: (_) {},
      onPlayAudio: (_) => AppHaptics.select(),
    );
  }
}

class _DemoPhrases extends StatefulWidget {
  const _DemoPhrases();

  @override
  State<_DemoPhrases> createState() => _DemoPhrasesState();
}

class _DemoPhrasesState extends State<_DemoPhrases> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return PhrasesScreen(
      title: l.modePhrases,
      phrases: SkillsFixtures.phrases,
      query: _query,
      onQueryChanged: (q) => setState(() => _query = q),
      onPlayAudio: (_) => AppHaptics.select(),
    );
  }
}

class _DemoSearchScreen extends StatefulWidget {
  const _DemoSearchScreen();

  @override
  State<_DemoSearchScreen> createState() => _DemoSearchScreenState();
}

class _DemoSearchScreenState extends State<_DemoSearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final all = [
      ...PracticeFixtures.mistakes,
      ...PracticeFixtures.saved,
    ];
    final results = _query.isEmpty
        ? all
        : all
              .where(
                (q) => q.prompt.toLowerCase().contains(_query.toLowerCase()),
              )
              .toList();

    return QuestionListScreen(
      title: l.actionSearch,
      items: results,
      emptyTitle: l.emptySearchTitle,
      emptyBody: l.emptySearchBody,
      emptyIcon: Icons.search_off_rounded,
      header: AppSearchField(
        hint: l.searchQuestionsHint,
        value: _query,
        autofocus: true,
        onChanged: (q) => setState(() => _query = q),
      ),
      onOpenQuestion: (_) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const DemoQuestionSession()),
      ),
    );
  }
}
