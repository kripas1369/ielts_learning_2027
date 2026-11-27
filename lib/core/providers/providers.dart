import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/content_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/sources/content_loader.dart';
import '../../domain/session/session_engine.dart';
import '../../domain/study/study_service.dart';
import '../services/ad_service.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';
import '../services/premium_service.dart';
import '../services/speech_input_service.dart';
import '../../domain/content/word_help_service.dart';

final contentLoaderProvider = Provider<ContentLoader>((ref) {
  throw UnimplementedError('ContentLoader not initialized');
});

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository(ref.watch(contentLoaderProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(),
);

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(),
);

/// Bump after Hive progress/meta writes so home/stats recompute.
final progressEpochProvider = StateProvider<int>((ref) => 0);

/// Bump after rewarded ad unlocks so mock hub lock state refreshes.
final adUnlockEpochProvider = StateProvider<int>((ref) => 0);

final studyServiceProvider = Provider<StudyService>((ref) {
  return StudyService(ref.watch(progressRepositoryProvider));
});

final sessionEngineProvider = Provider<SessionEngine>((ref) {
  return SessionEngine(
    content: ref.watch(contentRepositoryProvider),
    progress: ref.watch(progressRepositoryProvider),
  );
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});

final speechInputServiceProvider = Provider<SpeechInputService>((ref) {
  final service = SpeechInputService();
  ref.onDispose(service.dispose);
  return service;
});

final wordHelpServiceProvider = Provider<WordHelpService>((ref) {
  return WordHelpService(ref.watch(contentRepositoryProvider));
});

final premiumServiceProvider = Provider<PremiumService>((ref) {
  // Do not depend on content.config at first frame — billing is off in
  // early-access and a content-load failure must not crash splash → UI.
  final service = PremiumService(
    ref.watch(settingsRepositoryProvider),
    productId: 'ielts_learning_2027_lifetime',
  );
  ref.onDispose(service.dispose);
  return service;
});

final adServiceProvider = Provider<AdService>((ref) {
  final service = AdService();
  ref.onDispose(service.dispose);
  return service;
});
