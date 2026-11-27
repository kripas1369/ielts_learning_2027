import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../providers/providers.dart';
import '../theme/app_tokens.dart';

/// Compact / adaptive AdMob banner. Collapses when hidden or failed.
class AdMobBanner extends StatefulWidget {
  const AdMobBanner({
    super.key,
    required this.visible,
    this.compact = false,
    this.margin = EdgeInsets.zero,
  });

  final bool visible;
  final bool compact;
  final EdgeInsetsGeometry margin;

  @override
  State<AdMobBanner> createState() => _AdMobBannerState();
}

class _AdMobBannerState extends State<AdMobBanner> {
  BannerAd? _banner;
  var _loaded = false;
  var _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  @override
  void didUpdateWidget(covariant AdMobBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) {
      _load();
    } else if (!widget.visible && oldWidget.visible) {
      _disposeBanner();
      setState(() {});
    }
  }

  Future<void> _load({int attempt = 0}) async {
    if (!AdConfig.adsEnabled || !widget.visible || _loading) return;
    _loading = true;
    _disposeBanner();

    if (!mounted || !widget.visible) {
      _loading = false;
      return;
    }

    // Anchored adaptive sizes carry a real height. Inline adaptive sizes
    // report height 0, which the native SDK rejects ("Invalid ad width or height").
    final orientation = MediaQuery.orientationOf(context);
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (width < 320) {
      _loading = false;
      return;
    }
    final AdSize size;
    if (widget.compact) {
      // Full-width short strip (about 50dp), not a sticky nav ad.
      // ignore: deprecated_member_use
      final strip = await AdSize.getAnchoredAdaptiveBannerAdSize(
        orientation,
        width,
      );
      size = strip ?? AdSize.banner;
    } else {
      final large = await AdSize.getLargeAnchoredAdaptiveBannerAdSizeWithOrientation(
        orientation,
        width,
      );
      size = large ?? AdSize.banner;
    }
    if (!mounted || !widget.visible) {
      _loading = false;
      return;
    }

    final ad = BannerAd(
      size: size,
      adUnitId: AdConfig.bannerUnitId,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _banner = ad as BannerAd;
            _loaded = true;
            _loading = false;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed (attempt $attempt): $error');
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _banner = null;
            _loaded = false;
            _loading = false;
          });
          if (attempt < 2) {
            Future<void>.delayed(Duration(milliseconds: 900 * (attempt + 1)), () {
              if (mounted && widget.visible) _load(attempt: attempt + 1);
            });
          }
        },
      ),
      request: const AdRequest(),
    );
    unawaited(ad.load());
  }

  void _disposeBanner() {
    _banner?.dispose();
    _banner = null;
    _loaded = false;
  }

  @override
  void dispose() {
    _disposeBanner();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: (!_loaded || _banner == null)
          ? const SizedBox.shrink()
          : Padding(
              padding: widget.margin,
              child: ColoredBox(
                color: context.colors.surfaceAlt,
                child: SizedBox(
                  width: double.infinity,
                  height: _banner!.size.height.toDouble(),
                  child: Center(
                    child: SizedBox(
                      width: _banner!.size.width.toDouble(),
                      height: _banner!.size.height.toDouble(),
                      child: AdWidget(ad: _banner!),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Riverpod wrapper: reloads when [AdService] becomes ready after UMP.
class AdBannerSlot extends ConsumerWidget {
  const AdBannerSlot({
    super.key,
    required this.visible,
    this.height = 56,
    this.placeholderLabel,
    this.compact = false,
    this.margin = EdgeInsets.zero,
  });

  final bool visible;
  final double height;
  final String? placeholderLabel;
  final bool compact;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!visible || !AdConfig.adsEnabled) {
      return const SizedBox.shrink();
    }
    final adService = ref.watch(adServiceProvider);
    return ValueListenableBuilder<bool>(
      valueListenable: adService.readyNotifier,
      builder: (context, ready, _) {
        // Wait for AdService UMP consent + MobileAds.initialize before requesting
        // any banner so EEA/UK consent ordering is strictly respected.
        if (!ready) return const SizedBox.shrink();
        return AdMobBanner(
          key: ValueKey('admob-banner-$compact'),
          visible: visible,
          compact: compact,
          margin: margin,
        );
      },
    );
  }
}
