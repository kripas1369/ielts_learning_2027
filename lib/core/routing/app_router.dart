import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/guide/presentation/screens/study_guide_screen.dart';
import '../../features/guide/presentation/study_guide_page.dart';
import '../../features/skills/presentation/skills_words_page.dart';
import '../../features/skills/presentation/skills_hub_page.dart';
import '../../features/courses/presentation/course_lesson_page.dart';
import '../../features/courses/presentation/course_list_page.dart';
import '../../features/listening/presentation/listening_hub_page.dart';
import '../../features/books/presentation/books_page.dart';
import '../../features/speaking/presentation/speaking_page.dart';
import '../../features/writing/presentation/writing_hub_page.dart';
import '../../features/writing/presentation/writing_page.dart';
import '../../features/listening/presentation/listening_scenario_page.dart';
import '../../features/skills/presentation/skills_phrases_page.dart';
import '../../features/sentences/presentation/sentence_builder_page.dart';
import '../../features/skills/presentation/skills_result_page.dart';
import '../../features/skills/presentation/skills_session_page.dart';
import '../../features/skills/presentation/screens/skills_dashboard_screen.dart';
import '../../features/home/presentation/countdown_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/mock/presentation/mock_hub_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/practice/presentation/mistakes_page.dart';
import '../../features/practice/presentation/practice_hub_page.dart';
import '../../features/practice/presentation/saved_questions_page.dart';
import '../../features/practice/presentation/search_page.dart';
import '../../features/practice/presentation/topic_list_page.dart';
import '../../features/premium/presentation/paywall_page.dart';
import '../../features/session/presentation/question_detail_page.dart';
import '../../features/session/presentation/question_session_page.dart';
import '../../features/session/presentation/session_result_page.dart';
import '../../features/session/presentation/session_review_page.dart';
import '../../features/settings/application/settings_controller.dart';
import '../../features/settings/presentation/about_page.dart';
import '../../features/settings/presentation/backup_page.dart';
import '../../features/settings/presentation/legal_page.dart';
import '../../features/settings/presentation/notification_settings_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/settings/presentation/sources_page.dart';
import '../../features/shell/presentation/main_shell_page.dart';
import '../../features/stats/presentation/history_page.dart';
import '../../features/stats/presentation/vocab_progress_page.dart';
import '../../features/stats/presentation/stats_page.dart';
import '../../features/stats/presentation/topic_detail_page.dart';
import '../config/app_flags.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(routerRefreshProvider);

  const initialRoute = String.fromEnvironment(
    'INITIAL_ROUTE',
    defaultValue: AppRoutes.home,
  );
  const skipOnboarding = bool.fromEnvironment('SKIP_ONBOARDING');

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialRoute,
    refreshListenable: refresh,
    redirect: (context, state) {
      final complete =
          skipOnboarding ||
          ref.read(settingsControllerProvider).onboardingComplete;
      final onOnboarding = state.matchedLocation == AppRoutes.onboarding;
      final onPaywall = state.matchedLocation == AppRoutes.premium;

      if (!complete && !onOnboarding) return AppRoutes.onboarding;
      if (complete && onOnboarding) return AppRoutes.home;
      // Early-access: no paywall / dormant IAP surface for store review.
      if (AppFlags.fullFreeForTesting && onPaywall) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.session,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const QuestionSessionPage(),
      ),
      GoRoute(
        path: AppRoutes.sessionResult,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SessionResultPage(),
      ),
      GoRoute(
        path: AppRoutes.skillsResult,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SkillsResultPage(),
      ),
      GoRoute(
        path: AppRoutes.sessionReview,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SessionReviewPage(),
      ),
      GoRoute(
        path: '${AppRoutes.questionDetail}/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            QuestionDetailPage(questionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.books,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BooksPage(),
      ),
      GoRoute(
        path: AppRoutes.studyGuide,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StudyGuidePage(),
      ),
      GoRoute(
        path: AppRoutes.studyGuideArticle,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            GuideArticlePage(article: state.extra! as GuideArticleViewState),
      ),
      GoRoute(
        path: '${AppRoutes.mockIntro}/:mockId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            MockIntroPage(mockId: state.pathParameters['mockId']!),
      ),
      GoRoute(
        path: AppRoutes.premium,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: const PaywallPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellPage(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
                routes: [
                  GoRoute(
                    path: 'countdown',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const CountdownPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.practice,
                builder: (context, state) => const PracticeHubPage(),
                routes: [
                  GoRoute(
                    path: 'topics',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const TopicListPage(),
                  ),
                  GoRoute(
                    path: 'mistakes',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const MistakesPage(),
                  ),
                  GoRoute(
                    path: 'saved',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const SavedQuestionsPage(),
                  ),
                  GoRoute(
                    path: 'search',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const SearchPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mock',
                builder: (context, state) => const MockHubPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/skills',
                builder: (context, state) => const SkillsHubPage(),
                routes: [
                  GoRoute(
                    path: 'words',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => SkillsWordsPage(
                      categoryId: state.uri.queryParameters['category'],
                    ),
                  ),
                  GoRoute(
                    path: 'courses',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const CourseListPage(),
                    routes: [
                      GoRoute(
                        path: ':unitId',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => CourseLessonPage(
                          unitId: state.pathParameters['unitId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'writing',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const WritingHubPage(),
                    routes: [
                      GoRoute(
                        path: ':templateId',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => WritingPage(
                          templateId: state.pathParameters['templateId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'speaking',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const SpeakingPage(),
                  ),
                  GoRoute(
                    path: 'listening',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const ListeningHubPage(),
                    routes: [
                      GoRoute(
                        path: ':scenarioId',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => ListeningScenarioPage(
                          scenarioId: state.pathParameters['scenarioId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'builder',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => SentenceBuilderPage(
                      unitId: state.uri.queryParameters['unit'],
                    ),
                  ),
                  GoRoute(
                    path: 'session/:mode',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => SkillsSessionPage(
                      mode: SkillsMode.values.byName(
                        state.pathParameters['mode']!,
                      ),
                      categoryId: state.uri.queryParameters['category'],
                    ),
                  ),
                  GoRoute(
                    path: 'phrases',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const SkillsPhrasesPage(),
                    routes: [
                      GoRoute(
                        path: ':categoryId',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => SkillsPhrasesPage(
                          categoryId: state.pathParameters['categoryId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stats,
                builder: (context, state) => const StatsPage(),
                routes: [
                  GoRoute(
                    path: 'history',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const HistoryPage(),
                  ),
                  GoRoute(
                    path: 'achievements',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const AchievementsPage(),
                  ),
                  GoRoute(
                    path: 'vocabulary',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const VocabProgressPage(),
                  ),
                  GoRoute(
                    path: 'topic/:topicId',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => TopicDetailPage(
                      topicId: state.pathParameters['topicId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsPage(),
                routes: [
                  GoRoute(
                    path: 'notifications',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) =>
                        const NotificationSettingsPage(),
                  ),
                  GoRoute(
                    path: 'backup',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const BackupPage(),
                  ),
                  GoRoute(
                    path: 'about',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const AboutPage(),
                  ),
                  GoRoute(
                    path: 'sources',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const SourcesPage(),
                  ),
                  GoRoute(
                    path: 'privacy',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const PrivacyPage(),
                  ),
                  GoRoute(
                    path: 'terms',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const TermsPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

final routerRefreshProvider = Provider<RouterRefreshNotifier>((ref) {
  final notifier = RouterRefreshNotifier();
  ref.onDispose(notifier.dispose);
  ref.listen(settingsControllerProvider, (previous, next) => notifier.notify());
  return notifier;
});

class RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}
