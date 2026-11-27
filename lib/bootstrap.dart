import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_root.dart';
import 'core/providers/providers.dart';
import 'core/services/notification_service.dart';
import 'core/storage/storage_service.dart';
import 'data/sources/content_loader.dart';

/// Initializes storage + content, then always runs the app.
///
/// Never leave Apple on the native splash: every await is bounded, failures
/// degrade gracefully, and [runApp] is reached even if init partially fails.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]),
  );

  final notifications = NotificationService();
  final contentLoader = ContentLoader();

  try {
    await StorageService.initialize().timeout(const Duration(seconds: 8));
  } catch (error, stack) {
    debugPrint('StorageService.initialize failed: $error\n$stack');
    try {
      await StorageService.initialize().timeout(const Duration(seconds: 8));
    } catch (error2, stack2) {
      debugPrint('StorageService.initialize retry failed: $error2\n$stack2');
    }
  }

  try {
    await contentLoader.load().timeout(const Duration(seconds: 20));
  } catch (error, stack) {
    debugPrint('ContentLoader.load failed: $error\n$stack');
    try {
      await contentLoader.load().timeout(const Duration(seconds: 15));
    } catch (error2, stack2) {
      debugPrint('ContentLoader.load retry failed: $error2\n$stack2');
      contentLoader.seedEmptyFallback();
    }
  }

  final container = ProviderContainer(
    overrides: [
      contentLoaderProvider.overrideWithValue(contentLoader),
      notificationServiceProvider.overrideWithValue(notifications),
    ],
  );

  try {
    await container
        .read(premiumServiceProvider)
        .initialize()
        .timeout(const Duration(seconds: 5));
  } catch (error, stack) {
    debugPrint('PremiumService.initialize failed: $error\n$stack');
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: AppRoot(notifications: notifications),
    ),
  );

  unawaited(
    Future<void>(() async {
      try {
        await notifications.initialize().timeout(const Duration(seconds: 8));
      } catch (error, stack) {
        debugPrint('Deferred NotificationService.initialize: $error\n$stack');
      }
    }),
  );

  // AdMob after first frame — never block splash / Apple launch.
  // Short delay so the first route paints before UMP / ATT sheets.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(
      Future<void>(() async {
        try {
          await Future<void>.delayed(const Duration(milliseconds: 700));
          await container
              .read(adServiceProvider)
              .initialize()
              .timeout(const Duration(seconds: 20));
        } catch (error, stack) {
          debugPrint('Deferred AdService.initialize: $error\n$stack');
        }
      }),
    );
  });
}
