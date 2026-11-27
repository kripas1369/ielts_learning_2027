import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/answer_option.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/session_view_state.dart';

/// Read-only view of a single question, opened from the mistake bank, saved
/// list, search or a session review. Nothing here is answerable.
class QuestionDetailScreen extends StatelessWidget {
  const QuestionDetailScreen({
    super.key,
    required this.question,
    required this.onToggleBookmark,
    this.note,
    this.onEditNote,
    this.onPlayAudio,
    this.onPracticeSimilar,
    this.yourAnswerText,
  });

  final QuestionViewState question;
  final VoidCallback onToggleBookmark;
  final String? note;
  final VoidCallback? onEditNote;
  final VoidCallback? onPlayAudio;
  final VoidCallback? onPracticeSimilar;

  /// What the user chose last time, when it was not the correct option.
  final String? yourAnswerText;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppScaffold(
      title: question.topicTitle,
      actions: [
        IconActionButton(
          icon: question.bookmarked
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          semanticLabel: question.bookmarked
              ? l.questionBookmarkRemove
              : l.questionBookmarkAdd,
          active: question.bookmarked,
          onPressed: onToggleBookmark,
        ),
      ],
      bottom: onPracticeSimilar == null
          ? null
          : StickyActionBar(
              child: AppButton.secondary(
                label: l.questionPracticeSimilar,
                onPressed: onPracticeSimilar,
              ),
            ),
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(question.prompt, style: context.text.question),
                ),
              ),
              if (question.audioAvailable && onPlayAudio != null) ...[
                const SizedBox(width: AppSpace.s),
                AudioIconButton(
                  available: true,
                  playing: question.audioPlaying,
                  semanticLabel: l.questionListen,
                  onPressed: onPlayAudio!,
                ),
              ],
            ],
          ),
          if (question.promptSecondary != null) ...[
            const Gap.s(),
            Text(
              question.promptSecondary!,
              style: context.text.body.copyWith(color: c.textSecondary),
            ),
          ],
          const Gap.xl(),
          for (final option in question.options)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.m),
              child: AnswerOption(
                letter: option.letter,
                text: option.text,
                state: option.state == AnswerVisualState.correct
                    ? AnswerVisualState.correctNotChosen
                    : AnswerVisualState.disabled,
                stateDescription:
                    option.state == AnswerVisualState.correct
                    ? l.questionVerdictCorrect
                    : null,
                onTap: null,
              ),
            ),
          if (yourAnswerText != null) ...[
            const Gap.s(),
            Row(
              children: [
                Icon(Icons.history_rounded, size: 16, color: c.textTertiary),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: Text(
                    '${l.questionYourAnswer}: $yourAnswerText',
                    style: context.text.caption.copyWith(
                      color: c.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (question.explanation != null)
            AppSection(
              title: l.questionExplanation,
              child: Text(
                question.explanation!,
                style: context.text.body.copyWith(color: c.textSecondary),
              ),
            ),
          if (question.sourceTitle != null) ...[
            const Gap.m(),
            SourceCaption(
              label: l.questionSource,
              title: question.sourceTitle!,
            ),
          ],
          AppSection(
            title: l.questionNoteTitle,
            trailing: onEditNote == null
                ? null
                : TextButton(
                    onPressed: onEditNote,
                    child: Text(
                      note == null ? l.questionAddNote : l.actionSave,
                    ),
                  ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpace.base),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: c.separator),
              ),
              child: Text(
                note ?? l.questionAddNote,
                style: context.text.body.copyWith(
                  color: note == null ? c.textTertiary : c.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
