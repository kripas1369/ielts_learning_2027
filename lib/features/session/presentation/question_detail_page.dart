import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../data/mappers/question_mapper.dart';
import '../../../domain/session/session_models.dart';
import '../../settings/application/settings_controller.dart';
import 'screens/question_detail_screen.dart';

class QuestionDetailPage extends ConsumerWidget {
  const QuestionDetailPage({super.key, required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressRepositoryProvider);
    final settings = ref.watch(settingsControllerProvider);
    final question = content.getQuestion(questionId);

    if (question == null) {
      return const Scaffold(
        body: Center(child: Text('Question not found')),
      );
    }

    final topic = content.getTopic(question.topicId);
    final view = QuestionMapper.toViewState(
      question: question,
      topicTitle: topic?.title ?? 'Practice',
      bilingual: settings.bilingualQuestions,
      questionLanguageCode: settings.questionLanguageCode,
      bookmarked: progress.isBookmarked(questionId),
      hasNote: progress.getNote(questionId)?.isNotEmpty ?? false,
      revealed: true,
      isCorrect: true,
    );

    return QuestionDetailScreen(
      question: view,
      note: progress.getNote(questionId),
      onToggleBookmark: () async {
        final next = !progress.isBookmarked(questionId);
        await ref.read(progressRepositoryProvider).setBookmark(questionId, next);
      },
      onPracticeSimilar: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.topic,
        topicId: question.topicId,
        resume: false,
      ),
    );
  }
}
