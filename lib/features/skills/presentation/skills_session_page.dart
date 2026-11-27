import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../session/presentation/state/session_view_state.dart';
import '../application/skills_audio.dart';
import '../application/skills_session_controller.dart';
import 'skills_result_page.dart';
import 'screens/skills_dashboard_screen.dart';
import 'screens/flashcard_screen.dart';
import 'screens/spelling_screen.dart';
import 'screens/vocab_quiz_screen.dart';

class SkillsSessionPage extends ConsumerStatefulWidget {
  const SkillsSessionPage({super.key, required this.mode, this.categoryId});

  final SkillsMode mode;
  final String? categoryId;

  @override
  ConsumerState<SkillsSessionPage> createState() => _SkillsSessionPageState();
}

class _SkillsSessionPageState extends ConsumerState<SkillsSessionPage> {
  int? _lastAutoplayIndex;
  bool _lastRevealed = false;
  var _handlingFinish = false;

  @override
  void deactivate() {
    stopAudio(ref);
    super.deactivate();
  }

  void _playWord(String id) {
    final word = ref.read(contentRepositoryProvider).getVocabWord(id);
    if (word != null) playTerm(ref, word.term);
  }

  Future<void> _onReveal() async {
    await ref.read(skillsSessionControllerProvider.notifier).revealFlashcard();
    final word = ref
        .read(skillsSessionControllerProvider.notifier)
        .currentWord();
    if (word != null) {
      await maybeAutoplay(ref, word.term);
    }
  }

  void _maybeAutoplayForSession(SkillsSessionState session) {
    if (!session.isActive) return;
    final controller = ref.read(skillsSessionControllerProvider.notifier);
    final word = controller.currentWord();
    if (word == null) return;

    final indexChanged = _lastAutoplayIndex != session.index;
    if (indexChanged) {
      _lastAutoplayIndex = session.index;
      _lastRevealed = session.revealed;
      if (widget.mode == SkillsMode.listening ||
          widget.mode == SkillsMode.spelling) {
        maybeAutoplay(ref, word.term);
      }
      return;
    }

    if (!session.revealed || _lastRevealed) return;
    _lastRevealed = true;
    maybeAutoplay(ref, word.term);
  }

  Future<void> _finishToResult(SkillsSessionState session) async {
    if (!context.mounted) return;
    stopAudio(ref);

    final controller = ref.read(skillsSessionControllerProvider.notifier);
    final l = AppL10n.of(context);
    final showAds = ref.read(premiumServiceProvider).showAds();
    final total = session.wordIds.length;
    final correct = controller.correctCount.clamp(0, total);
    final incorrect = (total - correct).clamp(0, total);
    final streak = ref.read(studyServiceProvider).loadMeta().currentStreak;

    // Ad first — then result page (never soft-lock if ad fails).
    if (showAds) {
      await ref.read(adServiceProvider).maybeShowResultAd();
    }
    if (!mounted) return;

    ref.read(skillsResultProvider.notifier).state = SessionResultViewState(
      title: l.resultTitleVocab,
      congratulation: total > 0 && correct / total >= 0.8
          ? l.congrats4
          : l.congrats2,
      correct: correct,
      incorrect: incorrect,
      total: total,
      wordsPracticed: total,
      streakDays: streak > 0 ? streak : null,
      adVisible: showAds,
    );

    controller.clear();
    if (!mounted) return;
    context.pushReplacement(AppRoutes.skillsResult);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(skillsSessionControllerProvider);
    final controller = ref.read(skillsSessionControllerProvider.notifier);

    if (session.mode != widget.mode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.start(widget.mode, categoryId: widget.categoryId);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (session.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _maybeAutoplayForSession(session);
      });
    }

    if (session.finished && !_handlingFinish) {
      _handlingFinish = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _finishToResult(session);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!session.isActive && !session.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          stopAudio(ref);
          controller.clear();
          context.pop();
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return switch (widget.mode) {
      SkillsMode.flashcards ||
      SkillsMode.smartReview ||
      SkillsMode.myWords ||
      SkillsMode.difficult => FlashcardScreen(
        state: controller.flashcardView()!,
        onReveal: _onReveal,
        onRate: controller.rateFlashcard,
        onExit: () {
          stopAudio(ref);
          context.pop();
        },
        onPlayAudio: _playWord,
        onToggleDirection: controller.toggleDirection,
      ),
      SkillsMode.quiz || SkillsMode.listening => VocabQuizScreen(
        kind: session.quizKind,
        word: controller.currentWord()!,
        options: controller.quizOptions(),
        index: session.index,
        total: session.wordIds.length,
        revealed: session.revealed,
        onSelectOption: controller.selectQuizOption,
        onNext: controller.next,
        onExit: () {
          stopAudio(ref);
          context.pop();
        },
        onPlayAudio: () {
          final word = controller.currentWord();
          if (word != null) playTerm(ref, word.term);
        },
      ),
      SkillsMode.spelling => SpellingScreen(
        word: controller.currentWord()!,
        index: session.index,
        total: session.wordIds.length,
        revealed: session.revealed,
        onCheck: controller.checkSpelling,
        onNext: controller.next,
        onExit: () {
          stopAudio(ref);
          context.pop();
        },
        onPlayAudio: () {
          final word = controller.currentWord();
          if (word != null) playTerm(ref, word.term);
        },
        lastAnswerCorrect: session.lastSpellingCorrect,
      ),
      SkillsMode.phrases => Scaffold(
        body: Center(child: Text(AppL10n.of(context).emptySearchTitle)),
      ),
    };
  }
}
