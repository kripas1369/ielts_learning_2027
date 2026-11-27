import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/indicators.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';

/// Countdown and study plan. Honest about what is not yet confirmed.
class CountdownScreen extends StatelessWidget {
  const CountdownScreen({
    super.key,
    required this.daysRemaining,
    required this.officialDateConfirmed,
    required this.onSetTargetDate,
    required this.onStartPractice,
    this.targetDateLabel,
    this.questionsPerDay,
    this.questionsRemaining,
  });

  final int? daysRemaining;
  final bool officialDateConfirmed;
  final VoidCallback onSetTargetDate;
  final VoidCallback onStartPractice;
  final String? targetDateLabel;
  final int? questionsPerDay;
  final int? questionsRemaining;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppScaffold(
      title: l.countdownTitle,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          CountdownHero(
            examName: l.examName,
            days: daysRemaining,
            daysLabel: l.countdownDaysLabel,
            unconfirmedText: l.countdownUnconfirmed,
          ),
          if (!officialDateConfirmed) ...[
            const Gap.base(),
            InlineNotice(
              text: l.countdownUnconfirmed,
              tone: AppBadgeToneLike.warning,
              icon: Icons.info_outline_rounded,
            ),
          ],
          AppSection(
            child: InsetGroup(
              children: [
                InsetRow(
                  title: l.countdownTargetLabel,
                  value: targetDateLabel ?? l.settingsTargetDateNone,
                  icon: Icons.event_outlined,
                  onTap: onSetTargetDate,
                ),
                if (questionsPerDay != null)
                  InsetRow(
                    title: l.planRecommendation(questionsPerDay!),
                    icon: Icons.trending_up_rounded,
                  ),
                if (questionsRemaining != null)
                  InsetRow(
                    title: l.planQuestionsRemaining(questionsRemaining!),
                    icon: Icons.checklist_rounded,
                  ),
              ],
            ),
          ),
          const Gap.xl(),
          AppButton.primary(
            label: l.actionStart,
            onPressed: onStartPractice,
          ),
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
}

/// Exam-day mode: a short checklist and the strongest and weakest topics.
class ExamDayScreen extends StatelessWidget {
  const ExamDayScreen({
    super.key,
    required this.strongTopics,
    required this.weakTopics,
    required this.readinessPercent,
    required this.readinessBand,
    required this.onStartReview,
  });

  final List<String> strongTopics;
  final List<String> weakTopics;
  final int readinessPercent;
  final ReadinessBand readinessBand;
  final VoidCallback onStartReview;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      title: l.examDayMode,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          ReadinessMeter(
            percent: readinessPercent,
            band: readinessBand,
            title: l.readinessTitle,
            bandLabel: switch (readinessBand) {
              ReadinessBand.strong => l.readinessStrong,
              ReadinessBand.keepPracticing => l.readinessKeepPracticing,
              ReadinessBand.morePractice => l.readinessMorePractice,
            },
            disclaimer: l.readinessDisclaimer,
          ),
          AppSection(
            title: l.weakTopics,
            child: InsetGroup(
              children: [
                for (final topic in weakTopics)
                  InsetRow(
                    title: topic,
                    icon: Icons.priority_high_rounded,
                  ),
              ],
            ),
          ),
          AppSection(
            title: l.strongTopics,
            child: InsetGroup(
              children: [
                for (final topic in strongTopics)
                  InsetRow(title: topic, icon: Icons.check_rounded),
              ],
            ),
          ),
          const Gap.xl(),
          AppButton.primary(
            label: l.actionStart,
            onPressed: onStartReview,
          ),
        ],
      ),
    );
  }
}
