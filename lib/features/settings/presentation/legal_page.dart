import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_info.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../l10n/app_localizations.dart';

class LegalPage extends ConsumerWidget {
  const LegalPage({
    super.key,
    required this.title,
    required this.body,
    this.webUrl,
    this.openWebLabel,
  });

  final String title;
  final String body;
  final String? webUrl;
  final String? openWebLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: title,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          Text(
            body,
            style: context.text.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          if (webUrl != null) ...[
            const SizedBox(height: AppSpace.l),
            AppButton.secondary(
              label: openWebLabel ?? 'Open in browser',
              onPressed: () async {
                final uri = Uri.parse(webUrl!);
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class PrivacyPage extends ConsumerWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    return LegalPage(
      title: l.settingsPrivacy,
      body: l.settingsPrivacyBody,
      webUrl: AppInfo.privacyPolicyUrl,
      openWebLabel: l.settingsPrivacy,
    );
  }
}

class TermsPage extends ConsumerWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    return LegalPage(
      title: l.settingsTerms,
      body: l.settingsTermsBody,
      webUrl: AppInfo.termsUrl,
      openWebLabel: l.settingsTerms,
    );
  }
}
