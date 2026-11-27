import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

enum _ButtonKind { primary, secondary, ghost, destructive }

/// The only buttons in the product. Screens never build their own.
class AppButton extends StatefulWidget {
  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : _kind = _ButtonKind.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : _kind = _ButtonKind.secondary;

  const AppButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : _kind = _ButtonKind.ghost;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : _kind = _ButtonKind.destructive;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final _ButtonKind _kind;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = widget.onPressed != null && !widget.loading;

    late Color background;
    late Color foreground;
    switch (widget._kind) {
      case _ButtonKind.primary:
        background = _pressed ? c.primaryPressed : c.primary;
        foreground = c.onPrimary;
      case _ButtonKind.secondary:
        background = _pressed ? c.separator : c.primarySoft;
        foreground = c.primary;
      case _ButtonKind.ghost:
        background = _pressed ? c.surfaceAlt : Colors.transparent;
        foreground = c.primary;
      case _ButtonKind.destructive:
        background = _pressed ? c.errorSoft : c.errorSoft;
        foreground = c.error;
    }

    if (!enabled) {
      background = widget._kind == _ButtonKind.ghost
          ? Colors.transparent
          : c.surfaceAlt;
      foreground = c.textTertiary;
    }

    final child = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          ),
          const SizedBox(width: AppSpace.s),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 20, color: foreground),
          const SizedBox(width: AppSpace.s),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: context.text.label.copyWith(color: foreground),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: AppMotion.duration(context, AppMotion.fast),
          curve: AppMotion.standard,
          child: AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.fast),
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.l,
              vertical: AppSpace.m,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: AppRadius.mdAll,
            ),
            child: ExcludeSemantics(child: child),
          ),
        ),
      ),
    );
  }
}

/// Standard navigation icons so every screen uses the same back and close
/// controls.
abstract final class AppNavButton {
  static Widget back({required VoidCallback onPressed, String? label}) {
    return IconActionButton(
      icon: Icons.chevron_left_rounded,
      semanticLabel: label ?? 'Back',
      onPressed: onPressed,
      bordered: true,
    );
  }

  static Widget close({required VoidCallback onPressed, String? label}) {
    return IconActionButton(
      icon: Icons.close_rounded,
      semanticLabel: label ?? 'Close',
      onPressed: onPressed,
    );
  }
}

/// Circular icon control with a guaranteed 44pt hit area.
class IconActionButton extends StatefulWidget {
  const IconActionButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.active = false,
    this.tint,
    this.bordered = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool active;
  final Color? tint;
  final bool bordered;

  @override
  State<IconActionButton> createState() => _IconActionButtonState();
}

class _IconActionButtonState extends State<IconActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = widget.onPressed != null;
    final tone = widget.tint ?? (widget.active ? c.primary : c.textSecondary);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.active,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1,
          duration: AppMotion.duration(context, AppMotion.fast),
          curve: AppMotion.standard,
          child: AnimatedOpacity(
            opacity: enabled ? (_pressed ? 0.6 : 1) : 0.4,
            duration: AppMotion.duration(context, AppMotion.fast),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: widget.bordered
                      ? BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.separator),
                        )
                      : null,
                  alignment: Alignment.center,
                  child: Icon(
                    widget.icon,
                    size: widget.bordered ? 18 : 20,
                    color: tone,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
