import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/answer_option.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/inset_list.dart';
import '../../../domain/listening/listening_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../skills/application/skills_audio.dart';

/// One listening scenario: play each line at normal or slow speed, optionally
/// read the transcript, then answer a comprehension question and fill the gap.
class ListeningScenarioPage extends ConsumerStatefulWidget {
  const ListeningScenarioPage({super.key, required this.scenarioId});

  final String scenarioId;

  @override
  ConsumerState<ListeningScenarioPage> createState() =>
      _ListeningScenarioPageState();
}

class _ListeningScenarioPageState extends ConsumerState<ListeningScenarioPage> {
  static const _letters = ['A', 'B', 'C', 'D'];

  bool _showTranscript = false;
  int? _questionChoice;
  int? _blankChoice;
  bool _resultAdShown = false;

  @override
  void deactivate() {
    stopAudio(ref);
    super.deactivate();
  }

  void _resetQuiz() {
    setState(() {
      _questionChoice = null;
      _blankChoice = null;
      _resultAdShown = false;
    });
  }

  Future<void> _pickChoice({int? question, int? blank}) async {
    final willFinish =
        (question ?? _questionChoice) != null &&
        (blank ?? _blankChoice) != null;
    if (willFinish && !_resultAdShown) {
      _resultAdShown = true;
      final purchased = ref.read(premiumServiceProvider).purchasedPremium;
      if (!purchased) {
        await ref.read(adServiceProvider).maybeShowResultAd();
      }
      if (!mounted) return;
    }
    setState(() {
      if (question != null) _questionChoice = question;
      if (blank != null) _blankChoice = blank;
    });
  }

  void _playLine(String text, {required bool slow}) {
    playTerm(ref, text, slow: slow);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final scenario = ref
        .watch(contentRepositoryProvider)
        .getListeningScenario(widget.scenarioId);

    return AppScaffold(
      title: scenario?.title ?? l.listenTitle,
      child: scenario == null
          ? Center(child: Text(l.listenEmpty))
          : _body(context, l, scenario),
    );
  }

  Widget _body(BuildContext context, AppL10n l, ListeningScenario scenario) {
    final c = context.colors;
    final question = scenario.questions.first;
    final blank = scenario.blank;
    final blankLine = scenario.lines[blank.lineIndex];
    final answered = _questionChoice != null && _blankChoice != null;
    final correctCount =
        (_questionChoice != null && question.isCorrect(_questionChoice!)
            ? 1
            : 0) +
        (_blankChoice != null && _blankChoice == blank.answerIndex ? 1 : 0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, AppSpace.s, 0, AppSpace.xxl),
      children: [
        Text(
          '${scenario.titleNepali}\n${scenario.level.code}',
          style: context.text.body.copyWith(color: c.textSecondary),
        ),
        AppSection(
          title: l.listenListenTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InsetGroup(
                children: [
                  for (var i = 0; i < scenario.lines.length; i++)
                    _LineRow(
                      line: scenario.lines[i],
                      showText: _showTranscript,
                      onPlay: (slow) =>
                          _playLine(scenario.lines[i].text, slow: slow),
                      playLabel: l.listenLineNormal,
                      slowLabel: l.listenLineSlow,
                    ),
                ],
              ),
              const Gap.s(),
              AppButton.ghost(
                label: _showTranscript
                    ? l.listenHideTranscript
                    : l.listenShowTranscript,
                icon: Icons.subtitles_outlined,
                onPressed: () =>
                    setState(() => _showTranscript = !_showTranscript),
              ),
            ],
          ),
        ),
        AppSection(
          title: l.listenQuestionTitle,
          child: _Quiz(
            prompt: question.prompt,
            promptNepali: question.promptNepali,
            verdict: _questionChoice == null
                ? null
                : question.isCorrect(_questionChoice!)
                ? l.listenCorrect
                : l.listenWrong,
            correct:
                _questionChoice != null && question.isCorrect(_questionChoice!),
            children: [
              for (var i = 0; i < question.options.length; i++)
                AnswerOption(
                  letter: _letters[i],
                  text:
                      question.options[i].en +
                      (question.options[i].ne.isEmpty
                          ? ''
                          : '\n${question.options[i].ne}'),
                  state: _stateFor(i, question.answerIndex, _questionChoice),
                  onTap: _questionChoice != null
                      ? null
                      : () => _pickChoice(question: i),
                ),
            ],
          ),
        ),
        AppSection(
          title: l.listenBlankTitle,
          child: _Quiz(
            prompt: _blankPrompt(
              blankLine,
              blank,
              answered: _blankChoice != null,
            ),
            promptNepali: blankLine.ne,
            verdict: _blankChoice == null
                ? null
                : _blankChoice == blank.answerIndex
                ? l.listenCorrect
                : '${l.listenWrong} · ${l.listenAnswerWas(blank.answer)}',
            correct: _blankChoice == blank.answerIndex,
            children: [
              for (var i = 0; i < blank.options.length; i++)
                AnswerOption(
                  letter: _letters[i],
                  text: blank.options[i],
                  state: _stateFor(i, blank.answerIndex, _blankChoice),
                  onTap: _blankChoice != null
                      ? null
                      : () => _pickChoice(blank: i),
                ),
            ],
          ),
        ),
        if (answered)
          AppSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.listenResult(correctCount, 2),
                  style: context.text.titleXL,
                ),
                const Gap.s(),
                AppButton.secondary(
                  label: l.listenTryAgain,
                  icon: Icons.refresh_rounded,
                  onPressed: _resetQuiz,
                ),
                const Gap.s(),
                AppButton.ghost(
                  label: l.listenAllScenarios,
                  icon: Icons.list_rounded,
                  onPressed: () => context.go(AppRoutes.skillsListening),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// The line with the missing word shown as a gap. Once answered, the whole
  /// sentence is shown.
  String _blankPrompt(
    ListeningLine line,
    ListeningBlank blank, {
    required bool answered,
  }) {
    return answered ? line.text : blank.gapped(line.text);
  }

  AnswerVisualState _stateFor(int index, int answerIndex, int? chosen) {
    if (chosen == null) return AnswerVisualState.idle;
    if (index == answerIndex) {
      return chosen == index
          ? AnswerVisualState.correct
          : AnswerVisualState.correctNotChosen;
    }
    if (index == chosen) return AnswerVisualState.incorrect;
    return AnswerVisualState.disabled;
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.line,
    required this.showText,
    required this.onPlay,
    required this.playLabel,
    required this.slowLabel,
  });

  final ListeningLine line;
  final bool showText;
  final ValueChanged<bool> onPlay;
  final String playLabel;
  final String slowLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.base,
        vertical: AppSpace.s,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: c.primarySoft,
            child: Text(
              line.speaker,
              style: context.text.labelSmall.copyWith(color: c.primary),
            ),
          ),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: showText
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.text, style: context.text.bodyStrong),
                      Text(
                        line.ne,
                        style: context.text.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      Text(
                        line.en,
                        style: context.text.bodySmall.copyWith(
                          color: c.textTertiary,
                        ),
                      ),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '•••',
                      style: context.text.body.copyWith(color: c.textTertiary),
                    ),
                  ),
          ),
          IconButton(
            tooltip: playLabel,
            icon: Icon(Icons.volume_up_rounded, color: c.primary),
            onPressed: () => onPlay(false),
          ),
          IconButton(
            tooltip: slowLabel,
            icon: Icon(Icons.slow_motion_video_rounded, color: c.primary),
            onPressed: () => onPlay(true),
          ),
        ],
      ),
    );
  }
}

class _Quiz extends StatelessWidget {
  const _Quiz({
    required this.prompt,
    required this.promptNepali,
    required this.children,
    required this.verdict,
    required this.correct,
  });

  final String prompt;
  final String promptNepali;
  final List<Widget> children;
  final String? verdict;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(prompt, style: context.text.question),
        if (promptNepali.isNotEmpty)
          Text(
            promptNepali,
            style: context.text.bodySmall.copyWith(color: c.textSecondary),
          ),
        const Gap.m(),
        ...children.expand((w) => [w, const Gap.s()]),
        if (verdict != null)
          Text(
            verdict!,
            style: context.text.bodyStrong.copyWith(
              color: correct ? c.success : c.error,
            ),
          ),
      ],
    );
  }
}
