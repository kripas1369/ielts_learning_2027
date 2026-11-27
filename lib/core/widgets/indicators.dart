import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import 'progress.dart';

/// Adult streak indicator. One small flame, never a fireworks show.
class StreakPill extends StatefulWidget {
  const StreakPill({
    super.key,
    required this.days,
    required this.label,
    this.justIncremented = false,
    this.compact = false,
  });

  final int days;
  final String label;

  /// Pulses exactly once, and only when the streak actually changed today.
  final bool justIncremented;
  final bool compact;

  @override
  State<StreakPill> createState() => _StreakPillState();
}

class _StreakPillState extends State<StreakPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void initState() {
    super.initState();
    if (widget.justIncremented) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !AppMotion.reduced(context)) _controller.forward();
      });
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
    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? AppSpace.s : AppSpace.m,
        vertical: AppSpace.xs + 2,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: c.separator),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 15,
            color: c.primary,
          ),
          const SizedBox(width: AppSpace.xs),
          Text(
            widget.compact ? '${widget.days}' : widget.label,
            style: context.text.labelSmall.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );

    return Semantics(
      label: widget.label,
      child: ExcludeSemantics(
        child: ScaleTransition(
          scale: Tween<double>(begin: 1, end: 1.06).animate(
            CurvedAnimation(
              parent: _controller,
              curve: Curves.easeOut,
              reverseCurve: Curves.easeIn,
            ),
          ),
          child: pill,
        ),
      ),
    );
  }
}

enum ReadinessBand { strong, keepPracticing, morePractice }

/// Readiness with a mandatory, always-visible caveat.
class ReadinessMeter extends StatelessWidget {
  const ReadinessMeter({
    super.key,
    required this.percent,
    required this.band,
    required this.bandLabel,
    required this.disclaimer,
    required this.title,
    this.onTap,
  });

  final int percent;
  final ReadinessBand band;
  final String bandLabel;
  final String disclaimer;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (color, icon) = switch (band) {
      ReadinessBand.strong => (c.success, Icons.trending_up_rounded),
      ReadinessBand.keepPracticing => (c.warning, Icons.timelapse_rounded),
      ReadinessBand.morePractice => (c.error, Icons.priority_high_rounded),
    };

    return Semantics(
      button: onTap != null,
      label: '$title $percent%. $bandLabel. $disclaimer',
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          borderRadius: AppRadius.lgAll,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.lgAll,
            child: Container(
              padding: const EdgeInsets.all(AppSpace.base),
              decoration: BoxDecoration(
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: c.separator),
              ),
              child: Row(
                children: [
                  RingProgress(
                    value: percent / 100,
                    size: 64,
                    stroke: 7,
                    color: color,
                    center: Text(
                      '$percent',
                      style: context.text.numberSmall.copyWith(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: AppSpace.base),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: context.text.caption.copyWith(
                            color: c.textTertiary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Row(
                          children: [
                            Icon(icon, size: 16, color: color),
                            const SizedBox(width: AppSpace.xs),
                            Flexible(
                              child: Text(
                                bandLabel,
                                style: context.text.bodyStrong.copyWith(
                                  color: color,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          disclaimer,
                          style: context.text.caption.copyWith(
                            color: c.textTertiary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The hero number on a result screen. Counts up once, then settles.
class ScoreHero extends StatelessWidget {
  const ScoreHero({
    super.key,
    required this.percent,
    required this.caption,
    this.tone,
  });

  final int percent;
  final String caption;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = tone ?? c.primary;
    return Semantics(
      label: '$percent%. $caption',
      child: ExcludeSemantics(
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: percent.toDouble()),
              duration: AppMotion.duration(context, AppMotion.scoreCount),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Text(
                '${value.round()}%',
                style: context.text.number.copyWith(color: color),
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              caption,
              style: context.text.body.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Big day count. Handles the "date not confirmed" case honestly.
class CountdownHero extends StatelessWidget {
  const CountdownHero({
    super.key,
    required this.examName,
    required this.days,
    required this.daysLabel,
    required this.unconfirmedText,
  });

  final String examName;
  final int? days;
  final String daysLabel;
  final String unconfirmedText;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.l,
        vertical: AppSpace.xl,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.xlAll,
        border: Border.all(color: c.separator),
      ),
      child: Column(
        children: [
          Text(
            examName,
            style: context.text.caption.copyWith(color: c.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.m),
          if (days != null) ...[
            Text(
              '$days',
              style: context.text.number.copyWith(color: c.primary),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              daysLabel,
              style: context.text.body.copyWith(color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
          ] else
            Text(
              unconfirmedText,
              style: context.text.headline,
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

/// The daily habit module: citizenship + language progress + streak.
class TodayStrip extends StatelessWidget {
  const TodayStrip({
    super.key,
    required this.title,
    required this.citizenshipLabel,
    required this.citizenshipDone,
    required this.citizenshipGoal,
    this.languageLabel,
    this.languageDone,
    this.languageGoal,
    this.streak,
  });

  final String title;
  final String citizenshipLabel;
  final int citizenshipDone;
  final int citizenshipGoal;
  final String? languageLabel;
  final int? languageDone;
  final int? languageGoal;
  final Widget? streak;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasLanguage = languageLabel != null &&
        languageDone != null &&
        languageGoal != null;

    return Container(
      padding: const EdgeInsets.all(AppSpace.base),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: c.separator),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: context.text.labelSmall.copyWith(
                    color: c.textTertiary,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              ?streak,
            ],
          ),
          const SizedBox(height: AppSpace.m),
          if (hasLanguage)
            Row(
              children: [
                Expanded(
                  child: MiniProgress(
                    label: citizenshipLabel,
                    done: citizenshipDone,
                    goal: citizenshipGoal,
                  ),
                ),
                const SizedBox(width: AppSpace.base),
                Expanded(
                  child: MiniProgress(
                    label: languageLabel!,
                    done: languageDone!,
                    goal: languageGoal!,
                    color: c.success,
                  ),
                ),
              ],
            )
          else
            MiniProgress(
              label: citizenshipLabel,
              done: citizenshipDone,
              goal: citizenshipGoal,
            ),
        ],
      ),
    );
  }
}
