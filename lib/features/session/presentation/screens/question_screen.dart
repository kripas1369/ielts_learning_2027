import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/answer_option.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/session_view_state.dart';

/// The question player. One question, full attention, nothing decorative.
class QuestionScreen extends StatelessWidget {
  const QuestionScreen({
    super.key,
    required this.state,
    required this.onSelectOption,
    required this.onNext,
    required this.onExit,
    this.onPrevious,
    this.onToggleBookmark,
    this.onAddNote,
    this.onReport,
    this.onPlayAudio,
    this.onOpenWord,
    this.onOpenGrid,
    this.onSubmitExam,
    this.onPauseExam,
    this.onResumeExam,
  });

  final SessionViewState state;
  final ValueChanged<String> onSelectOption;
  final VoidCallback onNext;
  final VoidCallback onExit;
  final VoidCallback? onPrevious;
  final VoidCallback? onToggleBookmark;
  final VoidCallback? onAddNote;
  final VoidCallback? onReport;
  final VoidCallback? onPlayAudio;
  final ValueChanged<String>? onOpenWord;
  final VoidCallback? onOpenGrid;
  final VoidCallback? onSubmitExam;
  final VoidCallback? onPauseExam;
  final VoidCallback? onResumeExam;

  bool get _isExam => state.mode == SessionMode.exam;
  bool get _isLast => state.index == state.total - 1;

  /// Exam submission is irreversible, so it always asks, and it says how many
  /// questions are still unanswered.
  Future<void> _confirmSubmit(BuildContext context) async {
    final l = AppL10n.of(context);
    final answered = state.answeredCount ?? state.index + 1;
    final submit = await showConfirmDialog(
      context: context,
      title: l.mockSubmitTitle,
      body: l.mockSubmitBody(answered, state.total - answered),
      confirmLabel: l.actionSubmit,
      cancelLabel: l.actionCancel,
    );
    if (submit) (onSubmitExam ?? onNext)();
  }

  Future<void> _confirmExit(BuildContext context) async {
    final l = AppL10n.of(context);
    final leave = await showConfirmDialog(
      context: context,
      title: l.questionExitTitle,
      body: l.questionExitBody,
      confirmLabel: l.questionExitConfirm,
      cancelLabel: l.actionCancel,
      destructive: true,
    );
    if (leave) onExit();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final q = state.question;
    final pad = context.pagePadding;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context);
      },
      child: Scaffold(
        backgroundColor: c.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _PlayerBar(
                state: state,
                onClose: () => _confirmExit(context),
                onToggleBookmark: onToggleBookmark,
                onOpenGrid: onOpenGrid,
                onMore: () => _showMoreSheet(context),
                onPauseExam: _isExam && !state.paused ? onPauseExam : null,
                onResumeExam: _isExam && state.paused ? onResumeExam : null,
              ),
              Expanded(
                child: state.paused
                    ? _PausedOverlay(onResume: onResumeExam)
                    : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpace.maxReadingWidth,
                    ),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        pad,
                        AppSpace.m,
                        pad,
                        AppSpace.base,
                      ),
                      children: [
                        Text(
                          q.topicTitle.toUpperCase(),
                          style: context.text.labelSmall.copyWith(
                            color: c.textTertiary,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: AppSpace.m),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  q.prompt,
                                  style: context.text.question,
                                ),
                              ),
                            ),
                            if (q.audioAvailable && onPlayAudio != null) ...[
                              const SizedBox(width: AppSpace.s),
                              AudioIconButton(
                                available: true,
                                playing: q.audioPlaying,
                                semanticLabel: l.questionListen,
                                onPressed: onPlayAudio!,
                              ),
                            ],
                          ],
                        ),
                        if (q.promptSecondary != null) ...[
                          const SizedBox(height: AppSpace.s),
                          Text(
                            q.promptSecondary!,
                            style: context.text.body.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                        if (!_isExam && q.wordHelp.isNotEmpty) ...[
                          const SizedBox(height: AppSpace.m),
                          Wrap(
                            spacing: AppSpace.s,
                            runSpacing: AppSpace.s,
                            children: [
                              for (final chip in q.wordHelp)
                                ActionChip(
                                  label: Text(chip.term),
                                  onPressed: onOpenWord == null
                                      ? null
                                      : () => onOpenWord!(chip.id),
                                ),
                            ],
                          ),
                        ],
                        if (q.imageAsset != null) ...[
                          const SizedBox(height: AppSpace.base),
                          ClipRRect(
                            borderRadius: AppRadius.lgAll,
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Image.asset(
                                q.imageAsset!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => ColoredBox(
                                  color: c.surfaceAlt,
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpace.xl),
                        for (final option in q.options)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpace.m,
                            ),
                            child: AnswerOption(
                              letter: option.letter,
                              text: option.text,
                              state: option.state,
                              stateDescription: _describe(option.state, l),
                              onTap: q.revealed
                                  ? null
                                  : () => onSelectOption(option.id),
                            ),
                          ),
                        if (q.revealed && !_isExam)
                          _FeedbackPanel(
                            question: q,
                            onReport: onReport,
                            onAddNote: onAddNote,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              _BottomBar(
                state: state,
                isLast: _isLast,
                onNext: onNext,
                onPrevious: onPrevious,
                onSubmitExam: () => _confirmSubmit(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _describe(AnswerVisualState s, AppL10n l) => switch (s) {
    AnswerVisualState.correct => l.questionVerdictCorrect,
    AnswerVisualState.incorrect => l.questionVerdictIncorrect,
    AnswerVisualState.correctNotChosen => l.questionVerdictCorrect,
    _ => null,
  };

  void _showMoreSheet(BuildContext context) {
    final l = AppL10n.of(context);
    final q = state.question;
    showAppSheet<void>(
      context: context,
      title: l.appName,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onAddNote != null)
            ListTile(
              leading: const Icon(Icons.edit_note_rounded),
              title: Text(
                q.hasNote ? l.questionNoteTitle : l.questionAddNote,
              ),
              onTap: () {
                Navigator.of(context).pop();
                onAddNote!();
              },
            ),
          if (onToggleBookmark != null)
            ListTile(
              leading: Icon(
                q.bookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              title: Text(
                q.bookmarked
                    ? l.questionBookmarkRemove
                    : l.questionBookmarkAdd,
              ),
              onTap: () {
                Navigator.of(context).pop();
                onToggleBookmark!();
              },
            ),
          if (onReport != null)
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: Text(l.questionReport),
              onTap: () {
                Navigator.of(context).pop();
                onReport!();
              },
            ),
        ],
      ),
    );
  }
}

class _PlayerBar extends StatelessWidget {
  const _PlayerBar({
    required this.state,
    required this.onClose,
    required this.onMore,
    this.onToggleBookmark,
    this.onOpenGrid,
    this.onPauseExam,
    this.onResumeExam,
  });

  final SessionViewState state;
  final VoidCallback onClose;
  final VoidCallback onMore;
  final VoidCallback? onToggleBookmark;
  final VoidCallback? onOpenGrid;
  final VoidCallback? onPauseExam;
  final VoidCallback? onResumeExam;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final pad = context.pagePadding;
    final time = state.timeRemaining;

    // Compensate for the icon-button hit-area gutter so 44pt controls sit
    // visually flush with the content padding used below.
    final gutter = pad - AppSpace.s;
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, AppSpace.xs, gutter, AppSpace.s),
      child: Column(
        children: [
          Row(
            children: [
              IconActionButton(
                icon: Icons.close_rounded,
                semanticLabel: l.actionClose,
                onPressed: onClose,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.questionProgress(state.index + 1, state.total),
                      style: context.text.labelSmall.copyWith(
                        color: c.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    if (time != null)
                      Text(
                        _format(time),
                        style: context.text.numberSmall.copyWith(
                          fontSize: 17,
                          color: time.inSeconds <= 60
                              ? c.warning
                              : c.textPrimary,
                        ),
                        maxLines: 1,
                      ),
                  ],
                ),
              ),
              if (onPauseExam != null)
                IconActionButton(
                  icon: Icons.pause_circle_outline_rounded,
                  semanticLabel: l.actionPause,
                  onPressed: onPauseExam,
                ),
              if (onResumeExam != null)
                IconActionButton(
                  icon: Icons.play_circle_outline_rounded,
                  semanticLabel: l.actionResume,
                  active: true,
                  onPressed: onResumeExam,
                ),
              if (onOpenGrid != null)
                IconActionButton(
                  icon: Icons.grid_view_rounded,
                  semanticLabel: l.mockQuestionGrid,
                  onPressed: onOpenGrid,
                ),
              if (onToggleBookmark != null)
                IconActionButton(
                  icon: state.question.bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  semanticLabel: state.question.bookmarked
                      ? l.questionBookmarkRemove
                      : l.questionBookmarkAdd,
                  active: state.question.bookmarked,
                  onPressed: onToggleBookmark,
                ),
              IconActionButton(
                icon: Icons.more_horiz_rounded,
                semanticLabel: l.appName,
                onPressed: onMore,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
            child: AppProgressBar(value: state.progress, height: 4),
          ),
        ],
      ),
    );
  }

  String _format(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

/// Slides in under the options once an answer is revealed.
class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.question,
    this.onReport,
    this.onAddNote,
  });

  final QuestionViewState question;
  final VoidCallback? onReport;
  final VoidCallback? onAddNote;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final correct = question.isCorrect;
    final tone = correct ? c.success : c.error;

    return TweenAnimationBuilder<double>(
      key: ValueKey('feedback_${question.id}'),
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.duration(context, AppMotion.base),
      curve: AppMotion.standard,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(top: AppSpace.s),
        padding: const EdgeInsets.all(AppSpace.base),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: c.separator),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct
                      ? Icons.check_circle_rounded
                      : Icons.info_rounded,
                  size: 20,
                  color: tone,
                ),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: Text(
                    correct
                        ? l.questionVerdictCorrect
                        : l.questionVerdictIncorrect,
                    style: context.text.bodyStrong.copyWith(color: tone),
                  ),
                ),
              ],
            ),
            if (!correct && question.correctOptionText != null) ...[
              const SizedBox(height: AppSpace.s),
              Text(
                l.questionCorrectAnswerIs(question.correctOptionText!),
                style: context.text.body,
              ),
            ],
            if (question.explanation != null) ...[
              const SizedBox(height: AppSpace.base),
              Text(
                l.questionExplanation,
                style: context.text.labelSmall.copyWith(
                  color: c.textTertiary,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                question.explanation!,
                style: context.text.body.copyWith(color: c.textSecondary),
              ),
            ],
            if (question.sourceTitle != null) ...[
              const SizedBox(height: AppSpace.m),
              SourceCaption(
                label: l.questionSource,
                title: question.sourceTitle!,
              ),
            ],
            const SizedBox(height: AppSpace.s),
            Row(
              children: [
                if (onAddNote != null)
                  AppButton.ghost(
                    label: l.questionAddNote,
                    icon: Icons.edit_note_rounded,
                    onPressed: onAddNote,
                  ),
                const Spacer(),
                if (onReport != null)
                  AppButton.ghost(
                    label: l.questionReport,
                    onPressed: onReport,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.state,
    required this.isLast,
    required this.onNext,
    this.onPrevious,
    this.onSubmitExam,
  });

  final SessionViewState state;
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onSubmitExam;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final q = state.question;
    final exam = state.mode == SessionMode.exam;

    final canAdvance = exam || q.revealed;
    final label = exam
        ? (isLast ? l.actionSubmit : l.actionNext)
        : (isLast ? l.actionFinish : l.actionNext);

    return StickyActionBar(
      above: AdBannerSlot(visible: state.adVisible),
      child: Row(
        children: [
          if (exam && onPrevious != null) ...[
            Expanded(
              child: AppButton.secondary(
                label: l.actionBack,
                onPressed: state.index == 0 ? null : onPrevious,
              ),
            ),
            const SizedBox(width: AppSpace.m),
          ],
          Expanded(
            flex: 2,
            child: AppButton.primary(
              label: label,
              onPressed: canAdvance
                  ? (exam && isLast ? onSubmitExam ?? onNext : onNext)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-body cover shown when a mock exam is paused. Options are hidden so the
/// user can't peek while the clock is frozen.
class _PausedOverlay extends StatelessWidget {
  const _PausedOverlay({required this.onResume});

  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: c.primarySoft,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.pause_rounded,
                size: 48,
                color: c.primary,
              ),
            ),
            const Gap.l(),
            Text(
              l.mockPausedTitle,
              style: context.text.title,
              textAlign: TextAlign.center,
            ),
            const Gap.s(),
            Text(
              l.mockPausedBody,
              style: context.text.body.copyWith(color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
            const Gap.xl(),
            AppButton.primary(
              label: l.actionResume,
              icon: Icons.play_arrow_rounded,
              onPressed: onResume,
              expand: false,
            ),
          ],
        ),
      ),
    );
  }
}
