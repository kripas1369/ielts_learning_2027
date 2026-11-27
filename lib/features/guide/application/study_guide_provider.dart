import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/premium_access.dart';
import '../../../core/providers/providers.dart';
import '../../guide/presentation/screens/study_guide_screen.dart';

/// Study guide sections from the bundled JSON pack, falling back to topics.
final studyGuideProvider = Provider<List<GuideSectionViewState>>((ref) {
  final content = ref.watch(contentRepositoryProvider);
  final premium = ref.watch(premiumServiceProvider);
  final articles = content.getStudyArticles();

  return content.getTopics().map((topic) {
    final topicArticles = articles.where((a) => a.topicId == topic.id).toList();
    final questions = content.getQuestionsByTopic(topic.id);
    return GuideSectionViewState(
      id: topic.id,
      title: topic.title,
      locked: PremiumAccess.isLocked(
        !premium.isPremium && topic.premiumLocked,
      ),
      articles: topicArticles.isNotEmpty
          ? [
              for (final article in topicArticles)
                GuideArticleViewState(
                  id: article.id,
                  title: article.title,
                  summary: article.summary,
                  sourceTitle: article.sourceTitle,
                  body: article.body,
                ),
            ]
          : [
              GuideArticleViewState(
                id: '${topic.id}_overview',
                title: topic.title,
                summary: '${questions.length} practice questions',
                sourceTitle: questions.firstOrNull?.sourceTitle,
                body: questions.firstOrNull?.explanation != null
                    ? [questions.first.explanation!]
                    : [
                        'Practise questions in this topic to strengthen your '
                        'IELTS skills.',
                      ],
              ),
            ],
    );
  }).toList();
});
