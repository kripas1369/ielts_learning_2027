import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/sheets.dart';
import '../../skills/application/skills_audio.dart';
import '../../../l10n/app_localizations.dart';
import '../../mock/presentation/screens/mock_intro_screen.dart';
import '../../mock/presentation/state/mock_view_state.dart';
import '../application/session_controller.dart';
import '../presentation/screens/question_screen.dart';
import '../presentation/screens/report_sheet.dart';
import '../presentation/state/session_view_state.dart';

class QuestionSessionPage extends ConsumerStatefulWidget {
  const QuestionSessionPage({super.key});

  @override
  ConsumerState<QuestionSessionPage> createState() => _QuestionSessionPageState();
}

class _QuestionSessionPageState extends ConsumerState<QuestionSessionPage> {
  Future<void> _openGrid(
    BuildContext context,
    LiveSessionState live,
    SessionController controller,
  ) async {
    final active = live.active;
    if (active == null) return;

    final items = [
      for (var i = 0; i < active.questionIds.length; i++)
        GridItemViewState(
          index: i,
          answered: active.answers.containsKey(active.questionIds[i]),
        ),
    ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => MockQuestionGridSheet(
        items: items,
        currentIndex: active.currentIndex,
        onSelect: controller.goToIndex,
      ),
    );
  }

  Future<void> _openWordHelp(String chipId) async {
    final live = ref.read(sessionControllerProvider);
    final view = live.view;
    if (view == null) return;

    WordHelpChipViewState? chip;
    for (final item in view.question.wordHelp) {
      if (item.id == chipId) {
        chip = item;
        break;
      }
    }
    if (chip == null) return;

    final l = AppL10n.of(context);
    await showAppSheet<void>(
      context: context,
      title: chip.term,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            chip.gloss,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => playTerm(ref, chip!.term),
            icon: const Icon(Icons.volume_up_rounded),
            label: Text(l.questionListen),
          ),
        ],
      ),
    );
  }

  Future<void> _playQuestionAudio() async {
    final live = ref.read(sessionControllerProvider);
    final view = live.view;
    if (view == null) return;

    // Speak Skills only (ttsText / MP3). Never English via fi-FI TTS.
    final text = view.question.ttsText?.trim() ?? '';
    if (text.isEmpty && view.question.audioAsset == null) return;
    await playTerm(
      ref,
      text,
      assetPath: view.question.audioAsset,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LiveSessionState>(sessionControllerProvider, (prev, next) {
      if (next.finishedResult != null && prev?.finishedResult == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) context.go('/session/result');
        });
      }
    });

    final live = ref.watch(sessionControllerProvider);
    final controller = ref.read(sessionControllerProvider.notifier);
    final view = live.view;
    final l = AppL10n.of(context);
    final isExam = live.active?.isExamMode ?? false;

    if (live.isLoading || view == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return QuestionScreen(
      state: view,
      onSelectOption: controller.selectOption,
      onNext: controller.next,
      onExit: () => context.go('/home'),
      onPrevious: isExam ? controller.previous : null,
      onToggleBookmark: isExam ? null : controller.toggleBookmark,
      onOpenGrid: isExam ? () => _openGrid(context, live, controller) : null,
      onSubmitExam: isExam ? controller.submitExam : null,
      onPauseExam: isExam ? controller.pauseExam : null,
      onResumeExam: isExam ? controller.resumeExam : null,
      onOpenWord: isExam ? null : _openWordHelp,
      onPlayAudio: view.question.audioAvailable ? _playQuestionAudio : null,
      onReport: isExam
          ? null
          : () => showReportSheet(
              context: context,
              onSubmit: controller.submitReport,
            ),
      onAddNote: isExam
          ? null
          : () async {
              final progress = ref.read(progressRepositoryProvider);
              final questionId =
                  live.active!.questionIds[live.active!.currentIndex];
              final existing = progress.getNote(questionId) ?? '';
              final noteController = TextEditingController(text: existing);
              await showAppSheet<void>(
                context: context,
                title: l.questionNoteTitle,
                child: TextField(
                  controller: noteController,
                  maxLines: 4,
                  decoration: InputDecoration(hintText: l.questionAddNote),
                ),
                primaryAction: TextButton(
                  onPressed: () async {
                    await controller.saveNote(noteController.text);
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Text(l.actionSave),
                ),
              );
            },
    );
  }
}
