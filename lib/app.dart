import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/force_update_gate.dart';
import 'l10n/app_localizations.dart';

/// Application chrome: theme, localization and the root widget.
///
/// Deliberately dumb. Whoever owns routing supplies [home] or [routerConfig];
/// this widget only guarantees that every screen below it gets the same theme
/// and locale.
class IeltsLearningApp extends StatelessWidget {
  const IeltsLearningApp({
    super.key,
    this.home,
    this.routerConfig,
    this.themeMode = ThemeMode.system,
    this.locale,
    this.accent,
  }) : assert(
         home != null || routerConfig != null,
         'Provide either home or routerConfig',
       );

  final Widget? home;
  final RouterConfig<Object>? routerConfig;
  final ThemeMode themeMode;
  final Locale? locale;

  /// Brand accent override. IELTS Learning 2027 uses IELTS indigo by default.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final common = (
      onGenerateTitle: (BuildContext context) => AppL10n.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(accent: accent),
      darkTheme: AppTheme.dark(accent: accent),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppL10n.localizationsDelegates,
      supportedLocales: AppL10n.supportedLocales,
    );

    if (routerConfig != null) {
      return MaterialApp.router(
        onGenerateTitle: common.onGenerateTitle,
        debugShowCheckedModeBanner: common.debugShowCheckedModeBanner,
        theme: common.theme,
        darkTheme: common.darkTheme,
        themeMode: common.themeMode,
        locale: common.locale,
        localizationsDelegates: common.localizationsDelegates,
        supportedLocales: common.supportedLocales,
        routerConfig: routerConfig,
        builder: (context, child) =>
            ForceUpdateGate(child: child ?? const SizedBox.shrink()),
      );
    }

    return MaterialApp(
      onGenerateTitle: common.onGenerateTitle,
      debugShowCheckedModeBanner: common.debugShowCheckedModeBanner,
      theme: common.theme,
      darkTheme: common.darkTheme,
      themeMode: common.themeMode,
      locale: common.locale,
      localizationsDelegates: common.localizationsDelegates,
      supportedLocales: common.supportedLocales,
      home: home,
    );
  }
}
