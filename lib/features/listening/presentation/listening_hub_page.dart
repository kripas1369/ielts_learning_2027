import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/providers/providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/inset_list.dart';
import '../../../domain/listening/listening_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../ads/presentation/unlock_ad_sheet.dart';

/// Listening lab: every scenario, grouped by module ("Academic Listening",
/// "University German"). Each opens a dialogue with audio at two speeds.
class ListeningHubPage extends ConsumerWidget {
  const ListeningHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    ref.watch(adUnlockEpochProvider);
    final content = ref.watch(contentRepositoryProvider);
    final ads = ref.watch(adServiceProvider);
    final purchased = ref.watch(premiumServiceProvider).purchasedPremium;
    final modules = content.getListeningModules();
    final c = context.colors;

    return AppScaffold(
      title: l.listenTitle,
      child: modules.isEmpty
          ? Center(
              child: Text(
                l.listenEmpty,
                style: context.text.body.copyWith(color: c.textSecondary),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                0,
                AppSpace.s,
                0,
                AppSpace.xxl,
              ),
              children: [
                Text(
                  l.listenSub,
                  style: context.text.body.copyWith(color: c.textSecondary),
                ),
                for (final module in modules)
                  _ModuleSection(
                    module: module,
                    scenarios: content.getListeningScenarios(
                      moduleId: module.id,
                    ),
                    ads: ads,
                    purchased: purchased,
                    onUnlockAndOpen: (scenario) async {
                      final unlocked = await showAdUnlockSheet(
                        context: context,
                        ref: ref,
                        contentId: AdConfig.listeningModuleId(module.id),
                        contentTitle: module.title,
                      );
                      if (unlocked && context.mounted) {
                        context.push(
                          '${AppRoutes.skillsListening}/${scenario.id}',
                        );
                      }
                    },
                  ),
              ],
            ),
    );
  }
}

class _ModuleSection extends StatelessWidget {
  const _ModuleSection({
    required this.module,
    required this.scenarios,
    required this.ads,
    required this.purchased,
    required this.onUnlockAndOpen,
  });

  final ListeningModule module;
  final List<ListeningScenario> scenarios;
  final AdService ads;
  final bool purchased;
  final Future<void> Function(ListeningScenario scenario) onUnlockAndOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    return AppSection(
      title: module.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${module.description}\n${module.descriptionNepali}',
            style: context.text.bodySmall.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpace.s),
          InsetGroup(
            children: [
              for (final scenario in scenarios)
                () {
                  final locked = ads.isListeningScenarioLocked(
                    scenarioId: scenario.id,
                    moduleId: module.id,
                    purchasedPremium: purchased,
                  );
                  return InsetRow(
                    title: scenario.title,
                    subtitle: '${scenario.titleNepali}\n${scenario.level.code}',
                    icon: Icons.headphones_rounded,
                    locked: locked,
                    lockLabel: l.lockedWatchAd,
                    onTap: locked
                        ? () => onUnlockAndOpen(scenario)
                        : () => context.push(
                            '${AppRoutes.skillsListening}/${scenario.id}',
                          ),
                  );
                }(),
            ],
          ),
        ],
      ),
    );
  }
}
