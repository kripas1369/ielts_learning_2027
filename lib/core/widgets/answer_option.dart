import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

enum AnswerVisualState {
  /// Nothing chosen yet.
  idle,

  /// Chosen, correctness not revealed (exam mode, or before submitting).
  selected,

  /// Revealed and right.
  correct,

  /// Revealed and wrong.
  incorrect,

  /// Revealed as the right answer, but the user picked something else.
  correctNotChosen,

  /// Not selectable.
  disabled,
}

/// A single answer. Correctness is never signalled by colour alone: every
/// revealed state carries an icon and an accessible description too.
class AnswerOption extends StatefulWidget {
  const AnswerOption({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
    this.stateDescription,
  });

  final String letter;
  final String text;
  final AnswerVisualState state;
  final VoidCallback? onTap;

  /// Localized wording appended to the semantics label, e.g. "correct answer".
  final String? stateDescription;

  @override
  State<AnswerOption> createState() => _AnswerOptionState();
}

class _AnswerOptionState extends State<AnswerOption>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  bool _pressed = false;

  @override
  void didUpdateWidget(covariant AnswerOption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state == widget.state) return;
    if (AppMotion.reduced(context)) return;
    if (widget.state == AnswerVisualState.correct ||
        widget.state == AnswerVisualState.incorrect) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = widget.onTap != null;

    late final Color background;
    late final Color border;
    late final Color foreground;
    double borderWidth = 1;
    IconData? icon;

    switch (widget.state) {
      case AnswerVisualState.idle:
        background = _pressed ? c.surfaceAlt : c.surface;
        border = c.separator;
        foreground = c.textPrimary;
      case AnswerVisualState.selected:
        background = c.primarySoft;
        border = c.primary;
        borderWidth = 2;
        foreground = c.textPrimary;
        icon = Icons.radio_button_checked;
      case AnswerVisualState.correct:
        background = c.successSoft;
        border = c.success;
        borderWidth = 2;
        foreground = c.textPrimary;
        icon = Icons.check_circle;
      case AnswerVisualState.incorrect:
        background = c.errorSoft;
        border = c.error;
        borderWidth = 2;
        foreground = c.textPrimary;
        icon = Icons.cancel;
      case AnswerVisualState.correctNotChosen:
        background = c.surface;
        border = c.success;
        borderWidth = 2;
        foreground = c.textPrimary;
        icon = Icons.check_circle_outline;
      case AnswerVisualState.disabled:
        background = c.surface;
        border = c.separator;
        foreground = c.textTertiary;
    }

    final iconColor = switch (widget.state) {
      AnswerVisualState.correct ||
      AnswerVisualState.correctNotChosen => c.success,
      AnswerVisualState.incorrect => c.error,
      _ => c.primary,
    };

    final body = AnimatedContainer(
      duration: AppMotion.duration(context, AppMotion.fast),
      curve: AppMotion.standard,
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.base,
        vertical: AppSpace.base,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: border, width: borderWidth),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _LetterBadge(letter: widget.letter, state: widget.state),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: Text(
              widget.text,
              style: context.text.body.copyWith(color: foreground),
              // Skills compounds are long: wrap, never truncate.
              softWrap: true,
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: AppSpace.s),
            Icon(icon, size: 22, color: iconColor),
          ],
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      selected: widget.state == AnswerVisualState.selected,
      label: [
        widget.letter,
        widget.text,
        if (widget.stateDescription != null) widget.stateDescription!,
      ].join('. '),
      child: ExcludeSemantics(
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.value;
              if (widget.state == AnswerVisualState.correct) {
                // A single confirming pulse: 1.00 → 1.02 → 1.00
                final scale = 1 + math.sin(t * math.pi) * 0.02;
                return Transform.scale(scale: scale, child: child);
              }
              if (widget.state == AnswerVisualState.incorrect) {
                // One short shake, decaying.
                final dx = math.sin(t * math.pi * 3) * 4 * (1 - t);
                return Transform.translate(
                  offset: Offset(dx, 0),
                  child: child,
                );
              }
              return child!;
            },
            child: body,
          ),
        ),
      ),
    );
  }
}

class _LetterBadge extends StatelessWidget {
  const _LetterBadge({required this.letter, required this.state});

  final String letter;
  final AnswerVisualState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (state) {
      AnswerVisualState.selected => (c.primary, c.onPrimary),
      AnswerVisualState.correct ||
      AnswerVisualState.correctNotChosen => (c.success, Colors.white),
      AnswerVisualState.incorrect => (c.error, Colors.white),
      AnswerVisualState.disabled => (c.surfaceAlt, c.textTertiary),
      AnswerVisualState.idle => (c.surfaceAlt, c.textSecondary),
    };

    return AnimatedContainer(
      duration: AppMotion.duration(context, AppMotion.fast),
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        letter,
        style: context.text.labelSmall.copyWith(color: fg, fontSize: 13),
      ),
    );
  }
}
