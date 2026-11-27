/// Maps English text to its bundled recording.
///
/// `tool/generate_audio.py` renders every English string the app speaks into
/// `assets/ielts/audio/<slug>.mp3` (normal pace) and
/// `<slug>_slow.mp3` (slow pace). The slug rule here MUST match `slug()` in that
/// script, so a clip can be found from its text alone.
class AudioAssets {
  AudioAssets._();

  /// Bundled folder, relative to the Flutter asset root.
  static const folder = 'assets/ielts/audio';

  static const _umlauts = {
    'ä': 'ae',
    'ö': 'oe',
    'ü': 'ue',
    'ß': 'ss',
    'é': 'e',
    'è': 'e',
  };

  /// Filename stem for [text]: lowercase, umlauts spelled out, every other run
  /// of non-letters or digits becomes a single underscore.
  static String slug(String text) {
    var lowered = text.trim().toLowerCase();
    _umlauts.forEach((from, to) => lowered = lowered.replaceAll(from, to));
    return lowered
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  /// Full asset path (including `assets/`) for [text] at the given pace.
  static String pathFor(String text, {bool slow = false}) {
    final stem = slug(text);
    return '$folder/$stem${slow ? '_slow' : ''}.mp3';
  }

  /// Returns the same path at the requested pace. Used when a caller already
  /// supplies a specific clip, e.g. `phrase.audioAsset`.
  static String withPace(String path, {required bool slow}) {
    if (!slow || !path.endsWith('.mp3') || path.endsWith('_slow.mp3')) {
      return path;
    }
    return '${path.substring(0, path.length - '.mp3'.length)}_slow.mp3';
  }
}
