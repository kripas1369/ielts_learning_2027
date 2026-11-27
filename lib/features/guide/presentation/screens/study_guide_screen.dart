import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';

@immutable
class GuideArticleViewState {
  const GuideArticleViewState({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    this.sourceTitle,
    this.read = false,
  });

  final String id;
  final String title;
  final String summary;

  /// Plain paragraphs. Deliberately not markdown: short summaries only.
  final List<String> body;
  final String? sourceTitle;
  final bool read;
}

@immutable
class GuideSectionViewState {
  const GuideSectionViewState({
    required this.id,
    required this.title,
    required this.articles,
    this.locked = false,
  });

  final String id;
  final String title;
  final List<GuideArticleViewState> articles;
  final bool locked;
}

/// Study guide index. Supports the official material; never replaces it.
class StudyGuideScreen extends StatelessWidget {
  const StudyGuideScreen({
    super.key,
    required this.sections,
    required this.onOpenArticle,
    required this.onOpenPaywall,
  });

  final List<GuideSectionViewState> sections;
  final ValueChanged<GuideArticleViewState> onOpenArticle;
  final VoidCallback onOpenPaywall;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      title: l.studyGuideTitle,
      largeTitle: true,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          InlineNotice(text: l.studyGuideNote),
          for (final section in sections)
            AppSection(
              title: section.title,
              trailing: Text(
                l.guideArticleCount(section.articles.length),
                style: context.text.caption.copyWith(
                  color: context.colors.textTertiary,
                ),
              ),
              child: InsetGroup(
                children: [
                  for (final article in section.articles)
                    InsetRow(
                      title: article.title,
                      subtitle: article.summary,
                      icon: article.read
                          ? Icons.check_circle_outline_rounded
                          : Icons.article_outlined,
                      iconTint: article.read
                          ? context.colors.success
                          : null,
                      locked: section.locked,
                      lockLabel: l.lockedPremium,
                      onTap: section.locked
                          ? onOpenPaywall
                          : () => onOpenArticle(article),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A single guide article, set at reading width.
class GuideArticleScreen extends StatelessWidget {
  const GuideArticleScreen({
    super.key,
    required this.article,
    required this.onPracticeTopic,
  });

  final GuideArticleViewState article;
  final VoidCallback onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppScaffold(
      title: '',
      bottom: StickyActionBar(
        child: AppButton.secondary(
          label: l.resultPracticeTopic,
          onPressed: onPracticeTopic,
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpace.maxReadingWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpace.xxl),
            children: [
              Semantics(
                header: true,
                child: Text(article.title, style: context.text.titleXL),
              ),
              const Gap.base(),
              for (final paragraph in article.body)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.base),
                  child: Text(
                    paragraph,
                    style: context.text.body.copyWith(
                      color: c.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ),
              if (article.sourceTitle != null) ...[
                const Gap.s(),
                SourceCaption(
                  label: l.questionSource,
                  title: article.sourceTitle!,
                ),
              ],
              const Gap.base(),
              Text(
                l.studyGuideNote,
                style: context.text.caption.copyWith(color: c.textTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class GuideFixtures {
  static const List<GuideSectionViewState> sections = [
    GuideSectionViewState(
      id: 'reading',
      title: 'Reading strategy',
      articles: [
        GuideArticleViewState(
          id: 'g1',
          title: 'Skimming and scanning',
          summary: 'Find the answer fast without reading every word',
          read: true,
          sourceTitle: 'IELTS Learning 2027 · Reading',
          body: [
            'Skim the passage first to learn its structure.',
            'Scan for keywords from the question, then read that part closely.',
            'Check the answer against the exact sentence in the passage.',
          ],
        ),
        GuideArticleViewState(
          id: 'g2',
          title: 'Locating information',
          summary: 'Match question keywords to paraphrases in the text',
          sourceTitle: 'IELTS Learning 2027 · Reading',
          body: [
            'Question words are often paraphrased: "increase" may appear as "rise".',
            'Ignore synonyms that change the meaning. Always confirm with the text.',
          ],
        ),
      ],
    ),
    GuideSectionViewState(
      id: 'grammar',
      title: 'Grammar & cohesion',
      locked: true,
      articles: [
        GuideArticleViewState(
          id: 'g3',
          title: 'Linking words',
          summary: 'However, although, despite and their correct use',
          body: ['Premium content.'],
        ),
      ],
    ),
  ];
}
