enum SpokenWordStatus { matched, missing, extra }

class SpokenWord {
  const SpokenWord(this.text, this.status);

  final String text;
  final SpokenWordStatus status;
}

/// Word-level comparison between the target sentence and what the speech
/// recogniser heard. Words are compared case-insensitively and without
/// punctuation; the alignment keeps the order of both sides.
class SpeechComparison {
  const SpeechComparison({
    required this.target,
    required this.heard,
    required this.alignment,
    required this.matchedCount,
  });

  final List<String> target;
  final List<String> heard;

  /// Target words (missing or matched) and heard extras, in reading order.
  final List<SpokenWord> alignment;
  final int matchedCount;

  /// Share of target words heard, 0–100. Extra words do not count against
  /// the learner; they are shown so the learner can see them.
  int get percent {
    if (target.isEmpty) return 0;
    return (matchedCount * 100 / target.length).round().clamp(0, 100);
  }

  List<String> get missing => [
    for (final w in alignment)
      if (w.status == SpokenWordStatus.missing) w.text,
  ];

  List<String> get extra => [
    for (final w in alignment)
      if (w.status == SpokenWordStatus.extra) w.text,
  ];

  bool get perfect => target.isNotEmpty && matchedCount == target.length;
}

/// Splits text into comparable tokens: lower-case letters and digits, with
/// Non-ASCII letters (accents, diacritics) kept, and punctuation/hyphens
/// treated as word separators.
List<String> tokenizeSpeech(String text) {
  final cleaned = text.toLowerCase().replaceAll(
    RegExp(r"[^\p{L}\p{N}'’]+", unicode: true),
    ' ',
  );
  return cleaned
      .split(' ')
      .map(
        (w) => w.replaceAll('’', "'").replaceAll(RegExp(r"^'+|'+$"), ''),
      )
      .where((w) => w.isNotEmpty)
      .toList();
}

String _normalizeSpelling(String word) {
  return word
      .replaceAll('ise', 'ize')
      .replaceAll('isation', 'ization')
      .replaceAll('our', 'or');
}

int _editDistance(String a, String b) {
  if (a == b) return 0;
  final m = a.length;
  final n = b.length;
  if (m == 0) return n;
  if (n == 0) return m;
  var prev = List<int>.generate(n + 1, (j) => j);
  var curr = List<int>.filled(n + 1, 0);
  for (var i = 1; i <= m; i++) {
    curr[0] = i;
    for (var j = 1; j <= n; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      final del = prev[j] + 1;
      final ins = curr[j - 1] + 1;
      final sub = prev[j - 1] + cost;
      var best = del < ins ? del : ins;
      if (sub < best) best = sub;
      curr[j] = best;
    }
    final tmp = prev;
    prev = curr;
    curr = tmp;
  }
  return prev[n];
}

/// Fair word match for speech recognition: exact match, UK/US spelling
/// equivalence, or minor 1-character ASR slip on longer words.
bool _wordsMatch(String target, String heard) {
  if (target == heard) return true;
  final nt = _normalizeSpelling(target);
  final nh = _normalizeSpelling(heard);
  if (nt == nh) return true;
  final len = nt.length < nh.length ? nt.length : nh.length;
  if (len >= 7 && _editDistance(nt, nh) <= 2) return true;
  if (len >= 4 && _editDistance(nt, nh) <= 1) return true;
  return false;
}

/// Aligns [heard] against [target] with a longest-common-subsequence table,
/// so one misheard word does not shift every later word.
SpeechComparison compareSpeech(String target, String heard) {
  final t = tokenizeSpeech(target);
  final h = tokenizeSpeech(heard);
  final n = t.length;
  final m = h.length;

  // lcs[i][j] = matches available in t[i..] and h[j..].
  final lcs = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      lcs[i][j] = _wordsMatch(t[i], h[j])
          ? lcs[i + 1][j + 1] + 1
          : (lcs[i + 1][j] >= lcs[i][j + 1] ? lcs[i + 1][j] : lcs[i][j + 1]);
    }
  }

  final alignment = <SpokenWord>[];
  var i = 0;
  var j = 0;
  var matched = 0;
  while (i < n && j < m) {
    if (_wordsMatch(t[i], h[j])) {
      alignment.add(SpokenWord(t[i], SpokenWordStatus.matched));
      matched++;
      i++;
      j++;
    } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
      alignment.add(SpokenWord(t[i], SpokenWordStatus.missing));
      i++;
    } else {
      alignment.add(SpokenWord(h[j], SpokenWordStatus.extra));
      j++;
    }
  }
  while (i < n) {
    alignment.add(SpokenWord(t[i++], SpokenWordStatus.missing));
  }
  while (j < m) {
    alignment.add(SpokenWord(h[j++], SpokenWordStatus.extra));
  }

  return SpeechComparison(
    target: t,
    heard: h,
    alignment: alignment,
    matchedCount: matched,
  );
}
