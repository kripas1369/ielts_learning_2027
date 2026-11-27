import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/answer_option.dart';
import '../../../domain/vocab/vocab_mastery.dart';
import '../../session/presentation/state/session_view_state.dart';
import '../presentation/screens/skills_dashboard_screen.dart';
import '../presentation/screens/vocab_quiz_screen.dart';
import '../presentation/state/skills_view_state.dart';

final skillsSessionControllerProvider =
    StateNotifierProvider<SkillsSessionController, SkillsSessionState>((ref) {
      return SkillsSessionController(ref);
    });

class SkillsSessionState {
  const SkillsSessionState({
    this.mode,
    this.wordIds = const [],
    this.index = 0,
    this.revealed = false,
    this.selectedOptionId,
    this.lastSpellingCorrect = false,
    this.direction = FlashcardDirection.termToGloss,
    this.quizKind = VocabQuizKind.meaning,
    this.finished = false,
  });

  final SkillsMode? mode;
  final List<String> wordIds;
  final int index;
  final bool revealed;
  final String? selectedOptionId;
  final bool lastSpellingCorrect;
  final FlashcardDirection direction;
  final VocabQuizKind quizKind;
  final bool finished;

  bool get isActive => mode != null && wordIds.isNotEmpty && !finished;

  SkillsSessionState copyWith({
    SkillsMode? mode,
    List<String>? wordIds,
    int? index,
    bool? revealed,
    String? selectedOptionId,
    bool? lastSpellingCorrect,
    FlashcardDirection? direction,
    VocabQuizKind? quizKind,
    bool? finished,
    bool clear = false,
  }) {
    if (clear) return const SkillsSessionState();
    return SkillsSessionState(
      mode: mode ?? this.mode,
      wordIds: wordIds ?? this.wordIds,
      index: index ?? this.index,
      revealed: revealed ?? this.revealed,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      lastSpellingCorrect: lastSpellingCorrect ?? this.lastSpellingCorrect,
      direction: direction ?? this.direction,
      quizKind: quizKind ?? this.quizKind,
      finished: finished ?? this.finished,
    );
  }
}

class SkillsSessionController extends StateNotifier<SkillsSessionState> {
  SkillsSessionController(this._ref) : super(const SkillsSessionState());

  final Ref _ref;
  final _random = Random();
  List<String> _quizOptionTexts = const [];
  String? _quizWordId;
  var _correctCount = 0;

  /// Correct answers recorded in the current run (for the result page).
  int get correctCount => _correctCount;

  void start(SkillsMode mode, {String? categoryId}) {
    _correctCount = 0;
    final content = _ref.read(contentRepositoryProvider);
    final progress = _ref.read(progressRepositoryProvider);
    var words = content.getVocabWords();

    words = switch (mode) {
      SkillsMode.myWords =>
        words.where((w) => progress.getVocabProgress(w.id).saved).toList(),
      SkillsMode.difficult =>
        words.where((w) => progress.getVocabProgress(w.id).difficult).toList(),
      // Spaced repetition: only words whose SM-2 review time has passed.
      SkillsMode.smartReview => () {
        final due = progress.dueVocabIds().toSet();
        return words.where((w) => due.contains(w.id)).toList();
      }(),
      _ => words,
    };

    if (categoryId != null) {
      words = words.where((w) => w.categoryId == categoryId).toList();
    }

    if (words.isEmpty && mode != SkillsMode.phrases) {
      state = const SkillsSessionState();
      return;
    }

    final ids = words.map((w) => w.id).toList()..shuffle(_random);
    final take = switch (mode) {
      SkillsMode.flashcards => min(10, ids.length),
      SkillsMode.spelling => min(5, ids.length),
      _ => min(8, ids.length),
    };

    state = SkillsSessionState(
      mode: mode,
      wordIds: ids.take(take).toList(),
      quizKind: switch (mode) {
        SkillsMode.listening => VocabQuizKind.listening,
        SkillsMode.quiz => VocabQuizKind.meaning,
        _ => VocabQuizKind.meaning,
      },
    );
  }

  VocabWordViewState? currentWord() {
    if (!state.isActive) return null;
    final content = _ref.read(contentRepositoryProvider);
    final progress = _ref.read(progressRepositoryProvider);
    final word = content.getVocabWord(state.wordIds[state.index]);
    if (word == null) return null;
    final category = content
        .getVocabCategories()
        .where((c) => c.id == word.categoryId)
        .firstOrNull;
    final p = progress.getVocabProgress(word.id);
    return VocabWordViewState(
      id: word.id,
      term: word.term,
      gloss: word.gloss,
      mastery: masteryFor(p),
      pronunciation: word.pronunciation,
      plural: word.plural,
      cefrLevel: word.level.code,
      nepaliMeaning: word.resolvedNepali,
      englishMeaning: word.resolvedEnglish,
      exampleTerm: word.exampleTerm,
      exampleGloss: word.exampleGloss,
      exampleEn: word.exampleEn,
      categoryTitle: category?.title,
      saved: p.saved,
    );
  }

  FlashcardViewState? flashcardView() {
    final word = currentWord();
    if (word == null) return null;
    return FlashcardViewState(
      word: word,
      index: state.index,
      total: state.wordIds.length,
      revealed: state.revealed,
      direction: state.direction,
    );
  }

  List<OptionViewState> quizOptions() {
    final word = currentWord();
    if (word == null) return const [];
    if (_quizWordId != word.id) {
      final content = _ref.read(contentRepositoryProvider);
      final pool =
          content.getVocabWords().where((w) => w.id != word.id).toList()
            ..shuffle(_random);
      final distractors = pool.take(3).map((w) => w.gloss).toList();
      _quizOptionTexts = [word.gloss, ...distractors]..shuffle(_random);
      _quizWordId = word.id;
    }
    const letters = ['A', 'B', 'C', 'D'];
    final selectedIndex = state.selectedOptionId == null
        ? -1
        : state.selectedOptionId!.codeUnitAt(0) - 97;

    return [
      for (var i = 0; i < _quizOptionTexts.length; i++)
        OptionViewState(
          id: String.fromCharCode(97 + i),
          letter: letters[i],
          text: _quizOptionTexts[i],
          state: _optionState(
            _quizOptionTexts[i],
            word.gloss,
            selectedIndex >= 0 ? _quizOptionTexts[selectedIndex] : null,
          ),
        ),
    ];
  }

  AnswerVisualState _optionState(
    String text,
    String correctText,
    String? selectedText,
  ) {
    if (!state.revealed) {
      return text == selectedText
          ? AnswerVisualState.selected
          : AnswerVisualState.idle;
    }
    if (text == correctText) {
      return selectedText == correctText
          ? AnswerVisualState.correct
          : AnswerVisualState.correctNotChosen;
    }
    if (text == selectedText) return AnswerVisualState.incorrect;
    return AnswerVisualState.disabled;
  }

  Future<void> revealFlashcard() async {
    state = state.copyWith(revealed: true);
  }

  Future<void> rateFlashcard(bool knewIt) async {
    await _recordCurrent(knewIt);
    await _advance();
  }

  Future<void> selectQuizOption(String optionId) async {
    if (state.revealed) return;
    final word = currentWord();
    if (word == null) return;
    final selected = quizOptions().firstWhere((o) => o.id == optionId);
    final correct = selected.text == word.gloss;
    state = state.copyWith(
      selectedOptionId: optionId,
      revealed: true,
      lastSpellingCorrect: correct,
    );
    await _recordCurrent(correct);
  }

  Future<void> checkSpelling(String answer) async {
    if (state.revealed) return;
    final word = currentWord();
    if (word == null) return;
    final correct =
        answer.trim().toLowerCase() == word.term.trim().toLowerCase();
    state = state.copyWith(revealed: true, lastSpellingCorrect: correct);
    await _recordCurrent(correct);
  }

  Future<void> next() async {
    if (!state.revealed) return;
    await _advance();
  }

  Future<void> toggleDirection() async {
    state = state.copyWith(
      direction: state.direction == FlashcardDirection.termToGloss
          ? FlashcardDirection.glossToTerm
          : FlashcardDirection.termToGloss,
      revealed: false,
    );
  }

  Future<void> toggleSaveWord(String wordId) async {
    final progress = _ref.read(progressRepositoryProvider);
    final current = progress.getVocabProgress(wordId);
    await progress.saveVocabProgress(
      wordId,
      current.copyWith(saved: !current.saved),
    );
  }

  void finish() {
    state = state.copyWith(finished: true);
  }

  void clear() {
    state = const SkillsSessionState();
  }

  Future<void> _recordCurrent(bool correct) async {
    final word = currentWord();
    if (word == null) return;
    if (correct) _correctCount++;
    final progress = _ref.read(progressRepositoryProvider);
    final current = progress.getVocabProgress(word.id);
    await progress.saveVocabProgress(
      word.id,
      current.recordAnswer(isCorrect: correct),
    );
    await _ref.read(studyServiceProvider).recordSkillsActivity();
    _ref.read(progressEpochProvider.notifier).state++;
  }

  Future<void> _advance() async {
    if (state.index >= state.wordIds.length - 1) {
      state = state.copyWith(finished: true);
      return;
    }
    state = SkillsSessionState(
      mode: state.mode,
      wordIds: state.wordIds,
      index: state.index + 1,
      quizKind: state.quizKind,
      direction: state.direction,
    );
    _quizWordId = null;
    _quizOptionTexts = const [];
  }
}
