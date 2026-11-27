import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../application/skills_audio.dart';
import '../presentation/state/skills_view_state.dart';
import 'screens/phrases_screen.dart';

class SkillsPhrasesPage extends ConsumerStatefulWidget {
  const SkillsPhrasesPage({super.key, this.categoryId});

  final String? categoryId;

  @override
  ConsumerState<SkillsPhrasesPage> createState() => _SkillsPhrasesPageState();
}

class _SkillsPhrasesPageState extends ConsumerState<SkillsPhrasesPage> {
  String _query = '';

  @override
  void deactivate() {
    stopAudio(ref);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final content = ref.watch(contentRepositoryProvider);

    if (widget.categoryId == null) {
      final categories = content.getPhraseCategories().map((category) {
        final count = content.getPhrases(categoryId: category.id).length;
        return PhraseCategoryViewState(
          id: category.id,
          title: category.title,
          phraseCount: count,
        );
      }).toList();

      return PhraseCategoryListScreen(
        categories: categories,
        onOpenCategory: (category) =>
            context.push('${AppRoutes.skillsPhrases}/${category.id}'),
      );
    }

    final category = content
        .getPhraseCategories()
        .where((c) => c.id == widget.categoryId)
        .firstOrNull;
    final phrases = content.getPhrases(categoryId: widget.categoryId);

    return PhrasesScreen(
      title: category?.title ?? l.modePhrases,
      phrases: [
        for (final phrase in phrases)
          PhraseViewState(
            id: phrase.id,
            term: phrase.term,
            gloss: phrase.gloss,
            audioAvailable: true,
          ),
      ],
      query: _query,
      onQueryChanged: (value) => setState(() => _query = value),
      onPlayAudio: (id) {
        final phrase = content
            .getPhrases(categoryId: widget.categoryId)
            .where((p) => p.id == id)
            .firstOrNull;
        if (phrase != null) {
          playTerm(ref, phrase.term, assetPath: phrase.audioAsset);
        }
      },
    );
  }
}
