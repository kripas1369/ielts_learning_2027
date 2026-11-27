import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/providers.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../domain/content/content_models.dart';
import '../presentation/state/practice_view_state.dart';

enum QuestionSearchFilter { all, weak, unseen, bookmarked, incorrect }

bool matchesQuestionSearchFilter(
  String questionId,
  QuestionSearchFilter filter,
  ProgressRepository progress,
) {
  return switch (filter) {
    QuestionSearchFilter.all => true,
    QuestionSearchFilter.weak =>
      (progress.getQuestionProgress(questionId).accuracyPercent ?? 100) < 70,
    QuestionSearchFilter.unseen =>
      progress.getQuestionProgress(questionId).answered == 0,
    QuestionSearchFilter.bookmarked => progress.isBookmarked(questionId),
    QuestionSearchFilter.incorrect =>
      progress.getQuestionProgress(questionId).wrong > 0,
  };
}

/// Maps repository data to question list rows for mistakes, saved, and search.
final practiceListProvider = Provider<PracticeListData>((ref) {
  final content = ref.watch(contentRepositoryProvider);
  final progress = ref.watch(progressRepositoryProvider);

  List<QuestionListItemViewState> mistakes() {
    return progress.mistakeQuestionIds().map((id) {
      final question = content.getQuestion(id);
      if (question == null) return null;
      final topic = content.getTopic(question.topicId);
      final p = progress.getQuestionProgress(id);
      return QuestionListItemViewState(
        id: id,
        prompt: question.prompt,
        topicTitle: topic?.title ?? 'Practice',
        wrongCount: p.wrong,
      );
    }).whereType<QuestionListItemViewState>().toList();
  }

  List<QuestionListItemViewState> saved() {
    return progress.savedQuestionIds().map((id) {
      final question = content.getQuestion(id);
      if (question == null) return null;
      final topic = content.getTopic(question.topicId);
      return QuestionListItemViewState(
        id: id,
        prompt: question.prompt,
        topicTitle: topic?.title ?? 'Practice',
        tagLabel: 'Saved',
      );
    }).whereType<QuestionListItemViewState>().toList();
  }

  List<QuestionListItemViewState> search(
    String query, {
    QuestionSearchFilter filter = QuestionSearchFilter.all,
  }) {
    final q = query.trim().toLowerCase();
    Iterable<Question> pool;
    if (q.isEmpty) {
      pool = content.getAllQuestions();
    } else {
      pool = content.searchQuestions(q);
    }

    return pool
        .where((question) => matchesQuestionSearchFilter(
          question.id,
          filter,
          progress,
        ))
        .map((question) {
          final topic = content.getTopic(question.topicId);
          final p = progress.getQuestionProgress(question.id);
          return QuestionListItemViewState(
            id: question.id,
            prompt: question.prompt,
            topicTitle: topic?.title ?? 'Practice',
            wrongCount: p.wrong > 0 ? p.wrong : null,
            tagLabel: progress.isBookmarked(question.id) ? 'Saved' : null,
          );
        })
        .toList();
  }

  return PracticeListData(
    mistakes: mistakes,
    saved: saved,
    search: search,
  );
});

class PracticeListData {
  const PracticeListData({
    required this.mistakes,
    required this.saved,
    required this.search,
  });

  final List<QuestionListItemViewState> Function() mistakes;
  final List<QuestionListItemViewState> Function() saved;
  final List<QuestionListItemViewState> Function(
    String query, {
    QuestionSearchFilter filter,
  }) search;
}
