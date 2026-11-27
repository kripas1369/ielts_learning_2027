import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/inputs.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../l10n/app_localizations.dart';

enum ReportReason {
  wrongAnswer,
  translation,
  typo,
  outdated,
  ambiguous,
}

@immutable
class QuestionReport {
  const QuestionReport({required this.reason, required this.comment});

  final ReportReason reason;
  final String comment;
}

/// Reporting a content problem: pick a reason, add an optional note. Stored
/// locally, so the confirmation says exactly that and promises nothing more.
Future<void> showReportSheet({
  required BuildContext context,
  required ValueChanged<QuestionReport> onSubmit,
}) {
  final l = AppL10n.of(context);
  return showAppSheet<void>(
    context: context,
    title: l.reportTitle,
    child: _ReportBody(onSubmit: onSubmit),
  );
}

class _ReportBody extends StatefulWidget {
  const _ReportBody({required this.onSubmit});

  final ValueChanged<QuestionReport> onSubmit;

  @override
  State<_ReportBody> createState() => _ReportBodyState();
}

class _ReportBodyState extends State<_ReportBody> {
  final TextEditingController _comment = TextEditingController();
  ReportReason? _reason;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InsetGroup(
          children: [
            for (final reason in ReportReason.values)
              ChoiceRow(
                label: switch (reason) {
                  ReportReason.wrongAnswer => l.reportReasonWrongAnswer,
                  ReportReason.translation => l.reportReasonTranslation,
                  ReportReason.typo => l.reportReasonTypo,
                  ReportReason.outdated => l.reportReasonOutdated,
                  ReportReason.ambiguous => l.reportReasonAmbiguous,
                },
                selected: _reason == reason,
                onTap: () => setState(() => _reason = reason),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.l),
        TextField(
          controller: _comment,
          maxLines: 3,
          decoration: InputDecoration(hintText: l.reportComment),
        ),
        const SizedBox(height: AppSpace.l),
        AppButton.primary(
          label: l.actionSubmit,
          onPressed: _reason == null
              ? null
              : () {
                  widget.onSubmit(
                    QuestionReport(
                      reason: _reason!,
                      comment: _comment.text.trim(),
                    ),
                  );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l.reportSubmitted)),
                  );
                },
        ),
        const SizedBox(height: AppSpace.s),
      ],
    );
  }
}
