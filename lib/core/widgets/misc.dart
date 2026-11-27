import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

export 'ad_banner.dart' show AdBannerSlot, AdMobBanner;

/// Temporary haptics facade.
///
/// Screens call these instead of importing platform APIs. The engine owner
/// replaces the body with a service that respects the user's settings.
abstract final class AppHaptics {
  static void select() => HapticFeedback.selectionClick();
  static void success() => HapticFeedback.lightImpact();
  static void error() => HapticFeedback.mediumImpact();
  static void achievement() => HapticFeedback.heavyImpact();
}

/// Quiet attribution under an explanation.
class SourceCaption extends StatelessWidget {
  const SourceCaption({
    super.key,
    required this.label,
    required this.title,
    this.onTap,
  });

  final String label;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      link: onTap != null,
      label: '$label: $title',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.smAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 14,
                  color: c.textTertiary,
                ),
                const SizedBox(width: AppSpace.xs),
                Expanded(
                  child: Text(
                    '$label · $title',
                    style: context.text.caption.copyWith(
                      color: c.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Speaker control. Renders nothing when audio is unavailable, so the user
/// never taps a dead button.
class AudioIconButton extends StatelessWidget {
  const AudioIconButton({
    super.key,
    required this.available,
    required this.playing,
    required this.semanticLabel,
    required this.onPressed,
    this.large = false,
  });

  final bool available;
  final bool playing;
  final String semanticLabel;
  final VoidCallback onPressed;
  final bool large;

  @override
  Widget build(BuildContext context) {
    if (!available) return const SizedBox.shrink();
    final c = context.colors;
    final size = large ? 72.0 : 40.0;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Material(
          color: c.primarySoft,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                playing ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                size: large ? 32 : 20,
                color: c.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Brand mark asset path. Single source for splash, home, about, launcher.
abstract final class AppBrand {
  static const logoAsset = 'assets/branding/app_logo.png';
}

/// App logo mark rendered in a clean circle.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 28,
    this.radius,
    this.showBorder = true,
  });

  final double size;
  final double? radius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: showBorder ? Border.all(color: c.separator) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          AppBrand.logoAsset,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

/// Small brand mark used in headers. Kept for existing call sites.
class FlagMark extends StatelessWidget {
  const FlagMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) => AppLogo(size: size);
}

/// Brand lockup for splash, onboarding and the home header.
class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.examName,
    required this.year,
    this.trailing,
    this.large = false,
  });

  final String examName;
  final String year;
  final Widget? trailing;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        AppLogo(size: large ? 40 : 32),
        const SizedBox(width: AppSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                examName,
                style: large ? context.text.titleXL : context.text.headline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                year,
                style: context.text.caption.copyWith(color: c.textTertiary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Full-bleed splash mark.
class SplashMark extends StatelessWidget {
  const SplashMark({super.key, required this.title, required this.year});

  final String title;
  final String year;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppLogo(size: 88, radius: 20, showBorder: true),
        const SizedBox(height: AppSpace.l),
        Text(title, style: context.text.title, textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.xs),
        Text(
          year,
          style: context.text.caption.copyWith(color: c.textTertiary),
        ),
      ],
    );
  }
}
