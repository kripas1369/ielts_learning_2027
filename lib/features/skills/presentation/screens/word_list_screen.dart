import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/inputs.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/progress.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/skills_view_state.dart';
import '../state/mastery_labels.dart';

/// One screen serves category detail, My Words, Difficult Words and search.
/// Only the title, the source list and whether search is shown differ.
class WordListScreen extends StatelessWidget {
  const WordListScreen({
    super.key,
    required this.title,
    required this.words,
    required this.onOpenWord,
    required this.onPlayAudio,
    this.searchQuery,
    this.onSearchChanged,
    this.practiceLabel,
    this.onPracticeAll,
  });

  final String title;
  final List<VocabWordViewState> words;
  final ValueChanged<VocabWordViewState> onOpenWord;
  final ValueChanged<String> onPlayAudio;

  /// Providing a query turns on the search field.
  final String? searchQuery;
  final ValueChanged<String>? onSearchChanged;
  final String? practiceLabel;
  final VoidCallback? onPracticeAll;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final searchable = searchQuery != null && onSearchChanged != null;
    final showAction =
        words.isNotEmpty && onPracticeAll != null && practiceLabel != null;

    return AppScaffold(
      title: title,
      bottom: showAction
          ? StickyActionBar(
              child: AppButton.primary(
                label: practiceLabel!,
                onPressed: onPracticeAll,
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (searchable) ...[
            AppSearchField(
              hint: l.searchSkillsHint,
              value: searchQuery!,
              autofocus: true,
              onChanged: onSearchChanged!,
            ),
            const Gap.base(),
          ],
          Expanded(
            child: words.isEmpty
                ? EmptyState(
                    icon: searchable
                        ? Icons.search_off_rounded
                        : Icons.translate_rounded,
                    title: searchable
                        ? l.emptySearchTitle
                        : l.wordListEmptyTitle,
                    body: searchable ? l.emptySearchBody : l.wordListEmptyBody,
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: AppSpace.xxl),
                    children: [
                      InsetGroup(
                        children: [
                          for (final word in words)
                            _WordRow(
                              word: word,
                              onTap: () => onOpenWord(word),
                              onPlayAudio: () => onPlayAudio(word.id),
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

class _WordRow extends StatelessWidget {
  const _WordRow({
    required this.word,
    required this.onTap,
    required this.onPlayAudio,
  });

  final VocabWordViewState word;
  final VoidCallback onTap;
  final VoidCallback onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return Semantics(
      button: true,
      label:
          '${word.term}. ${word.gloss}. '
          '${masteryLabel(l, word.mastery)}',
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.base,
                vertical: AppSpace.m,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                word.term,
                                style: context.text.bodyStrong,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (word.cefrLevel != null &&
                                word.cefrLevel!.isNotEmpty) ...[
                              const SizedBox(width: AppSpace.xs),
                              AppBadge(label: word.cefrLevel!),
                            ],
                            if (word.saved) ...[
                              const SizedBox(width: AppSpace.xs),
                              Icon(
                                Icons.bookmark_rounded,
                                size: 14,
                                color: c.primary,
                              ),
                            ],
                          ],
                        ),
                        if (word.plural != null && word.plural!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Pl. ${word.plural}',
                            style: context.text.caption.copyWith(
                              color: c.textTertiary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          word.gloss,
                          style: context.text.body.copyWith(
                            color: c.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpace.s),
                        SizedBox(
                          width: 96,
                          child: AppProgressBar(
                            value: word.mastery.fraction,
                            height: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  AudioIconButton(
                    available: word.audioAvailable,
                    playing: false,
                    semanticLabel: l.wordListen,
                    onPressed: onPlayAudio,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// All vocabulary categories with their progress.
class VocabCategoryListScreen extends StatelessWidget {
  const VocabCategoryListScreen({
    super.key,
    required this.categories,
    required this.onOpenCategory,
    required this.onOpenPaywall,
  });

  final List<VocabCategoryViewState> categories;
  final ValueChanged<VocabCategoryViewState> onOpenCategory;
  final VoidCallback onOpenPaywall;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      title: l.skillsCategories,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          InsetGroup(
            children: [
              for (final category in categories)
                TopicRow(
                  title: category.title,
                  detail: '${category.learnedCount}/${category.wordCount}',
                  progress: category.progress,
                  locked: category.locked,
                  lockLabel: l.lockedPremium,
                  onTap: category.locked
                      ? onOpenPaywall
                      : () => onOpenCategory(category),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
