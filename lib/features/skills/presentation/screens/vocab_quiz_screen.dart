import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/answer_option.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../session/presentation/state/session_view_state.dart';
import '../state/skills_view_state.dart';

enum VocabQuizKind { meaning, reverse, listening }

/// Vocabulary quiz, listening quiz and reverse quiz share one screen: the only
/// difference is what the prompt shows.
class VocabQuizScreen extends StatelessWidget {
  const VocabQuizScreen({
    super.key,
    required this.kind,
    required this.word,
    required this.options,
    required this.index,
    required this.total,
    required this.revealed,
    required this.onSelectOption,
    required this.onNext,
    required this.onExit,
    required this.onPlayAudio,
    this.adVisible = false,
  });

  final VocabQuizKind kind;
  final VocabWordViewState word;
  final List<OptionViewState> options;
  final int index;
  final int total;
  final bool revealed;
  final ValueChanged<String> onSelectOption;
  final VoidCallback onNext;
  final VoidCallback onExit;
  final VoidCallback onPlayAudio;
  final bool adVisible;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final pad = context.pagePadding;
    final isLast = index == total - 1;

    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                pad - AppSpace.s,
                AppSpace.xs,
                pad - AppSpace.s,
                AppSpace.s,
              ),
              child: Row(
                children: [
                  IconActionButton(
                    icon: Icons.close_rounded,
                    semanticLabel: l.actionClose,
                    onPressed: onExit,
                  ),
                  Expanded(
                    child: Text(
                      l.questionProgress(index + 1, total),
                      textAlign: TextAlign.center,
                      style: context.text.labelSmall.copyWith(
                        color: c.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Balances the leading IconActionButton so the title
                  // stays visually centered.
                  const SizedBox(width: 44, height: 44),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: AppProgressBar(
                value: total == 0 ? 0 : (index + 1) / total,
                height: 4,
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpace.maxReadingWidth,
                  ),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      pad,
                      AppSpace.xl,
                      pad,
                      AppSpace.xxl,
                    ),
                    children: [
                      _Prompt(kind: kind, word: word, onPlayAudio: onPlayAudio),
                      const SizedBox(height: AppSpace.xl),
                      for (final option in options)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.m),
                          child: AnswerOption(
                            letter: option.letter,
                            text: option.text,
                            state: option.state,
                            onTap: revealed
                                ? null
                                : () => onSelectOption(option.id),
                          ),
                        ),
                      if (revealed && word.exampleTerm != null) ...[
                        const SizedBox(height: AppSpace.s),
                        Container(
                          padding: const EdgeInsets.all(AppSpace.base),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: AppRadius.lgAll,
                            border: Border.all(color: c.separator),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                word.exampleTerm!,
                                style: context.text.bodyStrong,
                              ),
                              if (word.exampleGloss != null) ...[
                                const SizedBox(height: AppSpace.xs),
                                Text(
                                  word.exampleGloss!,
                                  style: context.text.body.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            StickyActionBar(
              above: AdBannerSlot(visible: adVisible),
              child: AppButton.primary(
                label: isLast ? l.actionFinish : l.actionNext,
                onPressed: revealed ? onNext : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({
    required this.kind,
    required this.word,
    required this.onPlayAudio,
  });

  final VocabQuizKind kind;
  final VocabWordViewState word;
  final VoidCallback onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    if (kind == VocabQuizKind.listening) {
      return Column(
        children: [
          AudioIconButton(
            available: true,
            playing: false,
            semanticLabel: l.listeningReplay,
            onPressed: onPlayAudio,
            large: true,
          ),
          const SizedBox(height: AppSpace.base),
          Text(
            l.listeningPrompt,
            style: context.text.question,
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    final prompt = kind == VocabQuizKind.meaning
        ? l.quizPrompt(word.term)
        : l.quizPromptReverse(word.gloss);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(prompt, style: context.text.question),
        ),
        if (kind == VocabQuizKind.meaning && word.pronunciation != null) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            word.pronunciation!,
            style: context.text.caption.copyWith(color: c.textTertiary),
          ),
        ],
      ],
    );
  }
}
