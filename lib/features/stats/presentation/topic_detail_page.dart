import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import 'screens/history_screen.dart';

class TopicDetailPage extends ConsumerWidget {
  const TopicDetailPage({super.key, required this.topicId});

  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(progressRepositoryProvider);
    final topic = content.getTopic(topicId);

    if (topic == null) {
      return const Scaffold(body: Center(child: Text('Topic not found')));
    }

    final questions = content.getQuestionsByTopic(topicId);
    var answered = 0;
    var correct = 0;
    var mistakes = 0;
    for (final q in questions) {
      final p = progress.getQuestionProgress(q.id);
      if (p.answered > 0) answered++;
      correct += p.correct;
      if (p.wrong > 0) mistakes++;
    }
    final accuracy = answered == 0 ? 0 : ((correct / answered) * 100).round();

    return TopicDetailScreen(
      title: topic.title,
      accuracyPercent: accuracy,
      answeredCount: answered,
      questionCount: questions.length,
      mistakeCount: mistakes,
      onPractice: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.topic,
        topicId: topicId,
        resume: false,
      ),
      onReviewMistakes: () => context.push(AppRoutes.practiceMistakes),
    );
  }
}
