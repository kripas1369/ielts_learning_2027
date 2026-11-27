import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/indicators.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../session/presentation/state/session_view_state.dart';

/// Mock result. Reports a score and a readiness band, never a pass or fail
/// verdict, because this app cannot issue one.
class MockResultScreen extends StatelessWidget {
  const MockResultScreen({
    super.key,
    required this.mockTitle,
    required this.correct,
    required this.incorrect,
    required this.unanswered,
    required this.total,
    required this.timeUsed,
    required this.band,
    required this.breakdown,
    required this.onDone,
    this.previousBestPercent,
    this.onReviewAnswers,
    this.onRetake,
    this.adVisible = false,
  });

  final String mockTitle;
  final int correct;
  final int incorrect;
  final int unanswered;
  final int total;
  final Duration timeUsed;
  final ReadinessBand band;
  final List<TopicBreakdown> breakdown;
  final VoidCallback onDone;
  final int? previousBestPercent;
  final VoidCallback? onReviewAnswers;
  final VoidCallback? onRetake;
  final bool adVisible;

  int get percent => total == 0 ? 0 : ((correct / total) * 100).round();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    final (tone, bandLabel) = switch (band) {
      ReadinessBand.strong => (c.success, l.readinessStrong),
      ReadinessBand.keepPracticing => (c.warning, l.readinessKeepPracticing),
      ReadinessBand.morePractice => (c.error, l.readinessMorePractice),
    };

    final beatsBest =
        previousBestPercent != null && percent > previousBestPercent!;

    return AppScaffold(
      bottom: StickyActionBar(
        above: AdBannerSlot(visible: adVisible),
        secondary: onReviewAnswers == null
            ? null
            : AppButton.ghost(
                label: l.actionReview,
                onPressed: onReviewAnswers,
                expand: true,
              ),
        child: AppButton.primary(label: l.actionDone, onPressed: onDone),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: AppSpace.xl, bottom: AppSpace.xxl),
        children: [
          Text(
            mockTitle,
            style: context.text.caption.copyWith(color: c.textTertiary),
            textAlign: TextAlign.center,
          ),
          const Gap.xs(),
          Text(
            l.resultTitleMock,
            style: context.text.title,
            textAlign: TextAlign.center,
          ),
          const Gap.xl(),
          ScoreHero(
            percent: percent,
            caption: l.resultScoreOf(correct, total),
            tone: tone,
          ),
          const Gap.base(),
          Center(
            child: AppBadge(label: bandLabel, tone: _tone(band)),
          ),
          if (beatsBest) ...[
            const Gap.s(),
            Text(
              l.mockBestScore,
              style: context.text.caption.copyWith(color: c.success),
              textAlign: TextAlign.center,
            ),
          ],
          const Gap.xl(),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '$correct',
                  label: l.resultCorrect,
                  tone: c.success,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '$incorrect',
                  label: l.resultIncorrect,
                  tone: incorrect > 0 ? c.error : null,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '$unanswered',
                  label: l.resultUnanswered,
                  tone: unanswered > 0 ? c.warning : null,
                ),
              ),
            ],
          ),
          const Gap.m(),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: _format(timeUsed),
                  label: l.mockTimeUsed,
                ),
              ),
              if (previousBestPercent != null) ...[
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: MetricTile(
                    value: '$previousBestPercent%',
                    label: l.mockBestScore,
                  ),
                ),
              ],
            ],
          ),
          if (breakdown.isNotEmpty)
            AppSection(
              title: l.statsTopicPerformance,
              child: Column(
                children: [
                  for (final topic in breakdown)
                    StatBar(
                      label: topic.title,
                      percent: topic.percent,
                      weak: topic.weak,
                    ),
                ],
              ),
            ),
          if (onRetake != null) ...[
            const Gap.xl(),
            AppButton.secondary(
              label: l.actionRetry,
              icon: Icons.refresh_rounded,
              onPressed: onRetake,
            ),
          ],
          const Gap.l(),
          Text(
            l.readinessDisclaimer,
            style: context.text.caption.copyWith(color: c.textTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  AppBadgeTone _tone(ReadinessBand band) => switch (band) {
    ReadinessBand.strong => AppBadgeTone.success,
    ReadinessBand.keepPracticing => AppBadgeTone.warning,
    ReadinessBand.morePractice => AppBadgeTone.neutral,
  };

  String _format(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
