import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/skills_view_state.dart';
import '../state/mastery_labels.dart';

/// Everything known about one word, reachable from any list without losing
/// the user's place.
Future<void> showWordDetailSheet({
  required BuildContext context,
  required VocabWordViewState word,
  required VoidCallback onPlayAudio,
  required VoidCallback onToggleSave,
  required VoidCallback onPractice,
}) {
  final l = AppL10n.of(context);
  return showAppSheet<void>(
    context: context,
    title: word.categoryTitle ?? l.skillsModuleTitle,
    primaryAction: AppButton.primary(
      label: l.wordPractice,
      icon: Icons.school_outlined,
      onPressed: () {
        Navigator.of(context).pop();
        onPractice();
      },
    ),
    child: _WordDetailBody(
      word: word,
      onPlayAudio: onPlayAudio,
      onToggleSave: onToggleSave,
    ),
  );
}

class _WordDetailBody extends StatefulWidget {
  const _WordDetailBody({
    required this.word,
    required this.onPlayAudio,
    required this.onToggleSave,
  });

  final VocabWordViewState word;
  final VoidCallback onPlayAudio;
  final VoidCallback onToggleSave;

  @override
  State<_WordDetailBody> createState() => _WordDetailBodyState();
}

class _WordDetailBodyState extends State<_WordDetailBody> {
  late bool _saved = widget.word.saved;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final word = widget.word;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VocabHeroCard(
          term: word.term,
          gloss: word.gloss,
          audioAvailable: word.audioAvailable,
          audioPlaying: false,
          listenLabel: l.wordListen,
          onPlayAudio: widget.onPlayAudio,
          pronunciation: word.pronunciation,
          pronunciationLabel: l.wordPronunciation,
          plural: word.plural,
          levelBadge: word.cefrLevel,
          exampleTerm: word.exampleTerm,
          exampleGloss: word.exampleGloss,
          exampleEn: word.exampleEn,
          exampleLabel: l.wordExample,
          masteryLabel: masteryLabel(l, word.mastery),
          masteryValue: word.mastery.fraction,
          saved: _saved,
          saveLabel: _saved ? l.wordSaved : l.wordSave,
          onToggleSave: () {
            setState(() => _saved = !_saved);
            widget.onToggleSave();
          },
        ),
        const SizedBox(height: AppSpace.base),
        Text(
          l.pronunciationCaveat,
          style: context.text.caption.copyWith(color: c.textTertiary),
        ),
      ],
    );
  }
}
