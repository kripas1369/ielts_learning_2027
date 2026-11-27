import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../settings/application/settings_controller.dart';
import 'screens/onboarding_screen.dart';

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(settingsControllerProvider.notifier);

    return OnboardingScreen(
      onFinish: () async {
        await controller.completeOnboarding();
        await controller.acceptDisclaimer();
        if (context.mounted) context.go('/home');
      },
      onPickTargetDate: () async {
        final picked = await showDatePicker(
          context: context,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
          initialDate: DateTime.now().add(const Duration(days: 90)),
        );
        if (picked != null) await controller.setTargetDate(picked);
      },
    );
  }
}
