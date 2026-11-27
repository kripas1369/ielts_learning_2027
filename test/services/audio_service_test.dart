import 'package:ielts_learning_2027/core/services/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizeSpeech strips generator numeric suffixes', () {
    expect(AudioService.normalizeSpeech('kiitos 2'), 'kiitos');
    expect(AudioService.normalizeSpeech('  terve  '), 'terve');
    expect(AudioService.normalizeSpeech('hyvää huomenta'), 'hyvää huomenta');
  });
}
