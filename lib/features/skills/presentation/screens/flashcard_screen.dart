import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/skills_view_state.dart';

/// Flashcards with a real card flip. Self-rating drives the review schedule.
class FlashcardScreen extends StatelessWidget {
  const FlashcardScreen({
    super.key,
    required this.state,
    required this.onReveal,
    required this.onRate,
    required this.onExit,
    required this.onPlayAudio,
    this.onToggleDirection,
  });

  final FlashcardViewState state;
  final VoidCallback onReveal;

  /// True when the user says they knew it.
  final ValueChanged<bool> onRate;
  final VoidCallback onExit;
  final ValueChanged<String> onPlayAudio;
  final VoidCallback? onToggleDirection;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final word = state.word;
    final termFirst = state.direction == FlashcardDirection.termToGloss;
    final pad = context.pagePadding;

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
                      '${state.index + 1} / ${state.total}',
                      textAlign: TextAlign.center,
                      style: context.text.labelSmall.copyWith(
                        color: c.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconActionButton(
                    icon: Icons.swap_horiz_rounded,
                    semanticLabel: l.flashcardDirection,
                    onPressed: onToggleDirection,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: AppProgressBar(value: state.progress, height: 4),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(pad),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpace.maxReadingWidth,
                    ),
                    child: _FlipCard(
                      revealed: state.revealed,
                      onTap: state.revealed ? null : onReveal,
                      front: FlashcardFace(
                        headword: termFirst ? word.term : word.gloss,
                        secondary: termFirst
                            ? (word.cefrLevel != null
                                  ? word.cefrLevel!
                                  : (word.pronunciation?.isNotEmpty == true
                                        ? word.pronunciation
                                        : null))
                            : null,
                        hint: l.flashcardShowAnswer,
                      ),
                      back: FlashcardFace(
                        headword: termFirst ? word.gloss : word.term,
                        secondary: [
                          if (termFirst) word.term,
                          if (word.plural != null && word.plural!.isNotEmpty)
                            'Pl. ${word.plural}',
                        ].where((s) => s.isNotEmpty).join(' · '),
                        example: [
                          if (word.exampleTerm != null &&
                              word.exampleTerm!.isNotEmpty)
                            word.exampleTerm!,
                          if (word.exampleGloss != null &&
                              word.exampleGloss!.isNotEmpty)
                            word.exampleGloss!,
                        ].join('\n'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (word.audioAvailable)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.base),
                child: AudioIconButton(
                  available: true,
                  playing: false,
                  semanticLabel: l.wordListen,
                  onPressed: () => onPlayAudio(word.id),
                ),
              ),
            StickyActionBar(
              child: state.revealed
                  ? Row(
                      children: [
                        Expanded(
                          child: AppButton.secondary(
                            label: l.flashcardDontKnow,
                            onPressed: () => onRate(false),
                          ),
                        ),
                        const SizedBox(width: AppSpace.m),
                        Expanded(
                          child: AppButton.primary(
                            label: l.flashcardKnow,
                            onPressed: () => onRate(true),
                          ),
                        ),
                      ],
                    )
                  : AppButton.primary(
                      label: l.flashcardShowAnswer,
                      onPressed: onReveal,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.revealed,
    required this.front,
    required this.back,
    this.onTap,
  });

  final bool revealed;
  final Widget front;
  final Widget back;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return GestureDetector(onTap: onTap, child: revealed ? back : front);
    }

    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: revealed ? 1 : 0),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
        builder: (context, t, _) {
          final angle = t * math.pi;
          final showBack = t > 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: back,
                  )
                : front,
          );
        },
      ),
    );
  }
}
