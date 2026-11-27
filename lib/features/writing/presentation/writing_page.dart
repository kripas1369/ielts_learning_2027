import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/inset_list.dart';
import '../../../domain/writing/writing_checker.dart';
import '../../../domain/writing/writing_models.dart';
import '../../../l10n/app_localizations.dart';

/// One letter task: write, check against the rules, then compare with the
/// model answer if you want to.
class WritingPage extends ConsumerStatefulWidget {
  const WritingPage({super.key, required this.templateId});

  final String templateId;

  @override
  ConsumerState<WritingPage> createState() => _WritingPageState();
}

class _WritingPageState extends ConsumerState<WritingPage> {
  final _controller = TextEditingController();
  WritingCheckResult? _result;
  bool _showModel = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    final template = ref
        .read(contentRepositoryProvider)
        .getWritingTemplate(widget.templateId);
    if (template == null) return;
    setState(() => _result = WritingChecker.check(template, _controller.text));
  }

  String _issueText(AppL10n l, WritingTemplate t, WritingIssue issue) {
    final options = issue.options.join(' / ');
    return switch (issue.kind) {
      WritingIssueKind.missingGreeting => l.writingIssueGreeting(options),
      WritingIssueKind.missingClosing => l.writingIssueClosing(options),
      WritingIssueKind.tooShort => l.writingIssueShort(issue.count ?? 0),
      WritingIssueKind.tooLong => l.writingIssueLong(issue.count ?? 0),
      WritingIssueKind.missingKeywordGroup => l.writingIssueKeywords(options),
      WritingIssueKind.missingConnector => l.writingIssueConnector(
        issue.count ?? 1,
        options,
      ),
      WritingIssueKind.wrongRegister =>
        t.formal ? l.writingIssueFormal : l.writingIssueInformal,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final template = ref
        .watch(contentRepositoryProvider)
        .getWritingTemplate(widget.templateId);

    if (template == null) {
      return AppScaffold(
        title: l.writingTitle,
        child: Center(child: Text(l.writingPlaceholder)),
      );
    }

    final words = WritingChecker.countWords(_controller.text);
    final result = _result;

    return AppScaffold(
      title: template.title,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, AppSpace.s, 0, AppSpace.xxl),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpace.base),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: c.separator, width: 0.75),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(template.titleNepali, style: context.text.headline),
                const Gap.s(),
                Text(template.situation, style: context.text.body),
                const Gap.xs(),
                Text(
                  template.situationNepali,
                  style: context.text.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const Gap.base(),
          TextField(
            controller: _controller,
            minLines: 7,
            maxLines: 14,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l.writingPlaceholder,
              filled: true,
              fillColor: c.surface,
              border: OutlineInputBorder(
                borderRadius: AppRadius.mdAll,
                borderSide: BorderSide(color: c.separator),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.mdAll,
                borderSide: BorderSide(color: c.separator),
              ),
            ),
          ),
          const Gap.s(),
          Text(
            l.writingWordCount(words, template.minWords, template.maxWords),
            style: context.text.caption.copyWith(color: c.textTertiary),
          ),
          const Gap.base(),
          AppButton.primary(
            label: l.writingCheck,
            icon: Icons.fact_check_outlined,
            onPressed: words == 0 ? null : _check,
            expand: true,
          ),
          if (result != null) ...[
            const Gap.base(),
            if (result.passed)
              Container(
                padding: const EdgeInsets.all(AppSpace.base),
                decoration: BoxDecoration(
                  color: c.successSoft,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Text(
                  l.writingPassed,
                  style: context.text.bodyStrong.copyWith(color: c.success),
                ),
              )
            else
              AppSection(
                title: l.writingIssuesTitle,
                padTop: false,
                child: InsetGroup(
                  children: [
                    for (final issue in result.issues)
                      InsetRow(
                        title: _issueText(l, template, issue),
                        icon: Icons.info_outline_rounded,
                      ),
                  ],
                ),
              ),
          ],
          const Gap.m(),
          AppButton.secondary(
            label: _showModel ? l.writingHideModel : l.writingShowModel,
            icon: Icons.visibility_outlined,
            onPressed: () => setState(() => _showModel = !_showModel),
            expand: true,
          ),
          if (_showModel) ...[
            const Gap.base(),
            AppSection(
              title: l.writingModelTitle,
              padTop: false,
              child: Container(
                padding: const EdgeInsets.all(AppSpace.base),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: c.separator, width: 0.75),
                ),
                child: SelectableText(
                  template.modelAnswer,
                  style: context.text.body,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
