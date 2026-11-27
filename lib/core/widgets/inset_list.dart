import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

/// Grouped inset list container. The workhorse for settings, topics,
/// categories and mode pickers.
class InsetGroup extends StatelessWidget {
  const InsetGroup({super.key, required this.children, this.header});

  final List<Widget> children;
  final String? header;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpace.xs,
              bottom: AppSpace.s,
            ),
            child: Text(
              header!.toUpperCase(),
              style: context.text.labelSmall.copyWith(
                color: c.textTertiary,
                letterSpacing: 0.6,
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: c.separator),
          ),
          child: ClipRRect(
            borderRadius: AppRadius.lgAll,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i != children.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(left: AppSpace.base),
                      child: Divider(height: 1, color: c.separator),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A single row inside an [InsetGroup].
class InsetRow extends StatelessWidget {
  const InsetRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconTint,
    this.trailing,
    this.value,
    this.locked = false,
    this.lockLabel,
    this.destructive = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconTint;

  /// Custom trailing widget. Ignored when [value] is provided.
  final Widget? trailing;

  /// Right-aligned value text, followed by a chevron when tappable.
  final String? value;
  final bool locked;

  /// Localized label for the lock chip, supplied by the screen.
  final String? lockLabel;
  final bool destructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final titleColor = destructive ? c.error : c.textPrimary;

    Widget? trailingWidget = trailing;
    if (trailingWidget == null) {
      if (locked) {
        trailingWidget = _LockChip(label: lockLabel ?? '');
      } else if (value != null) {
        trailingWidget = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                value!,
                style: context.text.body.copyWith(color: c.textSecondary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: AppSpace.xs),
              Icon(Icons.chevron_right, size: 20, color: c.textTertiary),
            ],
          ],
        );
      } else if (onTap != null) {
        trailingWidget = Icon(
          Icons.chevron_right,
          size: 20,
          color: c.textTertiary,
        );
      }
    }

    return Semantics(
      button: onTap != null,
      label: subtitle == null ? title : '$title. $subtitle',
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.base,
                  vertical: AppSpace.m,
                ),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: 22,
                        color: iconTint ??
                            (destructive ? c.error : c.textSecondary),
                      ),
                      const SizedBox(width: AppSpace.m),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: context.text.body.copyWith(
                              color: titleColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              subtitle!,
                              style: context.text.caption.copyWith(
                                color: c.textTertiary,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailingWidget != null) ...[
                      const SizedBox(width: AppSpace.m),
                      trailingWidget,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LockChip extends StatelessWidget {
  const _LockChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 13, color: c.primary),
          if (label.isNotEmpty) ...[
            const SizedBox(width: AppSpace.xs),
            Text(
              label,
              style: context.text.labelSmall.copyWith(color: c.primary),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small pill used for premium status and inline tags.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.icon,
    this.tone = AppBadgeTone.primary,
  });

  final String label;
  final IconData? icon;
  final AppBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      AppBadgeTone.primary => (c.primarySoft, c.primary),
      AppBadgeTone.success => (c.successSoft, c.success),
      AppBadgeTone.warning => (c.warningSoft, c.warning),
      AppBadgeTone.neutral => (c.surfaceAlt, c.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: AppSpace.xs),
          ],
          Text(label, style: context.text.labelSmall.copyWith(color: fg)),
        ],
      ),
    );
  }
}

enum AppBadgeTone { primary, success, warning, neutral }
