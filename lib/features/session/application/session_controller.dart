import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/premium_access.dart';
import '../../../core/providers/providers.dart';
import '../../../domain/session/session_engine.dart';
import '../../../data/mappers/question_mapper.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../domain/session/session_models.dart';
import '../../../domain/settings/app_settings.dart';
import '../../settings/application/settings_controller.dart';
import '../presentation/screens/report_sheet.dart';
import '../presentation/state/session_view_state.dart';

class LiveSessionState {
  const LiveSessionState({
    this.active,
    this.view,
    this.finishedResult,
    this.reviewItems = const [],
    this.isLoading = false,
  });

  final ActiveSession? active;
  final SessionViewState? view;
  final SessionResultViewState? finishedResult;
  final List<SessionReviewItem> reviewItems;
  final bool isLoading;

  bool get isActive => active != null && view != null;

  LiveSessionState copyWith({
    ActiveSession? active,
    SessionViewState? view,
    SessionResultViewState? finishedResult,
    List<SessionReviewItem>? reviewItems,
    bool? isLoading,
    bool clearSession = false,
    bool clearResult = false,
    bool clearReview = false,
  }) {
    return LiveSessionState(
      active: clearSession ? null : (active ?? this.active),
      view: clearSession ? null : (view ?? this.view),
      finishedResult: clearResult ? null : (finishedResult ?? this.finishedResult),
      reviewItems: clearReview ? const [] : (reviewItems ?? this.reviewItems),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final sessionControllerProvider =
    StateNotifierProvider<SessionController, LiveSessionState>((ref) {
      return SessionController(ref);
    });

class SessionController extends StateNotifier<LiveSessionState> {
  SessionController(this._ref) : super(const LiveSessionState());

  final Ref _ref;

  SessionEngine get _engine => _ref.read(sessionEngineProvider);
  var _revealed = false;
  String? _selectedOptionId;
  var _correctCount = 0;
  final _answerCorrectness = <String, bool>{};
  Timer? _examTimer;
  var _finishing = false;

  Future<bool> start({
    required SessionKind kind,
    String? topicId,
    int? count,
    bool resume = true,
    String? customTitle,
    int? examDurationMinutes,
    String? mockId,
  }) async {
    _stopExamTimer();
    _finishing = false;
    state = state.copyWith(isLoading: true, clearResult: true);
    final progress = _ref.read(progressRepositoryProvider);
    final settings = _ref.read(settingsControllerProvider);
    final config = _ref.read(contentRepositoryProvider).config;

    ActiveSession? active = resume ? progress.loadActiveSession() : null;
    if (active == null ||
        active.kind != kind ||
        (topicId != null && active.topicId != topicId) ||
        (mockId != null && active.mockId != mockId) ||
        (mockId == null &&
            customTitle != null &&
            active.title != customTitle)) {
      final size = count ??
          switch (kind) {
            SessionKind.daily => config.dailyChallengeSize,
            SessionKind.quick => config.quickSessionSize,
            SessionKind.mock => 20,
            _ => 10,
          };
      final ids = kind == SessionKind.mock && mockId != null
          ? _engine.buildMockDeck(mockId)
          : _engine.buildDeck(kind: kind, topicId: topicId, count: size);
      if (ids.isEmpty) {
        await progress.saveActiveSession(null);
        state = const LiveSessionState(isLoading: false);
        return false;
      }
      final startedAt = DateTime.now();
      final endsAt = kind == SessionKind.mock && examDurationMinutes != null
          ? startedAt.add(Duration(minutes: examDurationMinutes))
          : null;
      active = ActiveSession(
        kind: kind,
        questionIds: ids,
        currentIndex: 0,
        answers: {},
        topicId: topicId,
        title: _engine.titleFor(
          kind,
          topicId: topicId,
          customTitle: customTitle,
        ),
        startedAt: startedAt,
        examEndsAt: endsAt,
        mockId: mockId,
      );
      await progress.saveActiveSession(active);
    }

    if (active.isEmpty) {
      await progress.saveActiveSession(null);
      state = const LiveSessionState(isLoading: false);
      return false;
    }

    // A resumed paused exam should shift its end time forward by the paused
    // duration and clear the pause marker, so the countdown continues from
    // wherever it was frozen.
    if (active.isExamMode && active.isPaused) {
      final elapsed = DateTime.now().difference(active.pausedAt!);
      active = active.copyWith(
        examEndsAt: active.examEndsAt!.add(elapsed),
        clearPausedAt: true,
      );
      await progress.saveActiveSession(active);
    }

    _revealed = false;
    _selectedOptionId = null;
    _correctCount = 0;
    _answerCorrectness.clear();
    _finishing = false;
    _stopExamTimer();
    _loadCurrentQuestionState(active);

    state = LiveSessionState(
      active: active,
      view: _buildView(active, settings),
      isLoading: false,
    );
    _startExamTimer();
    return true;
  }

  /// Pauses the current mock exam. The countdown freezes and the session is
  /// persisted so the user can leave and come back later.
  Future<void> pauseExam() async {
    final active = state.active;
    if (active == null || !active.isExamMode || active.isPaused) return;
    _stopExamTimer();
    final paused = active.copyWith(pausedAt: DateTime.now());
    await _ref.read(progressRepositoryProvider).saveActiveSession(paused);
    final settings = _ref.read(settingsControllerProvider);
    state = state.copyWith(
      active: paused,
      view: _buildView(paused, settings),
    );
  }

  /// Resumes a paused mock exam. Shifts the deadline forward by the time spent
  /// paused, restarts the countdown, and clears the pause marker.
  Future<void> resumeExam() async {
    final active = state.active;
    if (active == null || !active.isExamMode || !active.isPaused) return;
    final elapsed = DateTime.now().difference(active.pausedAt!);
    final resumed = active.copyWith(
      examEndsAt: active.examEndsAt!.add(elapsed),
      clearPausedAt: true,
    );
    await _ref.read(progressRepositoryProvider).saveActiveSession(resumed);
    final settings = _ref.read(settingsControllerProvider);
    state = state.copyWith(
      active: resumed,
      view: _buildView(resumed, settings),
    );
    _startExamTimer();
  }

  Future<void> saveNote(String note) async {
    final active = state.active;
    if (active == null || active.isExamMode) return;
    final questionId = active.questionIds[active.currentIndex];
    await _ref.read(progressRepositoryProvider).setNote(questionId, note);
    final settings = _ref.read(settingsControllerProvider);
    state = state.copyWith(
      view: _buildView(active, settings),
    );
  }

  Future<void> selectOption(String optionId) async {
    final active = state.active;
    if (active == null || _revealed) return;

    final question = _ref
        .read(contentRepositoryProvider)
        .getQuestion(active.questionIds[active.currentIndex]);
    if (question == null) return;

    _selectedOptionId = optionId;

    final answers = Map<String, String>.from(active.answers)
      ..[question.id] = optionId;
    final updated = active.copyWith(answers: answers);
    await _ref.read(progressRepositoryProvider).saveActiveSession(updated);

    if (active.isExamMode) {
      final settings = _ref.read(settingsControllerProvider);
      state = state.copyWith(
        active: updated,
        view: _buildView(updated, settings),
      );
      return;
    }

    final correct = _engine.isAnswerCorrect(question, optionId);
    _revealed = true;
    if (correct) _correctCount++;

    await _engine.recordAnswer(questionId: question.id, isCorrect: correct);
    _answerCorrectness[question.id] = correct;

    final settings = _ref.read(settingsControllerProvider);
    state = state.copyWith(
      active: updated,
      view: _buildView(updated, settings),
    );
  }

  Future<void> next() async {
    final active = state.active;
    if (active == null) return;

    if (active.isExamMode) {
      if (active.currentIndex >= active.questionIds.length - 1) return;
      await _goToIndex(active, active.currentIndex + 1);
      return;
    }

    if (!_revealed) return;

    if (active.currentIndex >= active.questionIds.length - 1) {
      await _finish(active);
      return;
    }

    await _goToIndex(active, active.currentIndex + 1);
  }

  Future<void> previous() async {
    final active = state.active;
    if (active == null || !active.isExamMode || active.currentIndex == 0) {
      return;
    }
    await _goToIndex(active, active.currentIndex - 1);
  }

  Future<void> goToIndex(int index) async {
    final active = state.active;
    if (active == null || !active.isExamMode) return;
    if (index < 0 || index >= active.questionIds.length) return;
    await _goToIndex(active, index);
  }

  Future<void> submitExam() async {
    final active = state.active;
    if (active == null || !active.isExamMode) return;
    await _finish(active);
  }

  void _startExamTimer() {
    _examTimer?.cancel();
    _examTimer = null;
    final active = state.active;
    if (active == null || !active.isExamMode || active.isPaused) return;

    _examTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _tickExamClock();
    });
  }

  void _stopExamTimer() {
    _examTimer?.cancel();
    _examTimer = null;
  }

  /// Cancels the countdown so widget tests can pump without a real periodic timer.
  void stopExamTimer() => _stopExamTimer();

  void _tickExamClock() {
    final active = state.active;
    final view = state.view;
    if (active == null || view == null || !active.isExamMode) {
      _stopExamTimer();
      return;
    }

    final remaining = active.timeRemaining ?? Duration.zero;
    if (view.timeRemaining?.inSeconds != remaining.inSeconds) {
      state = state.copyWith(
        view: view.copyWith(timeRemaining: remaining),
      );
    }

    if (remaining <= Duration.zero) {
      _stopExamTimer();
      unawaited(submitExam());
    }
  }

  Future<void> submitReport(QuestionReport report) async {
    final active = state.active;
    if (active == null) return;
    final questionId = active.questionIds[active.currentIndex];
    await _ref.read(progressRepositoryProvider).saveQuestionReport(
      questionId: questionId,
      report: report,
    );
  }

  Future<void> toggleBookmark() async {
    final active = state.active;
    final view = state.view;
    if (active == null || view == null || active.isExamMode) return;
    final questionId = active.questionIds[active.currentIndex];
    final progress = _ref.read(progressRepositoryProvider);
    final nextValue = !progress.isBookmarked(questionId);
    await progress.setBookmark(questionId, nextValue);
    state = state.copyWith(
      view: view.copyWith(
        question: view.question.copyWith(bookmarked: nextValue),
      ),
    );
  }

  Future<void> _goToIndex(ActiveSession active, int index) async {
    final updated = active.copyWith(currentIndex: index);
    _loadCurrentQuestionState(updated);

    await _ref.read(progressRepositoryProvider).saveActiveSession(updated);
    final settings = _ref.read(settingsControllerProvider);
    state = state.copyWith(
      active: updated,
      view: _buildView(updated, settings),
    );
  }

  void _loadCurrentQuestionState(ActiveSession active) {
    _revealed = false;
    _selectedOptionId =
        active.answers[active.questionIds[active.currentIndex]];
  }

  Future<void> _finish(ActiveSession active) async {
    if (_finishing) return;
    _finishing = true;
    _stopExamTimer();
    // Keep the player on a loading state while the result ad may show.
    state = state.copyWith(isLoading: true);

    final progress = _ref.read(progressRepositoryProvider);
    final study = _ref.read(studyServiceProvider);
    final premium = _ref.read(premiumServiceProvider);

    final total = active.questionIds.length;
    late final int correct;
    late final int incorrect;
    late final int unanswered;
    late final List<TopicBreakdown> breakdown;
    late final String? weakestTopic;

    if (active.isExamMode) {
      final score = _engine.scoreExam(
        questionIds: active.questionIds,
        answers: active.answers,
      );
      correct = score.correct;
      incorrect = score.incorrect;
      unanswered = score.unanswered;
      weakestTopic = score.weakestTopic;
      breakdown = [
        for (final entry in score.topicStats.entries)
          TopicBreakdown(
            title: entry.key,
            percent: entry.value.total == 0
                ? 0
                : ((entry.value.correct / entry.value.total) * 100).round(),
            weak: entry.key == score.weakestTopic,
          ),
      ];

      for (final questionId in active.questionIds) {
        final selected = active.answers[questionId];
        if (selected == null) continue;
        final question = _ref.read(contentRepositoryProvider).getQuestion(
          questionId,
        );
        if (question == null) continue;
        await _engine.recordAnswer(
          questionId: questionId,
          isCorrect: _engine.isAnswerCorrect(question, selected),
        );
      }
    } else {
      correct = _correctCount;
      incorrect = total - _correctCount;
      unanswered = 0;
      breakdown = const [];
      weakestTopic = null;
    }

    final completedAt = DateTime.now();
    final durationSeconds = active.startedAt == null
        ? 0
        : completedAt.difference(active.startedAt!).inSeconds;
    final record = SessionRecord(
      id: completedAt.millisecondsSinceEpoch.toString(),
      title: active.title ?? 'Session',
      correct: correct,
      total: total,
      completedAt: completedAt,
      kind: active.kind,
      durationSeconds: durationSeconds,
      unanswered: unanswered,
      mockId: active.mockId,
      topicId: active.topicId,
    );
    await progress.addHistory(record);
    await progress.saveActiveSession(null);

    final studyResult = await study.recordStudyActivity(
      questionsAnswered: total - unanswered,
    );
    if (active.kind == SessionKind.daily) {
      await study.markDailyChallengeComplete();
    }
    _ref.read(progressEpochProvider.notifier).state++;

    final reviewItems = _buildReviewItems(active);
    final showAds = PremiumAccess.showAds(
      purchasedPremium: premium.purchasedPremium,
    );

    // Every result screen: show interstitial first, then reveal results.
    if (showAds) {
      await _ref.read(adServiceProvider).maybeShowResultAd();
    }

    state = LiveSessionState(
      reviewItems: reviewItems,
      finishedResult: SessionResultViewState(
        title: active.isExamMode
            ? 'Mock exam complete'
            : active.kind == SessionKind.daily
            ? "Today's challenge complete"
            : 'Session complete',
        congratulation: correct / total >= 0.8
            ? 'Strong session'
            : 'Great work',
        correct: correct,
        incorrect: incorrect,
        unanswered: unanswered,
        total: total,
        breakdown: breakdown,
        weakestTopic: weakestTopic,
        streakDays: studyResult.meta.currentStreak,
        adVisible: showAds,
      ),
    );
  }

  void clearFinishedResult() {
    _stopExamTimer();
    state = state.copyWith(
      clearSession: true,
      clearResult: true,
      clearReview: true,
    );
  }

  @override
  void dispose() {
    _stopExamTimer();
    super.dispose();
  }

  List<SessionReviewItem> _buildReviewItems(ActiveSession active) {
    final content = _ref.read(contentRepositoryProvider);
    return [
      for (final questionId in active.questionIds)
        _reviewItem(
          content,
          questionId,
          active.answers[questionId],
        ),
    ];
  }

  SessionReviewItem _reviewItem(
    ContentRepository content,
    String questionId,
    String? selectedOptionId,
  ) {
    final question = content.getQuestion(questionId)!;
    final topic = content.getTopic(question.topicId);
    final correctOption = question.correctOption;
    String? selectedText;
    if (selectedOptionId != null) {
      for (final option in question.options) {
        if (option.id == selectedOptionId) {
          selectedText = option.text;
          break;
        }
      }
    }
    final isCorrect = selectedOptionId != null &&
        _engine.isAnswerCorrect(question, selectedOptionId);
    return SessionReviewItem(
      questionId: questionId,
      prompt: question.prompt,
      topicTitle: topic?.title ?? 'Practice',
      selectedOptionText: selectedText,
      correctOptionText: correctOption?.text ?? '',
      isCorrect: isCorrect,
      explanation: question.explanation,
      unanswered: selectedOptionId == null,
    );
  }

  SessionViewState _buildView(ActiveSession active, AppSettings settings) {
    final questionId = active.questionIds[active.currentIndex];
    final question = _ref.read(contentRepositoryProvider).getQuestion(questionId);
    final progress = _ref.read(progressRepositoryProvider);
    final topic = _ref.read(contentRepositoryProvider).getTopic(
      question?.topicId ?? '',
    );

    if (question == null) {
      throw StateError('Missing question $questionId');
    }

    final isExam = active.isExamMode;
    final wordHelp = isExam
        ? const <WordHelpChipViewState>[]
        : _ref.read(wordHelpServiceProvider).forQuestion(question);

    final selected = _selectedOptionId ?? active.answers[questionId];
    final correct = !isExam && selected != null
        ? _engine.isAnswerCorrect(question, selected)
        : null;

    return SessionViewState(
      title: active.title ?? 'Practice',
      index: active.currentIndex,
      total: active.questionIds.length,
      question: QuestionMapper.toViewState(
        question: question,
        topicTitle: topic?.title ?? 'Practice',
        bilingual: settings.bilingualQuestions,
        questionLanguageCode: settings.questionLanguageCode,
        bookmarked: isExam ? false : progress.isBookmarked(questionId),
        hasNote: isExam
            ? false
            : progress.getNote(questionId)?.isNotEmpty ?? false,
        wordHelp: wordHelp,
        selectedOptionId: selected,
        revealed: isExam ? false : _revealed,
        isCorrect: correct ?? false,
      ),
      mode: isExam ? SessionMode.exam : SessionMode.practice,
      timeRemaining: active.timeRemaining,
      // Never show banners during active questions / exam timer.
      adVisible: false,
      canGoBack: isExam,
      answeredCount: active.answers.length,
      paused: active.isPaused,
    );
  }
}
