import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Wraps speech recognition for IELTS Speaking English practice.
/// Every failure is reported cleanly so the UI can offer a typed fallback
/// instead of crashing on devices without a recogniser or permission.
class SpeechInputService {
  SpeechInputService({SpeechToText? engine})
    : _engine = engine ?? SpeechToText();

  final SpeechToText _engine;
  bool _ready = false;
  String? _resolvedLocale;
  VoidCallback? _onDone;

  static const englishLocale = 'en_GB';

  bool get isListening => _engine.isListening;

  /// Initialises the recogniser. Retries if a previous attempt failed (e.g.
  /// before permission was granted).
  Future<bool> ensureReady() async {
    if (_ready) return true;
    try {
      _ready = await _engine.initialize(
        onError: (SpeechRecognitionError error) {
          debugPrint('SpeechInput error: ${error.errorMsg}');
          _onDone?.call();
        },
        onStatus: (String status) {
          debugPrint('SpeechInput status: $status');
          if (status == 'done' || status == 'notListening') {
            _onDone?.call();
          }
        },
      );
      if (_ready) {
        _resolvedLocale = await _pickEnglishLocale();
      }
    } catch (error) {
      debugPrint('SpeechInput init failed: $error');
      _ready = false;
    }
    return _ready;
  }

  Future<String?> _pickEnglishLocale() async {
    try {
      final locales = await _engine.locales();
      if (locales.isEmpty) return null;
      String? pick(String prefix) {
        for (final l in locales) {
          final id = l.localeId.toLowerCase().replaceAll('-', '_');
          if (id == prefix || id.startsWith(prefix)) return l.localeId;
        }
        return null;
      }

      return pick('en_gb') ?? pick('en_us') ?? pick('en_au') ?? pick('en');
    } catch (_) {
      return null;
    }
  }

  /// Whether the device has an English recognition locale.
  Future<bool> hasEnglish() async {
    if (!await ensureReady()) return false;
    return _resolvedLocale != null;
  }

  /// Starts listening in English. [onWords] receives partial and final text.
  /// Returns false if listening could not start.
  Future<bool> listen({
    required void Function(String words, bool finalResult) onWords,
    VoidCallback? onDone,
  }) async {
    _onDone = onDone;
    if (!await ensureReady()) return false;
    try {
      await _engine.listen(
        onResult: (SpeechRecognitionResult result) {
          onWords(result.recognizedWords, result.finalResult);
        },
        listenOptions: SpeechListenOptions(
          localeId: _resolvedLocale,
          listenFor: const Duration(seconds: 25),
          pauseFor: const Duration(seconds: 4),
          partialResults: true,
          onDevice: false,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
        ),
      );
      return true;
    } catch (error) {
      debugPrint('SpeechInput listen failed: $error');
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _engine.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _engine.cancel();
    } catch (_) {}
  }
}
