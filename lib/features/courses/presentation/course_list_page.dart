import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/inset_list.dart';
import '../../../domain/content/content_models.dart';
import '../../../domain/courses/course_progress.dart';
import '../../../l10n/app_localizations.dart';
import '../../ads/presentation/unlock_ad_sheet.dart';

/// All courses in band-tier order. Units inside a course open once the one
/// before is passed; a course opens once the course before it is complete.
class CourseListPage extends ConsumerWidget {
  const CourseListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    // Rebuild when lesson scores or ad unlocks change.
    ref.watch(progressEpochProvider);
    ref.watch(adUnlockEpochProvider);
    final courses = ref.watch(contentRepositoryProvider).getCourses();
    final scores = ref.watch(progressRepositoryProvider).loadCourseScores();
    final ads = ref.watch(adServiceProvider);
    final purchased = ref.watch(premiumServiceProvider).purchasedPremium;

    return AppScaffold(
      title: l.courseTitle,
      child: courses.isEmpty
          ? Center(
              child: Text(
                l.courseEmpty,
                style: context.text.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            )
          : _CourseBody(
              courses: courses,
              scores: scores,
              ads: ads,
              purchased: purchased,
              onUnlockCourse: (course, unitId) async {
                final unlocked = await showAdUnlockSheet(
                  context: context,
                  ref: ref,
                  contentId: AdConfig.courseId(course.id),
                  contentTitle: course.title,
                );
                if (unlocked && context.mounted) {
                  context.push('${AppRoutes.skillsCourses}/$unitId');
                }
              },
            ),
    );
  }
}

class _CourseBody extends StatelessWidget {
  const _CourseBody({
    required this.courses,
    required this.scores,
    required this.ads,
    required this.purchased,
    required this.onUnlockCourse,
  });

  final List<Course> courses;
  final CourseScores scores;
  final AdService ads;
  final bool purchased;
  final Future<void> Function(Course course, String unitId) onUnlockCourse;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, AppSpace.s, 0, AppSpace.xxl),
      children: [
        Text(
          l.courseSub,
          style: context.text.body.copyWith(color: c.textSecondary),
        ),
        for (var ci = 0; ci < courses.length; ci++)
          AppSection(
            title: courses[ci].title,
            child: InsetGroup(
              children: courseUnlocked(courses, ci, scores)
                  ? [
                      for (var i = 0; i < courses[ci].units.length; i++)
                        _unitRow(context, l, courses[ci], i),
                    ]
                  : [
                      InsetRow(
                        title: l.courseLockedCourse,
                        icon: Icons.lock_outline_rounded,
                      ),
                    ],
            ),
          ),
        AppSection(
          child: AppButton.secondary(
            label: l.courseBuilderLink,
            icon: Icons.swap_horiz_rounded,
            onPressed: () => context.push(AppRoutes.skillsBuilder),
          ),
        ),
      ],
    );
  }

  Widget _unitRow(BuildContext context, AppL10n l, Course course, int index) {
    final units = course.units;
    final unit = units[index];
    final unlocked = unitUnlocked(units, index, scores, course.passPercent);
    final best = scores[unit.id];
    final passed = unitPassed(unit.id, scores, course.passPercent);

    final String status;
    final IconData icon;
    if (!unlocked) {
      status = l.courseLockedHint;
      icon = Icons.lock_outline_rounded;
    } else if (passed) {
      status = '${l.coursePassedBadge} · ${l.courseBest(best ?? 0)}';
      icon = Icons.check_circle_outline_rounded;
    } else if (best != null) {
      status = l.courseBest(best);
      icon = Icons.play_circle_outline_rounded;
    } else {
      status = l.courseNotStarted;
      icon = Icons.play_circle_outline_rounded;
    }

    final adLocked =
        unlocked &&
        ads.isCourseAdLocked(course.id, purchasedPremium: purchased);

    return InsetRow(
      title: '${l.courseUnitOf(unit.order)}: ${unit.title}',
      subtitle: '${unit.titleNepali}\n$status',
      icon: icon,
      locked: adLocked,
      lockLabel: l.lockedWatchAd,
      onTap: !unlocked
          ? null
          : adLocked
          ? () => onUnlockCourse(course, unit.id)
          : () => context.push('${AppRoutes.skillsCourses}/${unit.id}'),
    );
  }
}
