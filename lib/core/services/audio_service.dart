import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'audio_assets.dart';

/// Speaks English IELTS content.
///
/// Two backends, in order of preference:
///   1. A bundled MP3 for the exact text (see [AudioAssets]).
///   2. On-device TTS via `flutter_tts`. Picks a natural human English voice
///      (excluding Apple novelty/robotic voices like Rocko/Zarvox) and routes
///      iOS audio to the main loudspeaker so it stays loud and clear even after
///      using the microphone in Speaking practice.
class AudioService {
  AudioService() : _tts = FlutterTts(), _player = AudioPlayer();

  final FlutterTts _tts;
  final AudioPlayer _player;

  /// TTS rates (flutter_tts scale, 0.0–1.0).
  static const normalSpeechRate = 0.50;
  static const slowSpeechRate = 0.36;

  /// Apple novelty / robotic / cartoon voices that report an `en-*` locale.
  static const _noveltyVoices = <String>{
    'albert',
    'bad news',
    'bahh',
    'bells',
    'boing',
    'bubbles',
    'cellos',
    'eddy',
    'flo',
    'fred',
    'good news',
    'grandma',
    'grandpa',
    'jester',
    'junior',
    'kathy',
    'organ',
    'ralph',
    'reed',
    'rocko',
    'sandy',
    'shelley',
    'superstar',
    'trinoids',
    'whisper',
    'wobble',
    'zarvox',
  };

  /// Preferred natural human English voices (UK / AU / US).
  static const _preferredHumanVoices = <String>{
    'daniel',
    'serena',
    'martha',
    'arthur',
    'oliver',
    'kate',
    'stephanie',
    'karen',
    'lee',
    'matilda',
    'samantha',
    'ava',
    'allison',
    'nicky',
    'aaron',
    'siri',
  };

  var _initialized = false;
  var _voiceChosen = false;
  String? _lastText;

  /// Strips generator suffixes like "kiitos 2" before speaking.
  static String normalizeSpeech(String text) {
    return text.replaceAll(RegExp(r'\s+\d+$'), '').trim();
  }

  Future<void> _configureIosPlayback() async {
    if (kIsWeb || !Platform.isIOS) return;
    try {
      await _tts.setSharedInstance(true);
      await _tts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ],
        IosTextToSpeechAudioMode.spokenAudio,
      );
    } catch (_) {
      // Best-effort; continue with default audio session.
    }
  }

  Future<void> _ensureInit() async {
    if (_initialized) return;
    await _configureIosPlayback();
    await _tts.setLanguage('en-GB');
    await _tts.setSpeechRate(normalSpeechRate);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _initialized = true;
  }

  /// Choose the best installed natural English voice (preferring British/Australian
  /// human voices common in IELTS Listening, then US English).
  Future<void> _pickBestVoice() async {
    if (_voiceChosen) return;
    try {
      final voices = await _tts.getVoices;
      if (voices is! List) {
        debugPrint('TTS: getVoices returned no list; will retry on next speech');
        return;
      }

      final english = <Map<String, String>>[];
      for (final v in voices) {
        if (v is! Map) continue;
        final locale = (v['locale'] ?? v['language'])?.toString() ?? '';
        if (!locale.toLowerCase().startsWith('en')) continue;
        final map = v.map((k, val) => MapEntry(k.toString(), val.toString()));
        final name = (map['name'] ?? '').toLowerCase();
        final id = (map['identifier'] ?? '').toLowerCase();
        // Skip Apple novelty/eloquence/robotic voices.
        if (id.contains('eloquence') ||
            id.contains('speech.synthesis.voice.')) {
          if (_noveltyVoices.any((bad) => name.contains(bad))) continue;
        }
        if (_noveltyVoices.any((bad) => name == bad || name.startsWith('$bad '))) {
          continue;
        }
        english.add(map);
      }
      debugPrint('TTS: ${english.length} natural English voice(s) installed');
      if (english.isEmpty) {
        debugPrint(
          'TTS: NO natural English voice installed. Download one in Settings > '
          'Accessibility > Spoken Content > Voices > English.',
        );
        return;
      }

      int score(Map<String, String> voice) {
        final name = (voice['name'] ?? '').toLowerCase();
        final quality = (voice['quality'] ?? '').toLowerCase();
        final locale = (voice['locale'] ?? voice['language'] ?? '')
            .toLowerCase();
        // Higher is better.
        var s = 0;
        if (_preferredHumanVoices.any((good) => name.contains(good))) s += 120;
        if (locale.contains('gb')) s += 25;
        if (locale.contains('au')) s += 20;
        if (locale.contains('us')) s += 15;
        // iOS reports Default / Enhanced / Premium in the quality field.
        if (name.contains('premium') || quality.contains('premium')) s += 100;
        if (name.contains('enhanced') || quality.contains('enhanced')) s += 60;
        if (name.contains('neural')) s += 80;
        if (name.contains('network')) s += 40;
        if (quality.contains('very_high')) s += 50;
        if (name.contains('compact')) s -= 40;
        return s;
      }

      english.sort((a, b) => score(b).compareTo(score(a)));
      final best = english.first;
      final name = best['name'];
      final locale = best['locale'] ?? best['language'] ?? 'en-GB';
      final identifier = best['identifier'];
      debugPrint(
        'TTS: chosen voice name=$name locale=$locale quality=${best['quality']}',
      );
      if (name != null && name.isNotEmpty) {
        await _tts.setVoice({
          'name': name,
          'locale': locale,
          if (identifier != null && identifier.isNotEmpty)
            'identifier': identifier,
        });
        _voiceChosen = true;
      }
    } catch (error) {
      debugPrint('TTS: voice selection failed: $error');
    }
  }

  /// Speaks German text.
  ///
  /// The bundled clip is found from [text] unless [assetPath] names one
  /// explicitly. With [slow], the slow recording (or a slower TTS rate) is used.
  Future<void> speakText(
    String text, {
    String? assetPath,
    bool slow = false,
  }) async {
    final trimmed = normalizeSpeech(text);

    // 1. Prefer the bundled recording. A missing file is not an error; we fall
    //    through to TTS instead.
    final clip = (assetPath == null || assetPath.isEmpty)
        ? (trimmed.isEmpty ? null : AudioAssets.pathFor(trimmed, slow: slow))
        : AudioAssets.withPace(assetPath, slow: slow);
    if (clip != null && await _hasAsset(clip)) {
      await stop();
      _lastText = trimmed.isEmpty ? clip : trimmed;
      // AudioPlayer wants the path relative to the assets/ dir.
      final relative = clip.startsWith('assets/')
          ? clip.substring('assets/'.length)
          : clip;
      try {
        await _player.play(AssetSource(relative));
        return;
      } catch (_) {
        // Fall through to TTS below.
      }
    }

    if (trimmed.isEmpty) return;

    // 2. Fall back to on-device TTS with the best voice we can find.
    await _ensureInit();
    await _configureIosPlayback();
    await _pickBestVoice();
    await _tts.stop();
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(slow ? slowSpeechRate : normalSpeechRate);
    _lastText = trimmed;
    await _tts.speak(trimmed);
  }

  Future<bool> _hasAsset(String path) async {
    try {
      await rootBundle.load(path);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    _lastText = null;
    if (_initialized) {
      await _tts.stop();
    }
    try {
      await _player.stop();
    } catch (_) {
      // player may not be playing; ignore
    }
  }

  bool isPlaying(String text) => _lastText == normalizeSpeech(text);

  void dispose() {
    // Only touch TTS if it was ever started; the platform may be absent (tests).
    if (_initialized) {
      _tts.stop().catchError((_) {});
    }
    _player.dispose().catchError((_) {});
  }
}
