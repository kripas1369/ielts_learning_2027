import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

/// Determinate progress bar. Always animates to its new value.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 6,
    this.color,
    this.trackColor,
  });

  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: AppRadius.pillAll,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: AppMotion.duration(context, AppMotion.slow),
        curve: AppMotion.standard,
        builder: (context, v, _) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          backgroundColor: trackColor ?? c.surfaceAlt,
          valueColor: AlwaysStoppedAnimation<Color>(color ?? c.primary),
        ),
      ),
    );
  }
}

/// Ring used sparingly: readiness and daily completion.
class RingProgress extends StatelessWidget {
  const RingProgress({
    super.key,
    required this.value,
    this.size = 96,
    this.stroke = 8,
    this.color,
    this.center,
  });

  final double value;
  final double size;
  final double stroke;
  final Color? color;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: AppMotion.duration(context, AppMotion.slow),
        curve: AppMotion.standard,
        builder: (context, v, _) => CustomPaint(
          painter: _RingPainter(
            value: v,
            stroke: stroke,
            color: color ?? c.primary,
            track: c.surfaceAlt,
          ),
          child: Center(child: center),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.stroke,
    required this.color,
    required this.track,
  });

  final double value;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final valuePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value,
      false,
      valuePaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}

/// One row of topic or category performance.
class StatBar extends StatelessWidget {
  const StatBar({
    super.key,
    required this.label,
    required this.percent,
    this.weak = false,
    this.detail,
    this.onTap,
  });

  final String label;
  final int percent;
  final bool weak;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = weak ? c.warning : c.primary;

    return Semantics(
      button: onTap != null,
      label: '$label, $percent%',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.smAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(label, style: context.text.body),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Text(
                      '$percent%',
                      style: context.text.bodyStrong.copyWith(color: color),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s),
                AppProgressBar(value: percent / 100, height: 6, color: color),
                if (detail != null) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    detail!,
                    style: context.text.caption.copyWith(
                      color: c.textTertiary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact labelled progress used inside the Today strip.
class MiniProgress extends StatelessWidget {
  const MiniProgress({
    super.key,
    required this.label,
    required this.done,
    required this.goal,
    this.color,
  });

  final String label;
  final int done;
  final int goal;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final value = goal == 0 ? 0.0 : done / goal;
    return Semantics(
      label: '$label $done / $goal',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: context.text.caption.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
                Text(
                  '$done/$goal',
                  style: context.text.labelSmall.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
            AppProgressBar(value: value, height: 5, color: color),
          ],
        ),
      ),
    );
  }
}
