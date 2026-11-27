import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/answer_option.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../domain/content/content_models.dart';
import '../../../domain/courses/course_lesson.dart';
import '../../../l10n/app_localizations.dart';

/// One unit: grammar and objectives, then its exercises, then a pass/fail result.
class CourseLessonPage extends ConsumerStatefulWidget {
  const CourseLessonPage({super.key, required this.unitId});

  final String unitId;

  @override
  ConsumerState<CourseLessonPage> createState() => _CourseLessonPageState();
}

class _CourseLessonPageState extends ConsumerState<CourseLessonPage> {
  CourseLessonEngine? _engine;
  bool _scoreSaved = false;

  void _startExercises(Course course, CourseUnit unit) {
    final content = ref.read(contentRepositoryProvider);
    final questions = [
      for (final id in unit.questionIds) ?content.getQuestion(id),
    ];
    setState(() {
      _scoreSaved = false;
      _engine = CourseLessonEngine(
        questions: questions,
        passPercent: course.passPercent,
      );
    });
  }

  void _select(String optionId) {
    final engine = _engine;
    if (engine == null) return;
    engine.select(optionId);
    setState(() {});
  }

  Future<void> _next(Course course, CourseUnit unit) async {
    final engine = _engine;
    if (engine == null) return;
    engine.next();
    if (engine.finished && !_scoreSaved) {
      _scoreSaved = true;
      await ref
          .read(progressRepositoryProvider)
          .saveCourseScore(unit.id, engine.percent);
      ref.read(progressEpochProvider.notifier).state++;
      final purchased = ref.read(premiumServiceProvider).purchasedPremium;
      if (!purchased) {
        await ref.read(adServiceProvider).maybeShowResultAd();
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final content = ref.watch(contentRepositoryProvider);
    final course = content.getCourseForUnit(widget.unitId);
    final unit = content.getCourseUnit(widget.unitId);

    if (course == null || unit == null) {
      return AppScaffold(
        title: l.courseTitle,
        child: Center(child: Text(l.courseEmpty)),
      );
    }

    final engine = _engine;
    return AppScaffold(
      title: '${l.courseUnitOf(unit.order)}: ${unit.title}',
      child: engine == null
          ? _Intro(
              course: course,
              unit: unit,
              onStart: () => _startExercises(course, unit),
            )
          : engine.finished
          ? _Result(
              engine: engine,
              course: course,
              unit: unit,
              onRetry: () => _startExercises(course, unit),
            )
          : _Exercise(
              engine: engine,
              unit: unit,
              onSelect: _select,
              onNext: () => _next(course, unit),
            ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.course,
    required this.unit,
    required this.onStart,
  });

  final Course course;
  final CourseUnit unit;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, AppSpace.s, 0, AppSpace.xxl),
      children: [
        Text(unit.titleNepali, style: context.text.headline),
        const Gap.base(),
        Container(
          padding: const EdgeInsets.all(AppSpace.base),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: c.separator, width: 0.75),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.courseLearn, style: context.text.bodyStrong),
              const Gap.s(),
              for (var i = 0; i < unit.objectives.length; i++) ...[
                Text('• ${unit.objectives[i]}', style: context.text.body),
                if (i < unit.objectivesNepali.length)
                  Text(
                    '   ${unit.objectivesNepali[i]}',
                    style: context.text.caption.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                if (i < unit.objectives.length - 1) const Gap.s(),
              ],
            ],
          ),
        ),
        const Gap.m(),
        Container(
          padding: const EdgeInsets.all(AppSpace.base),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: c.separator, width: 0.75),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.courseGrammar, style: context.text.bodyStrong),
              const Gap.s(),
              Text(unit.grammarNote, style: context.text.body),
              const Gap.xs(),
              Text(
                unit.grammarNoteNepali,
                style: context.text.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        const Gap.l(),
        AppButton.primary(
          label: l.courseStartExercises,
          onPressed: unit.questionIds.isEmpty ? null : onStart,
          expand: true,
        ),
        const Gap.s(),
        AppButton.secondary(
          label: l.courseBuilderLink,
          icon: Icons.swap_horiz_rounded,
          onPressed: () =>
              context.push('${AppRoutes.skillsBuilder}?unit=${unit.id}'),
        ),
      ],
    );
  }
}

class _Exercise extends StatelessWidget {
  const _Exercise({
    required this.engine,
    required this.unit,
    required this.onSelect,
    required this.onNext,
  });

  final CourseLessonEngine engine;
  final CourseUnit unit;
  final ValueChanged<String> onSelect;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final question = engine.current;
    final revealed = engine.revealed;
    final selected = engine.selectedOptionId;
    const letters = ['A', 'B', 'C', 'D', 'E'];

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.xxl),
      children: [
        Text(
          l.courseQuestionOf(engine.index + 1, engine.total),
          style: context.text.label.copyWith(color: c.textSecondary),
        ),
        const Gap.s(),
        Text(question.prompt, style: context.text.question),
        if (question.promptFi != null && question.promptFi!.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            question.promptFi!,
            style: context.text.caption.copyWith(color: c.textSecondary),
          ),
        ],
        const Gap.m(),
        for (var i = 0; i < question.options.length; i++) ...[
          AnswerOption(
            letter: letters[i],
            text: question.options[i].text,
            state: _visualState(question, question.options[i].id, selected),
            onTap: revealed ? null : () => onSelect(question.options[i].id),
          ),
          const Gap.s(),
        ],
        if (revealed) ...[
          const Gap.m(),
          if (question.explanation != null)
            Text(question.explanation!, style: context.text.body),
          if (question.explanationEn != null) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              question.explanationEn!,
              style: context.text.caption.copyWith(color: c.textSecondary),
            ),
          ],
          const Gap.m(),
          AppButton.primary(
            label: engine.index + 1 >= engine.total
                ? l.courseSeeResult
                : l.artNext,
            onPressed: onNext,
          ),
        ],
      ],
    );
  }

  AnswerVisualState _visualState(
    Question question,
    String optionId,
    String? selectedId,
  ) {
    final option = question.options.firstWhere((o) => o.id == optionId);
    if (selectedId == null) return AnswerVisualState.idle;
    if (selectedId == optionId) {
      return option.correct
          ? AnswerVisualState.correct
          : AnswerVisualState.incorrect;
    }
    if (option.correct) return AnswerVisualState.correctNotChosen;
    return AnswerVisualState.disabled;
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.engine,
    required this.course,
    required this.unit,
    required this.onRetry,
  });

  final CourseLessonEngine engine;
  final Course course;
  final CourseUnit unit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final passed = engine.passed;
    final nextIndex = course.units.indexWhere((u) => u.id == unit.id) + 1;
    final next = nextIndex < course.units.length
        ? course.units[nextIndex]
        : null;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.xxl),
      children: [
        Text(
          passed
              ? l.courseResultPassed
              : l.courseResultFailed(course.passPercent),
          style: context.text.title,
          textAlign: TextAlign.center,
        ),
        const Gap.m(),
        Text(
          l.courseScore(engine.percent),
          style: context.text.bodyStrong,
          textAlign: TextAlign.center,
        ),
        Text(
          '${engine.correct} / ${engine.total}',
          style: context.text.caption.copyWith(color: c.textSecondary),
          textAlign: TextAlign.center,
        ),
        const Gap.l(),
        if (passed && next != null)
          AppButton.primary(
            label: l.courseNextUnit,
            onPressed: () => context.pushReplacement(
              '${AppRoutes.skillsCourses}/${next.id}',
            ),
          ),
        if (passed && next != null) const Gap.m(),
        AppButton.secondary(label: l.courseRetry, onPressed: onRetry),
        const Gap.m(),
        AppButton.secondary(
          label: l.courseBackToCourse,
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.skillsCourses),
        ),
      ],
    );
  }
}
