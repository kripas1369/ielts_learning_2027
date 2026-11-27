import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/inputs.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/skills_view_state.dart';

/// Everyday phrases, searchable, each with audio.
class PhrasesScreen extends StatelessWidget {
  const PhrasesScreen({
    super.key,
    required this.title,
    required this.phrases,
    required this.query,
    required this.onQueryChanged,
    required this.onPlayAudio,
  });

  final String title;
  final List<PhraseViewState> phrases;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final visible = query.isEmpty
        ? phrases
        : phrases
              .where(
                (p) =>
                    p.term.toLowerCase().contains(query.toLowerCase()) ||
                    p.gloss.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();

    return AppScaffold(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSearchField(
            hint: l.searchSkillsHint,
            value: query,
            onChanged: onQueryChanged,
          ),
          const Gap.base(),
          Expanded(
            child: visible.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: l.emptySearchTitle,
                    body: l.emptySearchBody,
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: AppSpace.xxl),
                    children: [
                      InsetGroup(
                        children: [
                          for (final phrase in visible)
                            PhraseRow(
                              term: phrase.term,
                              gloss: phrase.gloss,
                              audioAvailable: phrase.audioAvailable,
                              listenLabel: l.wordListen,
                              onPlayAudio: () => onPlayAudio(phrase.id),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Phrase categories before drilling into a list.
class PhraseCategoryListScreen extends StatelessWidget {
  const PhraseCategoryListScreen({
    super.key,
    required this.categories,
    required this.onOpenCategory,
  });

  final List<PhraseCategoryViewState> categories;
  final ValueChanged<PhraseCategoryViewState> onOpenCategory;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      title: l.modePhrases,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          InsetGroup(
            children: [
              for (final category in categories)
                TopicRow(
                  title: category.title,
                  detail: '${category.phraseCount}',
                  progress: 0,
                  onTap: () => onOpenCategory(category),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
