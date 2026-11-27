import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../config/premium_access.dart';
import '../providers/providers.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import 'ad_banner.dart';
import 'app_buttons.dart';

/// How the top bar leading control behaves when none is passed explicitly.
enum AppBarLeading { auto, back, close, none }

/// The page frame for every screen.
///
/// Handles safe areas, the canvas background, the adaptive page padding and the
/// readable max width on tablets, so no screen re-implements any of it.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.largeTitle = false,
    this.leading,
    this.leadingStyle = AppBarLeading.auto,
    this.actions,
    this.bottom,
    this.floating,
    this.padded = true,
    this.showBanner = true,
    required this.child,
  });

  final String? title;

  /// iOS-style large title that collapses as the content scrolls.
  final bool largeTitle;
  final Widget? leading;
  final AppBarLeading leadingStyle;
  final List<Widget>? actions;

  /// Pinned below the content: ad slot, sticky action bar.
  final Widget? bottom;
  final Widget? floating;
  final bool padded;

  /// When true and [bottom] is null, pins a small banner ad at the bottom for
  /// non-premium users. Screens that already render an inline banner pass false.
  final bool showBanner;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pad = context.pagePadding;
    final l = AppL10n.of(context);
    final resolvedLeading = leading ?? _resolveLeading(context, l);

    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: padded ? pad : 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpace.maxContentWidth,
          ),
          child: child,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: largeTitle || title == null
          ? null
          : AppBar(
              title: Text(title!),
              centerTitle: true,
              leading: resolvedLeading,
              automaticallyImplyLeading: false,
              actions: actions,
              toolbarHeight: 52,
            ),
      floatingActionButton: floating,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (largeTitle && title != null)
              _LargeTitleBar(
                title: title!,
                leading: resolvedLeading,
                actions: actions,
                padding: pad,
              ),
            Expanded(child: content),
            if (bottom != null)
              SafeArea(top: false, child: bottom!)
            else if (showBanner)
              const SafeArea(top: false, child: _AutoBannerSlot()),
          ],
        ),
      ),
    );
  }

  Widget? _resolveLeading(BuildContext context, AppL10n l) {
    return switch (leadingStyle) {
      AppBarLeading.none => null,
      AppBarLeading.back => AppNavButton.back(
        label: l.actionBack,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      AppBarLeading.close => AppNavButton.close(
        label: l.actionClose,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      AppBarLeading.auto => Navigator.of(context).canPop()
          ? AppNavButton.back(
              label: l.actionBack,
              onPressed: () => Navigator.of(context).pop(),
            )
          : null,
    };
  }
}

class _AutoBannerSlot extends StatelessWidget {
  const _AutoBannerSlot();

  @override
  Widget build(BuildContext context) {
    // Demo/preview widgets may render AppScaffold without a ProviderScope.
    try {
      ProviderScope.containerOf(context, listen: false);
    } catch (_) {
      return const SizedBox.shrink();
    }
    return const _ScopedAutoBannerSlot();
  }
}

class _ScopedAutoBannerSlot extends ConsumerWidget {
  const _ScopedAutoBannerSlot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchased = ref.watch(premiumServiceProvider).purchasedPremium;
    final visible = PremiumAccess.showAds(purchasedPremium: purchased);
    if (!visible) return const SizedBox.shrink();
    return const AdBannerSlot(visible: true, compact: true);
  }
}

class _LargeTitleBar extends StatelessWidget {
  const _LargeTitleBar({
    required this.title,
    required this.padding,
    this.leading,
    this.actions,
  });

  final String title;
  final double padding;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(padding, AppSpace.s, padding, AppSpace.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpace.s),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: context.text.titleXL,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          ...?actions,
        ],
      ),
    );
  }
}

/// A titled block with consistent vertical rhythm.
class AppSection extends StatelessWidget {
  const AppSection({
    super.key,
    this.title,
    this.trailing,
    this.padTop = true,
    required this.child,
  });

  final String? title;
  final Widget? trailing;
  final bool padTop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: padTop ? AppSpace.l : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title!,
                        style: context.text.headline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Vertical gap using grid tokens.
class Gap extends StatelessWidget {
  const Gap(this.size, {super.key});

  const Gap.xs({super.key}) : size = AppSpace.xs;
  const Gap.s({super.key}) : size = AppSpace.s;
  const Gap.m({super.key}) : size = AppSpace.m;
  const Gap.base({super.key}) : size = AppSpace.base;
  const Gap.l({super.key}) : size = AppSpace.l;
  const Gap.xl({super.key}) : size = AppSpace.xl;
  const Gap.xxl({super.key}) : size = AppSpace.xxl;

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(height: size, width: size);
}
