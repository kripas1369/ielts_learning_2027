import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/inset_list.dart';
import '../../../core/widgets/progress.dart';
import '../../../domain/cefr/cefr_progress.dart';
import '../../../domain/content/content_models.dart';
import '../../../domain/courses/course_progress.dart';
import '../../../domain/study/study_recommendations.dart';
import '../../../l10n/app_localizations.dart';
import '../../ads/presentation/unlock_ad_sheet.dart';

/// Band-tier progression across all tiers and the next steps the app recommends.
class ProgressSection extends ConsumerWidget {
  const ProgressSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(progressEpochProvider);
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressRepositoryProvider);
    final courses = content.getCourses();
    if (courses.isEmpty) return const SizedBox.shrink();

    final scores = progress.loadCourseScores();
    final all = progress.allProgress();
    final summaries = summarizeCefrFromProgress(
      courses: courses,
      scores: scores,
      progress: all,
      levelOf: (id) => content.getQuestion(id)?.level,
    );
    final current = currentCefrLevel(summaries);
    final allDone = summaries.every((s) => s.complete);
    final nextUnit = nextOpenUnit(courses, scores);

    // Weakest topic by average accuracy, as on the home screen.
    final topicAccuracy = <String, int>{};
    for (final entry in all.entries) {
      final question = content.getQuestion(entry.key);
      final accuracy = entry.value.accuracyPercent;
      if (question == null || accuracy == null) continue;
      topicAccuracy.update(
        question.topicId,
        (value) => (value + accuracy) ~/ 2,
        ifAbsent: () => accuracy,
      );
    }
    String? weakTopicId;
    int? weakAccuracy;
    for (final entry in topicAccuracy.entries) {
      if (weakAccuracy == null || entry.value < weakAccuracy) {
        weakTopicId = entry.key;
        weakAccuracy = entry.value;
      }
    }

    final recommendations = recommendNextSteps(
      dueWords: progress.dueVocabIds().length,
      nextUnitId: nextUnit?.id,
      weakTopicId: weakTopicId,
      weakTopicAccuracy: weakAccuracy,
      writingUnlocked: current.index >= CefrLevel.a2.index,
    );

    return _ProgressBody(
      summaries: summaries,
      headline: allDone
          ? AppL10n.of(context).cefrAllDone
          : AppL10n.of(context).cefrHeadline(current.code),
      recommendations: recommendations,
      topicTitles: {
        for (final rec in recommendations)
          if (rec.topicId != null)
            rec.topicId!: content.getTopic(rec.topicId!)?.title ?? '',
      },
      unitTitles: {
        for (final rec in recommendations)
          if (rec.unitId != null) rec.unitId!: nextUnit?.title ?? '',
      },
      onOpen: (rec) => _open(context, ref, rec),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    StudyRecommendation rec,
  ) async {
    switch (rec.kind) {
      case RecommendationKind.reviewVocab:
        final ads = ref.read(adServiceProvider);
        final purchased = ref.read(premiumServiceProvider).purchasedPremium;
        if (ads.isSmartReviewLocked(purchasedPremium: purchased)) {
          final ok = await showAdUnlockSheet(
            context: context,
            ref: ref,
            contentId: AdConfig.smartReviewId,
            contentTitle: AppL10n.of(context).modeSmartReview,
          );
          if (!ok || !context.mounted) return;
        }
        context.push('${AppRoutes.skillsSession}/smartReview');
      case RecommendationKind.practiceTopic:
        context.push('${AppRoutes.stats}/topic/${rec.topicId}');
      case RecommendationKind.finishUnit:
        context.push('${AppRoutes.skillsCourses}/${rec.unitId}');
      case RecommendationKind.writing:
        context.push(AppRoutes.skillsWriting);
      case RecommendationKind.speaking:
        context.push(AppRoutes.skillsSpeaking);
    }
  }
}

class _ProgressBody extends StatelessWidget {
  const _ProgressBody({
    required this.summaries,
    required this.headline,
    required this.recommendations,
    required this.topicTitles,
    required this.unitTitles,
    required this.onOpen,
  });

  final List<CefrLevelSummary> summaries;
  final String headline;
  final List<StudyRecommendation> recommendations;
  final Map<String, String> topicTitles;
  final Map<String, String> unitTitles;
  final ValueChanged<StudyRecommendation> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSection(
          title: l.cefrProgressTitle,
          padTop: false,
          child: Container(
            padding: const EdgeInsets.all(AppSpace.base),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: c.separator, width: 0.75),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(headline, style: context.text.bodyStrong),
                const Gap.m(),
                for (var i = 0; i < summaries.length; i++) ...[
                  MiniProgress(
                    label: summaries[i].accuracyPercent == null
                        ? l.cefrLevelRowNoAccuracy(
                            summaries[i].level.code,
                            summaries[i].unitsPassed,
                            summaries[i].unitsTotal,
                          )
                        : l.cefrLevelRow(
                            summaries[i].level.code,
                            summaries[i].unitsPassed,
                            summaries[i].unitsTotal,
                            summaries[i].accuracyPercent!,
                          ),
                    done: summaries[i].unitsPassed,
                    goal: summaries[i].unitsTotal == 0
                        ? 1
                        : summaries[i].unitsTotal,
                    color: c.success,
                  ),
                  if (i < summaries.length - 1) const Gap.m(),
                ],
              ],
            ),
          ),
        ),
        AppSection(
          title: l.recoTitle,
          padTop: true,
          child: InsetGroup(
            children: [
              for (final rec in recommendations)
                InsetRow(
                  title: _title(l, rec),
                  icon: _icon(rec.kind),
                  onTap: () => onOpen(rec),
                ),
            ],
          ),
        ),
        const Gap.l(),
      ],
    );
  }

  String _title(AppL10n l, StudyRecommendation rec) {
    return switch (rec.kind) {
      RecommendationKind.reviewVocab => l.recoReview(rec.count ?? 0),
      RecommendationKind.practiceTopic => l.recoPractice(
        topicTitles[rec.topicId] ?? '',
        rec.accuracyPercent ?? 0,
      ),
      RecommendationKind.finishUnit => l.recoUnit(unitTitles[rec.unitId] ?? ''),
      RecommendationKind.writing => l.recoWriting,
      RecommendationKind.speaking => l.recoSpeaking,
    };
  }

  IconData _icon(RecommendationKind kind) => switch (kind) {
    RecommendationKind.reviewVocab => Icons.autorenew_rounded,
    RecommendationKind.practiceTopic => Icons.trending_up_rounded,
    RecommendationKind.finishUnit => Icons.menu_book_outlined,
    RecommendationKind.writing => Icons.edit_note_rounded,
    RecommendationKind.speaking => Icons.record_voice_over_outlined,
  };
}
