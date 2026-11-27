import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'screens/root_shell.dart';

/// Tab shell glue: connects [RootShell] to [StatefulNavigationShell].
class MainShellPage extends ConsumerWidget {
  const MainShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RootShell(
      currentIndex: navigationShell.currentIndex,
      onSelect: navigationShell.goBranch,
      body: navigationShell,
    );
  }
}
