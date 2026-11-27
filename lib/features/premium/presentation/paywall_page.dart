import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_flags.dart';
import '../../../core/providers/providers.dart';
import '../../settings/application/settings_controller.dart';
import 'state/purchase_phase.dart';
import 'screens/paywall_screen.dart';

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key});

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  PurchasePhase _phase = PurchasePhase.idle;
  StreamSubscription<PremiumPurchaseOutcome>? _outcomeSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _outcomeSub ??= ref
          .read(premiumServiceProvider)
          .purchaseOutcomes
          .listen(_onPurchaseOutcome);
    });
  }

  @override
  void dispose() {
    _outcomeSub?.cancel();
    super.dispose();
  }

  void _onPurchaseOutcome(PremiumPurchaseOutcome outcome) {
    if (!mounted) return;
    switch (outcome) {
      case PremiumPurchaseOutcome.success:
        setState(() => _phase = PurchasePhase.success);
        Future<void>.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) context.pop();
        });
      case PremiumPurchaseOutcome.failed:
        setState(() => _phase = PurchasePhase.failure);
      case PremiumPurchaseOutcome.canceled:
        setState(() => _phase = PurchasePhase.idle);
    }
  }

  void _scheduleSuccessPop() {
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final premium = ref.watch(premiumServiceProvider);

    ref.listen(settingsControllerProvider, (previous, next) {
      if ((_phase == PurchasePhase.purchasing ||
              _phase == PurchasePhase.restoring) &&
          next.isPremium &&
          !(previous?.isPremium ?? false)) {
        setState(() => _phase = PurchasePhase.success);
        _scheduleSuccessPop();
      }
    });

    if (AppFlags.fullFreeForTesting) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.pop();
      });
      return const SizedBox.shrink();
    }

    final busy = _phase == PurchasePhase.purchasing ||
        _phase == PurchasePhase.restoring;

    return PaywallScreen(
      trigger: PaywallTrigger.browse,
      price: premium.priceDisplay,
      phase: _phase,
      onPurchase: () async {
        if (busy) return;
        setState(() => _phase = PurchasePhase.purchasing);
        final started = await premium.purchasePremium();
        if (!mounted) return;
        if (!started) {
          setState(() => _phase = PurchasePhase.failure);
        }
      },
      onRestore: () async {
        if (busy) return;
        setState(() => _phase = PurchasePhase.restoring);
        await ref.read(settingsControllerProvider.notifier).restorePremium();
        if (!mounted) return;
        if (ref.read(premiumServiceProvider).isPremium) {
          setState(() => _phase = PurchasePhase.success);
          _scheduleSuccessPop();
        } else if (_phase == PurchasePhase.restoring) {
          setState(() => _phase = PurchasePhase.failure);
        }
      },
      onDismiss: () => context.pop(),
    );
  }
}
