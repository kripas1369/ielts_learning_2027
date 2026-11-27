import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../domain/vocab/vocab_mastery.dart';
import '../../../l10n/app_localizations.dart';
import '../application/skills_audio.dart';
import '../application/skills_session_controller.dart';
import '../presentation/state/skills_view_state.dart';
import 'screens/skills_dashboard_screen.dart';
import 'screens/word_detail_sheet.dart';
import 'screens/word_list_screen.dart';

class SkillsWordsPage extends ConsumerStatefulWidget {
  const SkillsWordsPage({super.key, this.categoryId});

  final String? categoryId;

  @override
  ConsumerState<SkillsWordsPage> createState() => _SkillsWordsPageState();
}

class _SkillsWordsPageState extends ConsumerState<SkillsWordsPage> {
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
    final progress = ref.watch(progressRepositoryProvider);

    final category = widget.categoryId == null
        ? null
        : content
              .getVocabCategories()
              .where((c) => c.id == widget.categoryId)
              .firstOrNull;

    var words = content.getVocabWords(categoryId: widget.categoryId);
    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      words = words
          .where(
            (w) =>
                w.term.toLowerCase().contains(q) ||
                w.gloss.toLowerCase().contains(q),
          )
          .toList();
    }

    final viewWords = [
      for (final word in words)
        VocabWordViewState(
          id: word.id,
          term: word.term,
          gloss: word.gloss,
          mastery: masteryFor(progress.getVocabProgress(word.id)),
          pronunciation: word.pronunciation,
          plural: word.plural,
          cefrLevel: word.level.code,
          nepaliMeaning: word.resolvedNepali,
          englishMeaning: word.resolvedEnglish,
          exampleTerm: word.exampleTerm,
          exampleGloss: word.exampleGloss,
          exampleEn: word.exampleEn,
          categoryTitle: category?.title,
          saved: progress.getVocabProgress(word.id).saved,
        ),
    ];

    return WordListScreen(
      title: category?.title ?? l.tabSkills,
      words: viewWords,
      searchQuery: _query,
      onSearchChanged: (value) => setState(() => _query = value),
      practiceLabel: widget.categoryId == null ? null : l.modeFlashcards,
      onPracticeAll: widget.categoryId == null
          ? null
          : () => context.push(
              '${AppRoutes.skillsSession}/${SkillsMode.flashcards.name}'
              '?category=${widget.categoryId}',
            ),
      onOpenWord: (word) => _openWord(context, word.id),
      onPlayAudio: (id) {
        final word = content.getVocabWord(id);
        if (word != null) playTerm(ref, word.term);
      },
    );
  }

  Future<void> _openWord(BuildContext context, String id) async {
    final content = ref.read(contentRepositoryProvider);
    final progress = ref.read(progressRepositoryProvider);
    final word = content.getVocabWord(id);
    if (word == null) return;
    final category = content
        .getVocabCategories()
        .where((c) => c.id == word.categoryId)
        .firstOrNull;
    final p = progress.getVocabProgress(word.id);
    await showWordDetailSheet(
      context: context,
      word: VocabWordViewState(
        id: word.id,
        term: word.term,
        gloss: word.gloss,
        mastery: masteryFor(p),
        pronunciation: word.pronunciation,
        plural: word.plural,
        cefrLevel: word.level.code,
        nepaliMeaning: word.resolvedNepali,
        englishMeaning: word.resolvedEnglish,
        exampleTerm: word.exampleTerm,
        exampleGloss: word.exampleGloss,
        exampleEn: word.exampleEn,
        categoryTitle: category?.title,
        saved: p.saved,
      ),
      onToggleSave: () => ref
          .read(skillsSessionControllerProvider.notifier)
          .toggleSaveWord(id),
      onPlayAudio: () => playTerm(ref, word.term),
      onPractice: () => context.push(
        '${AppRoutes.skillsSession}/${SkillsMode.flashcards.name}',
      ),
    );
  }
}
