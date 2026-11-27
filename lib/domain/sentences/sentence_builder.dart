import 'dart:math';

import '../content/content_models.dart';

/// One sentence-builder round. The learner taps words from the bank into the
/// answer row, taps them out again, then checks the order.
class SentenceBuilderRound {
  SentenceBuilderRound({required this.item, Random? random})
      : bank = _shuffledBank(item.tokens, random ?? Random());

  final SentenceItem item;

  /// Shuffled copy of the item's tokens. Duplicate words are separate entries.
  final List<String> bank;

  /// Bank indexes the learner has placed, in order.
  final List<int> _placed = [];
  bool _checked = false;
  bool _correct = false;

  static List<String> _shuffledBank(List<String> tokens, Random random) {
    final shuffled = List<String>.of(tokens);
    // Avoid handing over the answer as the starting order.
    for (var attempt = 0; attempt < 20; attempt++) {
      shuffled.shuffle(random);
      if (!_sameOrder(shuffled, tokens) || tokens.length < 2) break;
    }
    return shuffled;
  }

  static bool _sameOrder(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool get checked => _checked;
  bool get correct => _correct;

  /// Words currently in the answer row, in order.
  List<String> get answer => [for (final i in _placed) bank[i]];

  /// Bank indexes not yet placed.
  List<int> get available => [
        for (var i = 0; i < bank.length; i++)
          if (!_placed.contains(i)) i,
      ];

  bool get complete => _placed.length == item.tokens.length;

  /// Places bank word [bankIndex] at the end of the answer row.
  bool place(int bankIndex) {
    if (_checked || _placed.contains(bankIndex)) return false;
    _placed.add(bankIndex);
    return true;
  }

  /// Removes the word at [answerPosition] (0-based) back to the bank.
  bool removeAt(int answerPosition) {
    if (_checked) return false;
    if (answerPosition < 0 || answerPosition >= _placed.length) return false;
    _placed.removeAt(answerPosition);
    return true;
  }

  void reset() {
    if (_checked) return;
    _placed.clear();
  }

  /// Compares the answer row with the correct order. Only once complete.
  bool? check() {
    if (!complete || _checked) return null;
    _checked = true;
    _correct = _sameOrder(answer, item.tokens);
    return _correct;
  }
}
