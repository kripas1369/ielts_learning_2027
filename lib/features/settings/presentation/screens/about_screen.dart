import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../l10n/app_localizations.dart';

/// Independence and honesty, stated up front rather than buried.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.appVersion = '', this.contentVersion = ''});

  final String appVersion;
  final String contentVersion;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppScaffold(
      title: l.aboutTitle,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          Center(child: SplashMark(title: l.examName, year: l.examYear)),
          const Gap.xxl(),
          for (final paragraph in [
            l.aboutIndependent,
            l.aboutContentKinds,
            l.aboutReadiness,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.base),
              child: Text(
                paragraph,
                style: context.text.body.copyWith(color: c.textSecondary),
              ),
            ),
          const Gap.base(),
          Text(
            '${l.settingsAppVersion} $appVersion · '
            '${l.settingsContentVersion} $contentVersion',
            style: context.text.caption.copyWith(color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}
