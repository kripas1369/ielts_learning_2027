import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';

/// Empty states are written like an adult wrote them: one respectful sentence
/// and, where useful, a way forward.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.l,
          vertical: AppSpace.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 26, color: c.textTertiary),
            ),
            const SizedBox(height: AppSpace.base),
            Text(
              title,
              style: context.text.headline,
              textAlign: TextAlign.center,
            ),
            if (body != null) ...[
              const SizedBox(height: AppSpace.s),
              Text(
                body!,
                style: context.text.body.copyWith(color: c.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpace.l),
              AppButton.secondary(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Calm error. Never a stack trace, never red panic.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.message,
    required this.retryLabel,
    this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      title: message,
      actionLabel: onRetry == null ? null : retryLabel,
      onAction: onRetry,
    );
  }
}

/// Placeholder block for list loading. Static when Reduce Motion is on.
class Skeleton extends StatefulWidget {
  const Skeleton({
    super.key,
    this.height = 16,
    this.width,
    this.radius = AppRadius.smAll,
  });

  const Skeleton.line({super.key, this.width})
      : height = 16,
        radius = AppRadius.smAll;

  const Skeleton.block({super.key, this.height = 72, this.width})
      : radius = AppRadius.lgAll;

  final double height;
  final double? width;
  final BorderRadius radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (AppMotion.reduced(context)) {
      return Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: c.surfaceAlt,
          borderRadius: widget.radius,
        ),
      );
    }
    return FadeTransition(
      opacity: Tween<double>(begin: 0.55, end: 1).animate(_controller),
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: c.surfaceAlt,
          borderRadius: widget.radius,
        ),
      ),
    );
  }
}

/// Loading placeholder for a list of rows.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpace.m),
            child: Skeleton.block(),
          ),
      ],
    );
  }
}

/// Quiet inline notice, used for the offline banner and disclaimers.
class InlineNotice extends StatelessWidget {
  const InlineNotice({
    super.key,
    required this.text,
    this.icon = Icons.info_outline,
    this.tone = AppBadgeToneLike.neutral,
  });

  final String text;
  final IconData icon;
  final AppBadgeToneLike tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      AppBadgeToneLike.neutral => (c.surfaceAlt, c.textSecondary),
      AppBadgeToneLike.warning => (c.warningSoft, c.warning),
      AppBadgeToneLike.info => (c.primarySoft, c.primary),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.mdAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Text(
              text,
              style: context.text.caption.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

enum AppBadgeToneLike { neutral, warning, info }
