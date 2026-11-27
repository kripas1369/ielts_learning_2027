import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/inputs.dart';
import '../../../l10n/app_localizations.dart';
import '../application/practice_list_provider.dart';
import 'screens/question_list_screen.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  String _query = '';
  QuestionSearchFilter _filter = QuestionSearchFilter.all;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final results = ref
        .watch(practiceListProvider)
        .search(_query, filter: _filter);

    return QuestionListScreen(
      title: l.actionSearch,
      items: results,
      emptyTitle: l.emptySearchTitle,
      emptyBody: l.emptySearchBody,
      emptyIcon: Icons.search_off_rounded,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSearchField(
            hint: l.searchQuestionsHint,
            value: _query,
            autofocus: true,
            onChanged: (query) => setState(() => _query = query),
          ),
          const SizedBox(height: 12),
          FilterChipRow(
            chips: [
              AppFilterChip(
                id: 'all',
                label: l.filterAll,
                selected: _filter == QuestionSearchFilter.all,
              ),
              AppFilterChip(
                id: 'weak',
                label: l.filterWeak,
                selected: _filter == QuestionSearchFilter.weak,
              ),
              AppFilterChip(
                id: 'unseen',
                label: l.filterUnseen,
                selected: _filter == QuestionSearchFilter.unseen,
              ),
              AppFilterChip(
                id: 'saved',
                label: l.filterBookmarked,
                selected: _filter == QuestionSearchFilter.bookmarked,
              ),
              AppFilterChip(
                id: 'incorrect',
                label: l.filterIncorrect,
                selected: _filter == QuestionSearchFilter.incorrect,
              ),
            ],
            onToggle: (id) => setState(() {
              _filter = switch (id) {
                'weak' => QuestionSearchFilter.weak,
                'unseen' => QuestionSearchFilter.unseen,
                'saved' => QuestionSearchFilter.bookmarked,
                'incorrect' => QuestionSearchFilter.incorrect,
                _ => QuestionSearchFilter.all,
              };
            }),
          ),
        ],
      ),
      onOpenQuestion: (id) => context.push('${AppRoutes.questionDetail}/$id'),
    );
  }
}
