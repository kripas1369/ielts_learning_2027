import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../session/presentation/screens/session_result_screen.dart';
import '../../session/presentation/state/session_view_state.dart';

/// Holds the latest Skills session result until the result page is dismissed.
final skillsResultProvider = StateProvider<SessionResultViewState?>(
  (ref) => null,
);

class SkillsResultPage extends ConsumerWidget {
  const SkillsResultPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(skillsResultProvider);

    if (result == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return SessionResultScreen(
      state: result,
      onDone: () {
        ref.read(skillsResultProvider.notifier).state = null;
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/skills');
        }
      },
    );
  }
}
