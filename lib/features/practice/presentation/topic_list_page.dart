import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import '../application/practice_hub_provider.dart';
import 'screens/topic_list_screen.dart';

class TopicListPage extends ConsumerStatefulWidget {
  const TopicListPage({super.key});

  @override
  ConsumerState<TopicListPage> createState() => _TopicListPageState();
}

class _TopicListPageState extends ConsumerState<TopicListPage> {
  TopicFilter _filter = TopicFilter.all;

  @override
  Widget build(BuildContext context) {
    final hub = ref.watch(practiceHubProvider);

    return TopicListScreen(
      topics: hub.topics,
      filter: _filter,
      onFilterChanged: (filter) => setState(() => _filter = filter),
      onOpenTopic: (topicId) => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.topic,
        topicId: topicId,
        resume: false,
      ),
      onOpenPaywall: () => context.push(AppRoutes.premium),
      status: hub.status,
    );
  }
}
