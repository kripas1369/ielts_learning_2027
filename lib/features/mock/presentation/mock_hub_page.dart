import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/session_navigation.dart';
import '../../../domain/session/session_models.dart';
import '../application/mock_hub_provider.dart';
import '../presentation/state/mock_view_state.dart';
import 'ad_unlock_sheet.dart';
import 'screens/mock_hub_screen.dart';
import 'screens/mock_intro_screen.dart';

class MockHubPage extends ConsumerWidget {
  const MockHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mockHubProvider);
    final content = ref.read(contentRepositoryProvider);

    return MockHubScreen(
      state: state,
      onOpenMock: (id) {
        final mock = content.getMock(id);
        if (mock == null) return;
        context.push('${AppRoutes.mockIntro}/$id');
      },
      onOpenSimulator: () => startSessionAndGo(
        ref,
        context,
        kind: SessionKind.mock,
        count: 20,
        resume: false,
        customTitle: 'Exam simulator',
        examDurationMinutes: 30,
      ),
      onOpenExamDayMode: () => context.push(AppRoutes.homeCountdown),
      onUnlockContent: (contentId, title) async {
        final unlocked = await showAdUnlockSheet(
          context: context,
          ref: ref,
          contentId: contentId,
          contentTitle: title,
        );
        if (!unlocked || !context.mounted) return;
        if (contentId == AdConfig.examSimulatorId) {
          await startSessionAndGo(
            ref,
            context,
            kind: SessionKind.mock,
            count: 20,
            resume: false,
            customTitle: 'Exam simulator',
            examDurationMinutes: 30,
          );
        } else if (contentId == AdConfig.examDayModeId) {
          context.push(AppRoutes.homeCountdown);
        } else {
          context.push('${AppRoutes.mockIntro}/$contentId');
        }
      },
    );
  }
}

class MockIntroPage extends ConsumerWidget {
  const MockIntroPage({super.key, required this.mockId});

  final String mockId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mock = ref.read(contentRepositoryProvider).getMock(mockId);
    if (mock == null) {
      return const Scaffold(body: Center(child: Text('Mock not found')));
    }

    final premium = ref.watch(premiumServiceProvider);
    final ads = ref.watch(adServiceProvider);
    ref.watch(adUnlockEpochProvider);
    final locked = ads.isMockLocked(
      mock.id,
      purchasedPremium: premium.purchasedPremium,
    );

    return MockIntroScreen(
      mock: MockItemViewState(
        id: mock.id,
        title: mock.title,
        questionCount: mock.questionCount,
        minutes: mock.minutes,
        locked: locked,
      ),
      onStart: () async {
        if (locked) {
          final unlocked = await showAdUnlockSheet(
            context: context,
            ref: ref,
            contentId: mock.id,
            contentTitle: mock.title,
          );
          if (!unlocked || !context.mounted) return;
        }
        await startSessionAndGo(
          ref,
          context,
          kind: SessionKind.mock,
          mockId: mock.id,
          count: mock.questionCount,
          resume: false,
          customTitle: mock.title,
          examDurationMinutes: mock.minutes,
        );
      },
      onCancel: () => context.pop(),
    );
  }
}
