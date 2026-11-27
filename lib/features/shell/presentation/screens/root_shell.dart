import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';

/// Six-tab shell. Presentation only: the caller owns which tab is selected and
/// what each tab renders, so this works with any router.
class RootShell extends StatelessWidget {
  const RootShell({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.body,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.canvas,
      body: body,
      bottomNavigationBar: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.separator)),
          ),
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onSelect,
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l.tabHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.layers_outlined),
              selectedIcon: const Icon(Icons.layers_rounded),
              label: l.tabPractice,
            ),
            NavigationDestination(
              icon: const Icon(Icons.timer_outlined),
              selectedIcon: const Icon(Icons.timer_rounded),
              label: l.tabMock,
            ),
            NavigationDestination(
              icon: const Icon(Icons.translate_outlined),
              selectedIcon: const Icon(Icons.translate_rounded),
              label: l.tabSkills,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights_rounded),
              label: l.tabStats,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l.tabSettings,
            ),
          ],
          ),
        ),
      ),
    );
  }
}
