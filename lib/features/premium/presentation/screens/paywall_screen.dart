import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/content_cards.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/purchase_phase.dart';

enum PaywallTrigger { browse, limitReached }

/// One-time purchase, stated plainly. No countdown, no fake discount, no
/// dark pattern. The dismiss control is always reachable.
class PaywallScreen extends StatelessWidget {
  const PaywallScreen({
    super.key,
    required this.trigger,
    required this.price,
    required this.onPurchase,
    required this.onRestore,
    required this.onDismiss,
    this.phase = PurchasePhase.idle,
  });

  final PaywallTrigger trigger;
  final String price;
  final VoidCallback onPurchase;
  final VoidCallback onRestore;
  final VoidCallback onDismiss;
  final PurchasePhase phase;

  bool get _busy =>
      phase == PurchasePhase.purchasing || phase == PurchasePhase.restoring;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final pad = context.pagePadding;

    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                pad - AppSpace.s,
                AppSpace.xs,
                pad - AppSpace.s,
                0,
              ),
              child: Row(
                children: [
                  const Spacer(),
                  AppNavButton.close(
                    label: l.actionClose,
                    onPressed: onDismiss,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpace.maxReadingWidth,
                  ),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      pad,
                      AppSpace.s,
                      pad,
                      AppSpace.xxl,
                    ),
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          trigger == PaywallTrigger.limitReached
                              ? l.paywallTitleLimit
                              : l.paywallTitleBrowse,
                          style: context.text.titleXL,
                        ),
                      ),
                      const SizedBox(height: AppSpace.s),
                      Text(
                        l.paywallSubtitle,
                        style: context.text.body.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      if (phase == PurchasePhase.success) ...[
                        const SizedBox(height: AppSpace.base),
                        InlineNotice(text: l.purchaseSuccess),
                      ],
                      if (phase == PurchasePhase.failure) ...[
                        const SizedBox(height: AppSpace.base),
                        InlineNotice(text: l.purchaseFailed),
                      ],
                      const SizedBox(height: AppSpace.xl),
                      for (final benefit in [
                        l.benefitQuestions,
                        l.benefitMocks,
                        l.benefitTopics,
                        l.benefitSkills,
                        l.benefitStats,
                        l.benefitSmart,
                        l.benefitSimulator,
                        l.benefitNoAds,
                        l.benefitUpdates,
                      ])
                        BenefitRow(label: benefit),
                      const SizedBox(height: AppSpace.xl),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpace.base),
                        decoration: BoxDecoration(
                          color: c.primarySoft,
                          borderRadius: AppRadius.lgAll,
                        ),
                        child: Column(
                          children: [
                            Text(
                              price,
                              style: context.text.title.copyWith(
                                color: c.primary,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              l.paywallPriceNote,
                              style: context.text.caption.copyWith(
                                color: c.primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            StickyActionBar(
              secondary: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: AppButton.ghost(
                      label: l.paywallRestore,
                      onPressed: _busy ? null : onRestore,
                    ),
                  ),
                  Flexible(
                    child: AppButton.ghost(
                      label: l.paywallMaybeLater,
                      onPressed: _busy ? null : onDismiss,
                    ),
                  ),
                ],
              ),
              child: AppButton.primary(
                label: l.paywallUnlock(price),
                loading: phase == PurchasePhase.purchasing,
                onPressed: _busy ? null : onPurchase,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
