import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/indicators.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/session_view_state.dart';

/// Result screen. Honest numbers first, one clear next step, no confetti.
class SessionResultScreen extends StatelessWidget {
  const SessionResultScreen({
    super.key,
    required this.state,
    required this.onDone,
    this.onReviewAnswers,
    this.onPracticeWeakTopic,
  });

  final SessionResultViewState state;
  final VoidCallback onDone;
  final VoidCallback? onReviewAnswers;
  final VoidCallback? onPracticeWeakTopic;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final tone = state.percent >= 80
        ? c.success
        : (state.percent >= 60 ? c.primary : c.warning);

    return AppScaffold(
      bottom: StickyActionBar(
        above: AdBannerSlot(visible: state.adVisible),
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
        padding: const EdgeInsets.only(
          top: AppSpace.xl,
          bottom: AppSpace.xxl,
        ),
        children: [
          const _CompletionBadge(),
          const Gap.m(),
          Text(
            state.congratulation,
            style: context.text.caption.copyWith(color: c.textTertiary),
            textAlign: TextAlign.center,
          ),
          const Gap.xs(),
          Text(
            state.title,
            style: context.text.title.copyWith(color: c.success),
            textAlign: TextAlign.center,
          ),
          const Gap.xl(),
          ScoreHero(
            percent: state.percent,
            caption: l.resultScoreOf(state.correct, state.total),
            tone: tone,
          ),
          const Gap.xl(),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '${state.correct}',
                  label: l.resultCorrect,
                  tone: c.success,
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: MetricTile(
                  value: '${state.incorrect}',
                  label: l.resultIncorrect,
                  tone: state.incorrect > 0 ? c.error : null,
                ),
              ),
              if (state.unanswered > 0) ...[
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: MetricTile(
                    value: '${state.unanswered}',
                    label: l.resultUnanswered,
                  ),
                ),
              ],
            ],
          ),
          if (state.wordsPracticed != null) ...[
            const Gap.m(),
            Text(
              l.resultWordsPracticed(state.wordsPracticed!),
              style: context.text.caption.copyWith(color: c.textTertiary),
              textAlign: TextAlign.center,
            ),
          ],
          if (state.breakdown.isNotEmpty)
            AppSection(
              title: l.statsTopicPerformance,
              child: Column(
                children: [
                  for (final topic in state.breakdown)
                    StatBar(
                      label: topic.title,
                      percent: topic.percent,
                      weak: topic.weak,
                    ),
                ],
              ),
            ),
          if (state.weakestTopic != null)
            AppSection(
              child: Container(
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
                      l.resultWeakest(state.weakestTopic!),
                      style: context.text.bodyStrong,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Gap.m(),
                    AppButton.secondary(
                      label: l.resultPracticeTopic,
                      onPressed: onPracticeWeakTopic,
                    ),
                  ],
                ),
              ),
            ),
          if (state.streakDays != null) ...[
            const Gap.xl(),
            Center(
              child: StreakPill(
                days: state.streakDays!,
                label: l.streakDays(state.streakDays!),
                justIncremented: true,
              ),
            ),
            const Gap.s(),
            Text(
              l.resultComeBackTomorrow,
              style: context.text.caption.copyWith(color: c.textTertiary),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// The green "you completed it" badge that greets the user on the result
/// screen. Scales in with the OS "reduce motion" preference honoured.
class _CompletionBadge extends StatelessWidget {
  const _CompletionBadge();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppL10n.of(context);
    final reduced = AppMotion.reduced(context);
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduced ? 1.0 : 0.4, end: 1.0),
        duration: reduced
            ? Duration.zero
            : const Duration(milliseconds: 520),
        curve: AppMotion.emphasis,
        builder: (_, value, child) => Transform.scale(scale: value, child: child),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: c.successSoft,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.check_circle_rounded,
                size: 68,
                color: c.success,
              ),
            ),
            const Gap.s(),
            Text(
              l.mockCompletedBanner,
              style: context.text.labelSmall.copyWith(
                color: c.success,
                letterSpacing: 0.6,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
