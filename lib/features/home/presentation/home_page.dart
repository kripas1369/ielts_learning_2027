import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../books/presentation/books_page.dart';
import '../../settings/application/settings_controller.dart';
import '../application/home_provider.dart';
import 'screens/home_screen.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  var _disclaimerScheduled = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeViewProvider);
    final settings = ref.watch(settingsControllerProvider);

    if (settings.onboardingComplete &&
        !settings.disclaimerAccepted &&
        !_disclaimerScheduled) {
      _disclaimerScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showDisclaimer(context);
      });
    }

    return HomeScreen(
      state: state,
      onStartDailyChallenge: () => startSessionAndGo(
        ref,
        context,
        kind: state.isFirstRun ? SessionKind.quick : SessionKind.daily,
        resume: false,
      ),
      onContinueSession: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.continueSession,
      ),
      onOpenMock: () => context.go('/mock'),
      onOpenSkills: () => context.go('/skills'),
      onOpenTopic: (topicId) => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.topic,
        topicId: topicId,
        resume: false,
      ),
      onOpenTopics: () => context.push(AppRoutes.practiceTopics),
      onOpenStudyGuide: () => context.push(AppRoutes.studyGuide),
      onOpenSaved: () => context.push(AppRoutes.practiceSaved),
      onOpenMistakes: () => context.push(AppRoutes.practiceMistakes),
      onOpenCountdown: () => context.push(AppRoutes.homeCountdown),
      onOpenStats: () => context.go(AppRoutes.stats),
      onOpenSearch: () => context.push(AppRoutes.practiceSearch),
      onOpenListening: () => context.push(AppRoutes.skillsListening),
      onOpenWriting: () => context.push(AppRoutes.skillsWriting),
      onOpenSpeaking: () => context.push(AppRoutes.skillsSpeaking),
      onOpenBooks: () => context.push(AppRoutes.books),
      onOpenBook: (book) => openIeltsBook(context, ref, book),
    );
  }

  Future<void> _showDisclaimer(BuildContext context) async {
    final l = AppL10n.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l.disclaimerTitle),
          content: Text(l.disclaimerBody),
          actions: [
            TextButton(
              onPressed: () async {
                await ref
                    .read(settingsControllerProvider.notifier)
                    .acceptDisclaimer();
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: Text(l.disclaimerContinue),
            ),
          ],
        );
      },
    );
  }
}
