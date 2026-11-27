import 'package:flutter/material.dart';

import '../core/config/app_flags.dart';
import '../core/config/premium_access.dart';
import '../core/widgets/answer_option.dart';
import '../core/widgets/indicators.dart';
import '../core/widgets/misc.dart';
import '../core/widgets/sheets.dart';
import '../features/skills/presentation/screens/flashcard_screen.dart';
import '../features/skills/presentation/screens/spelling_screen.dart';
import '../features/skills/presentation/screens/vocab_quiz_screen.dart';
import '../features/skills/presentation/state/skills_view_state.dart';
import '../features/mock/presentation/screens/mock_result_screen.dart';
import '../features/session/presentation/screens/question_screen.dart';
import '../features/session/presentation/screens/report_sheet.dart';
import '../features/session/presentation/screens/session_result_screen.dart';
import '../features/session/presentation/state/session_view_state.dart';
import '../l10n/app_localizations.dart';

/// Playable practice or exam session driven by fixtures, so the interaction
/// design can be judged before the engine exists.
class DemoQuestionSession extends StatefulWidget {
  const DemoQuestionSession({
    super.key,
    this.mode = SessionMode.practice,
    this.adVisible,
  });

  final SessionMode mode;

  /// When null, ads follow [AppFlags.fullFreeForTesting].
  final bool? adVisible;

  @override
  State<DemoQuestionSession> createState() => _DemoQuestionSessionState();
}

class _DemoQuestionSessionState extends State<DemoQuestionSession> {
  final List<QuestionViewState> _deck = SessionFixtures.deck();
  final Duration _remaining = const Duration(minutes: 45);
  final Set<int> _answeredIndices = {};
  int _index = 0;
  int _correct = 0;
  int _answered = 0;

  bool get _isExam => widget.mode == SessionMode.exam;

  bool get _showAds =>
      widget.adVisible ?? PremiumAccess.showAds(purchasedPremium: false);

  void _select(String optionId) {
    final question = _deck[_index];
    final correctId = question.options.first.id;
    final isCorrect = optionId == correctId;

    final options = question.options.map((option) {
      if (_isExam) {
        return option.copyWith(
          state: option.id == optionId
              ? AnswerVisualState.selected
              : AnswerVisualState.idle,
        );
      }
      if (option.id == optionId) {
        return option.copyWith(
          state: isCorrect
              ? AnswerVisualState.correct
              : AnswerVisualState.incorrect,
        );
      }
      if (option.id == correctId) {
        return option.copyWith(state: AnswerVisualState.correctNotChosen);
      }
      return option.copyWith(state: AnswerVisualState.disabled);
    }).toList();

    if (isCorrect) {
      AppHaptics.success();
    } else {
      AppHaptics.error();
    }

    setState(() {
      if (isCorrect) _correct++;
      if (_answeredIndices.add(_index)) _answered++;
      _deck[_index] = question.copyWith(
        options: options,
        revealed: !_isExam,
        isCorrect: isCorrect,
      );
    });
  }

  void _next() {
    if (_index < _deck.length - 1) {
      setState(() => _index++);
      return;
    }
    _finish();
  }

  void _finish() {
    final total = _deck.length;
    if (_isExam) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => MockResultScreen(
            mockTitle: AppL10n.of(context).mockHubTitle,
            correct: _correct,
            incorrect: _answered - _correct,
            unanswered: total - _answered,
            total: total,
            timeUsed: const Duration(minutes: 32, seconds: 14),
            band: _correct / total >= 0.8
                ? ReadinessBand.strong
                : ReadinessBand.keepPracticing,
            breakdown: SessionFixtures.result.breakdown,
            previousBestPercent: 76,
            onReviewAnswers: () {},
            onRetake: () {},
            onDone: () => Navigator.of(context).pop(),
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) {
          final l = AppL10n.of(context);
          return SessionResultScreen(
            state: SessionResultViewState(
              title: l.resultTitlePractice,
              congratulation: l.congrats4,
              correct: _correct,
              incorrect: total - _correct,
              total: total,
              streakDays: 6,
              breakdown: SessionFixtures.result.breakdown,
              weakestTopic: SessionFixtures.result.weakestTopic,
              adVisible: _showAds,
            ),
            onDone: () => Navigator.of(context).pop(),
            onReviewAnswers: () {},
            onPracticeWeakTopic: () {},
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return QuestionScreen(
      state: SessionViewState(
        title: l.practiceHubTitle,
        index: _index,
        total: _deck.length,
        question: _deck[_index],
        mode: widget.mode,
        timeRemaining: _isExam ? _remaining : null,
        adVisible: _showAds,
        canGoBack: _isExam,
        answeredCount: _answered,
      ),
      onSelectOption: _select,
      onNext: _next,
      onPrevious: _isExam && _index > 0
          ? () => setState(() => _index--)
          : null,
      onExit: () => Navigator.of(context).pop(),
      onToggleBookmark: () => setState(() {
        _deck[_index] = _deck[_index].copyWith(
          bookmarked: !_deck[_index].bookmarked,
        );
      }),
      onAddNote: () => showAppSheet<void>(
        context: context,
        title: l.questionNoteTitle,
        child: NoteSheetBody(
          initialValue: '',
          hint: l.questionAddNote,
          saveLabel: l.actionSave,
          onSave: (_) => setState(() {
            _deck[_index] = _deck[_index].copyWith(hasNote: true);
          }),
        ),
      ),
      onReport: () => showReportSheet(context: context, onSubmit: (_) {}),
      onPlayAudio: () => AppHaptics.select(),
      onSubmitExam: _finish,
    );
  }
}

/// Playable flashcard run.
class DemoFlashcards extends StatefulWidget {
  const DemoFlashcards({super.key});

  @override
  State<DemoFlashcards> createState() => _DemoFlashcardsState();
}

class _DemoFlashcardsState extends State<DemoFlashcards> {
  final List<VocabWordViewState> _deck = SkillsFixtures.deck;
  int _index = 0;
  bool _revealed = false;
  FlashcardDirection _direction = FlashcardDirection.termToGloss;

  @override
  Widget build(BuildContext context) {
    return FlashcardScreen(
      state: FlashcardViewState(
        word: _deck[_index],
        index: _index,
        total: _deck.length,
        revealed: _revealed,
        direction: _direction,
      ),
      onReveal: () => setState(() => _revealed = true),
      onRate: (_) {
        if (_index >= _deck.length - 1) {
          showVocabResult(
            context: context,
            correct: _deck.length,
            total: _deck.length,
          );
          return;
        }
        setState(() {
          _index++;
          _revealed = false;
        });
      },
      onExit: () => Navigator.of(context).pop(),
      onPlayAudio: (_) => AppHaptics.select(),
      onToggleDirection: () => setState(() {
        _direction = _direction == FlashcardDirection.termToGloss
            ? FlashcardDirection.glossToTerm
            : FlashcardDirection.termToGloss;
        _revealed = false;
      }),
    );
  }
}

/// Playable spelling drill.
class DemoSpelling extends StatefulWidget {
  const DemoSpelling({super.key});

  @override
  State<DemoSpelling> createState() => _DemoSpellingState();
}

class _DemoSpellingState extends State<DemoSpelling> {
  final List<VocabWordViewState> _deck = SkillsFixtures.deck;
  int _index = 0;
  bool _revealed = false;
  bool _correct = false;
  int _score = 0;

  @override
  Widget build(BuildContext context) {
    return SpellingScreen(
      word: _deck[_index],
      index: _index,
      total: _deck.length,
      revealed: _revealed,
      lastAnswerCorrect: _correct,
      onCheck: (value) {
        final right =
            value.toLowerCase() == _deck[_index].term.toLowerCase();
        right ? AppHaptics.success() : AppHaptics.error();
        setState(() {
          _revealed = true;
          _correct = right;
          if (right) _score++;
        });
      },
      onNext: () {
        if (_index >= _deck.length - 1) {
          showVocabResult(
            context: context,
            correct: _score,
            total: _deck.length,
          );
          return;
        }
        setState(() {
          _index++;
          _revealed = false;
          _correct = false;
        });
      },
      onExit: () => Navigator.of(context).pop(),
      onPlayAudio: AppHaptics.select,
    );
  }
}

/// Skills runs end on the shared result screen, reporting words practised
/// rather than questions answered.
void showVocabResult({
  required BuildContext context,
  required int correct,
  required int total,
}) {
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (context) {
        final l = AppL10n.of(context);
        return SessionResultScreen(
          state: SessionResultViewState(
            title: l.resultTitleVocab,
            congratulation: l.congrats2,
            correct: correct,
            incorrect: total - correct,
            total: total,
            wordsPracticed: total,
            streakDays: 6,
          ),
          onDone: () => Navigator.of(context).pop(),
        );
      },
    ),
  );
}

/// Playable vocabulary or listening quiz.
class DemoVocabQuiz extends StatefulWidget {
  const DemoVocabQuiz({super.key, this.kind = VocabQuizKind.meaning});

  final VocabQuizKind kind;

  @override
  State<DemoVocabQuiz> createState() => _DemoVocabQuizState();
}

class _DemoVocabQuizState extends State<DemoVocabQuiz> {
  final List<VocabWordViewState> _deck = SkillsFixtures.deck;
  int _index = 0;
  bool _revealed = false;
  String? _selectedId;
  int _correct = 0;

  List<OptionViewState> _options() {
    final word = _deck[_index];
    final distractors = _deck
        .where((w) => w.id != word.id)
        .map((w) => w.gloss)
        .take(3)
        .toList();
    final answers = [word.gloss, ...distractors];
    const letters = ['A', 'B', 'C', 'D'];

    return [
      for (var i = 0; i < answers.length; i++)
        OptionViewState(
          id: 'opt_$i',
          letter: letters[i],
          text: answers[i],
          state: !_revealed
              ? AnswerVisualState.idle
              : i == 0
              ? AnswerVisualState.correct
              : (_selectedId == 'opt_$i'
                    ? AnswerVisualState.incorrect
                    : AnswerVisualState.disabled),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return VocabQuizScreen(
      kind: widget.kind,
      word: _deck[_index],
      options: _options(),
      index: _index,
      total: _deck.length,
      revealed: _revealed,
      onSelectOption: (id) {
        AppHaptics.select();
        setState(() {
          _selectedId = id;
          _revealed = true;
          if (id == 'opt_0') _correct++;
        });
      },
      onNext: () {
        if (_index >= _deck.length - 1) {
          showVocabResult(
            context: context,
            correct: _correct,
            total: _deck.length,
          );
          return;
        }
        setState(() {
          _index++;
          _revealed = false;
          _selectedId = null;
        });
      },
      onExit: () => Navigator.of(context).pop(),
      onPlayAudio: AppHaptics.select,
      adVisible: PremiumAccess.showAds(purchasedPremium: false),
    );
  }
}
