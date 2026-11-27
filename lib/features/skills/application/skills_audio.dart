import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/providers.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/widgets/misc.dart';
import '../../settings/application/settings_controller.dart';

/// Returns cleaned Skills text ready for TTS.
String speechText(String text) => AudioService.normalizeSpeech(text);

/// Plays German speech when sounds are enabled in settings.
///
/// The bundled recording for [text] is used when it exists (see `AudioAssets`).
/// [assetPath] overrides that lookup. [slow] plays the slow, clear recording.
Future<void> playTerm(
  WidgetRef ref,
  String text, {
  String? assetPath,
  bool slow = false,
}) async {
  final settings = ref.read(settingsControllerProvider);
  if (!settings.soundsOn) return;
  if (settings.hapticsOn) AppHaptics.select();
  await ref
      .read(audioServiceProvider)
      .speakText(text, assetPath: assetPath, slow: slow);
}

/// Autoplay when the user opted in (new card, listening mode, etc.).
Future<void> maybeAutoplay(
  WidgetRef ref,
  String text, {
  String? assetPath,
}) async {
  final settings = ref.read(settingsControllerProvider);
  if (!settings.soundsOn || !settings.autoplayAudio) return;
  await ref.read(audioServiceProvider).speakText(text, assetPath: assetPath);
  // Note: autoplay always uses normal pace.
}

/// Stops any in-flight Skills speech (session exit, page dispose).
Future<void> stopAudio(WidgetRef ref) async {
  await ref.read(audioServiceProvider).stop();
}
