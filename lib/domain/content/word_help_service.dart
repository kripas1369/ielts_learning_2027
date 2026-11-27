import '../../data/repositories/content_repository.dart';
import '../../features/session/presentation/state/session_view_state.dart';
import 'content_models.dart';

/// Builds word-help chips for the question player from JSON or vocabulary.
class WordHelpService {
  WordHelpService(this._content);

  final ContentRepository _content;

  List<WordHelpChipViewState> forQuestion(Question question) {
    if (question.wordHelp.isNotEmpty) {
      return [
        for (final chip in question.wordHelp)
          WordHelpChipViewState(
            id: chip.id,
            term: chip.term,
            gloss: chip.gloss,
          ),
      ];
    }

    final promptFi = question.promptFi?.toLowerCase();
    if (promptFi == null || promptFi.isEmpty) return [];

    final matches = <WordHelpChipViewState>[];
    for (final word in _content.getVocabWords()) {
      final term = word.term.toLowerCase();
      if (term.length < 3) continue;
      if (!promptFi.contains(term)) continue;
      matches.add(
        WordHelpChipViewState(
          id: word.id,
          term: word.term,
          gloss: word.gloss,
        ),
      );
      if (matches.length >= 6) break;
    }
    return matches;
  }
}
