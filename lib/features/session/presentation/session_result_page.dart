import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/services/app_review_service.dart';
import '../application/session_controller.dart';
import 'screens/session_result_screen.dart';

class SessionResultPage extends ConsumerStatefulWidget {
  const SessionResultPage({super.key});

  @override
  ConsumerState<SessionResultPage> createState() => _SessionResultPageState();
}

class _SessionResultPageState extends ConsumerState<SessionResultPage> {
  bool _checkedReview = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_checkedReview) return;
      _checkedReview = true;
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        AppReviewService.recordSessionAndMaybePrompt(context);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(sessionControllerProvider);
    final result = live.finishedResult;

    if (result == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return SessionResultScreen(
      state: result,
      onReviewAnswers: live.reviewItems.isEmpty
          ? null
          : () => context.push(AppRoutes.sessionReview),
      onDone: () {
        ref.read(sessionControllerProvider.notifier).clearFinishedResult();
        context.go('/home');
      },
    );
  }
}
