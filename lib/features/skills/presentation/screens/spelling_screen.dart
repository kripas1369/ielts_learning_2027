import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/skills_view_state.dart';

/// Type what you hear. The hardest recall mode, so the feedback is the
/// gentlest: the correct spelling is always shown, with no scolding.
class SpellingScreen extends StatefulWidget {
  const SpellingScreen({
    super.key,
    required this.word,
    required this.index,
    required this.total,
    required this.revealed,
    required this.onCheck,
    required this.onNext,
    required this.onExit,
    required this.onPlayAudio,
    this.lastAnswerCorrect = false,
  });

  final VocabWordViewState word;
  final int index;
  final int total;
  final bool revealed;

  /// Called with the trimmed text the user typed.
  final ValueChanged<String> onCheck;
  final VoidCallback onNext;
  final VoidCallback onExit;
  final VoidCallback onPlayAudio;
  final bool lastAnswerCorrect;

  @override
  State<SpellingScreen> createState() => _SpellingScreenState();
}

class _SpellingScreenState extends State<SpellingScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void didUpdateWidget(covariant SpellingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word.id != widget.word.id) {
      _controller.clear();
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final pad = context.pagePadding;
    final isLast = widget.index == widget.total - 1;
    final tone = widget.lastAnswerCorrect ? c.success : c.warning;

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
                    onPressed: widget.onExit,
                  ),
                  Expanded(
                    child: Text(
                      '${widget.index + 1} / ${widget.total}',
                      textAlign: TextAlign.center,
                      style: context.text.labelSmall.copyWith(
                        color: c.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Balances the leading close button so counter stays centered.
                  const SizedBox(width: 44, height: 44),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: AppProgressBar(
                value: widget.total == 0
                    ? 0
                    : (widget.index + 1) / widget.total,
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
                      AppSpace.xxl,
                      pad,
                      AppSpace.xl,
                    ),
                    children: [
                      Center(
                        child: AudioIconButton(
                          available: widget.word.audioAvailable,
                          playing: false,
                          semanticLabel: l.listeningReplay,
                          onPressed: widget.onPlayAudio,
                          large: true,
                        ),
                      ),
                      const SizedBox(height: AppSpace.l),
                      Semantics(
                        header: true,
                        child: Text(
                          l.spellingPrompt,
                          style: context.text.question,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      TextField(
                        controller: _controller,
                        focusNode: _focus,
                        autofocus: true,
                        enabled: !widget.revealed,
                        textAlign: TextAlign.center,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.none,
                        style: context.text.titleXL,
                        onSubmitted: widget.revealed
                            ? null
                            : (value) => widget.onCheck(value.trim()),
                      ),
                      if (widget.revealed) ...[
                        const SizedBox(height: AppSpace.l),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              widget.lastAnswerCorrect
                                  ? Icons.check_circle_rounded
                                  : Icons.info_rounded,
                              size: 20,
                              color: tone,
                            ),
                            const SizedBox(width: AppSpace.s),
                            Flexible(
                              child: Text(
                                widget.lastAnswerCorrect
                                    ? l.questionVerdictCorrect
                                    : l.spellingCorrectIs(widget.word.term),
                                style: context.text.bodyStrong.copyWith(
                                  color: tone,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpace.s),
                        Text(
                          widget.word.gloss,
                          style: context.text.body.copyWith(
                            color: c.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            StickyActionBar(
              child: widget.revealed
                  ? AppButton.primary(
                      label: isLast ? l.actionFinish : l.actionNext,
                      onPressed: widget.onNext,
                    )
                  : AppButton.primary(
                      label: l.spellingCheck,
                      onPressed: () => widget.onCheck(_controller.text.trim()),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
