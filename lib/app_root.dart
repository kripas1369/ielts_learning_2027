import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/routing/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/services/notification_strings.dart';
import 'features/settings/application/settings_controller.dart';

/// Riverpod-aware root: theme, locale, and router from persisted settings.
class AppRoot extends ConsumerStatefulWidget {
  const AppRoot({super.key, required this.notifications});

  final NotificationService notifications;

  @override
  ConsumerState<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends ConsumerState<AppRoot> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final controller = ref.read(settingsControllerProvider.notifier);
        await controller
            .refreshNotificationPermission()
            .timeout(const Duration(seconds: 3));
        final settings = ref.read(settingsControllerProvider);
        if (settings.remindersEnabled) {
          await widget.notifications.applySettings(
            settings,
            strings: NotificationStrings.forLanguage(settings.uiLanguageCode),
          );
        }
        final payload = widget.notifications.consumeLaunchPayload();
        if (payload != null && mounted) {
          ref.read(routerProvider).go('/home');
        }
      } catch (error, stack) {
        debugPrint('Post-frame notification setup failed: $error\n$stack');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final router = ref.watch(routerProvider);

    return IeltsLearningApp(
      routerConfig: router,
      themeMode: ThemeMode.values[settings.themeModeIndex.clamp(0, 2)],
      locale: Locale(settings.uiLanguageCode),
    );
  }
}
