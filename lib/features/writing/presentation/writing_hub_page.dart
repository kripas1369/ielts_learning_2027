import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/inset_list.dart';
import '../../../domain/content/content_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../ads/presentation/unlock_ad_sheet.dart';

/// Writing tasks grouped by band tier. The lowest tier has no letter tasks yet.
class WritingHubPage extends ConsumerWidget {
  const WritingHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.colors;
    ref.watch(adUnlockEpochProvider);
    final ads = ref.watch(adServiceProvider);
    final purchased = ref.watch(premiumServiceProvider).purchasedPremium;
    final templates = ref
        .watch(contentRepositoryProvider)
        .getWritingTemplates();

    return AppScaffold(
      title: l.writingTitle,
      child: templates.isEmpty
          ? Center(
              child: Text(
                l.writingSub,
                style: context.text.body.copyWith(color: c.textSecondary),
                textAlign: TextAlign.center,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(0, AppSpace.s, 0, AppSpace.xxl),
              children: [
                Text(
                  l.writingSub,
                  style: context.text.body.copyWith(color: c.textSecondary),
                ),
                for (final level in CefrLevel.values)
                  if (templates.any((t) => t.level == level))
                    AppSection(
                      title: l.writingLevelSection(level.code),
                      child: InsetGroup(
                        children: [
                          for (final t in templates.where((t) => t.level == level))
                            () {
                              final locked = ads.isWritingTemplateLocked(
                                t.id,
                                purchasedPremium: purchased,
                              );
                              return InsetRow(
                                title: t.title,
                                subtitle:
                                    '${t.titleNepali}\n'
                                    '${t.formal ? l.writingFormalTag : l.writingInformalTag}',
                                icon: Icons.edit_note_rounded,
                                locked: locked,
                                lockLabel: l.lockedWatchAd,
                                onTap: locked
                                    ? () async {
                                        final unlocked = await showAdUnlockSheet(
                                          context: context,
                                          ref: ref,
                                          contentId: AdConfig.writingAllId,
                                          contentTitle: l.writingTitle,
                                        );
                                        if (unlocked && context.mounted) {
                                          context.push(
                                            '${AppRoutes.skillsWriting}/${t.id}',
                                          );
                                        }
                                      }
                                    : () => context.push(
                                        '${AppRoutes.skillsWriting}/${t.id}',
                                      ),
                              );
                            }(),
                        ],
                      ),
                    ),
              ],
            ),
    );
  }
}
