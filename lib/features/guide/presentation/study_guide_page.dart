import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import '../application/study_guide_provider.dart';
import 'screens/study_guide_screen.dart';

class StudyGuidePage extends ConsumerWidget {
  const StudyGuidePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(studyGuideProvider);

    return StudyGuideScreen(
      sections: sections,
      onOpenArticle: (article) {
        context.push(AppRoutes.studyGuideArticle, extra: article);
      },
      onOpenPaywall: () => context.push(AppRoutes.premium),
    );
  }
}

class GuideArticlePage extends ConsumerWidget {
  const GuideArticlePage({super.key, required this.article});

  final GuideArticleViewState article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GuideArticleScreen(
      article: article,
      onPracticeTopic: () {
        context.pop();
        startSessionAndGo(
          ref,
          context,
          kind: SessionKind.topic,
          topicId: article.id.replaceAll('_overview', ''),
          resume: false,
        );
      },
    );
  }
}
