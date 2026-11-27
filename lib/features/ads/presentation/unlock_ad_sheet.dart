import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/sheets.dart';
import '../../../l10n/app_localizations.dart';

/// Offers a rewarded video to unlock [contentId] for [AdConfig.unlockDuration].
Future<bool> showAdUnlockSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String contentId,
  required String contentTitle,
}) async {
  final l = AppL10n.of(context);
  final unlocked = await showAppSheet<bool>(
    context: context,
    title: l.adUnlockTitle,
    child: _AdUnlockBody(
      contentTitle: contentTitle,
      contentId: contentId,
      ref: ref,
    ),
  );
  return unlocked ?? false;
}

class _AdUnlockBody extends StatefulWidget {
  const _AdUnlockBody({
    required this.contentTitle,
    required this.contentId,
    required this.ref,
  });

  final String contentTitle;
  final String contentId;
  final WidgetRef ref;

  @override
  State<_AdUnlockBody> createState() => _AdUnlockBodyState();
}

class _AdUnlockBodyState extends State<_AdUnlockBody> {
  var _loading = false;
  String? _error;

  Future<void> _watch() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final ads = widget.ref.read(adServiceProvider);
    if (!ads.isReady) {
      await ads.initialize();
    }
    final ok = await ads.showRewardedUnlock(widget.contentId);
    if (!mounted) return;
    if (ok) {
      widget.ref.read(adUnlockEpochProvider.notifier).state++;
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _loading = false;
      _error = AppL10n.of(context).adUnlockFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final hours = AdConfig.unlockDuration.inHours;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.play_circle_outline_rounded,
              size: 28,
              color: c.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.base),
        Text(
          widget.contentTitle,
          style: context.text.bodyStrong,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpace.s),
        Text(
          l.adUnlockHint,
          style: context.text.body.copyWith(color: c.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpace.m),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.m,
              vertical: AppSpace.xs,
            ),
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: c.separator),
            ),
            child: Text(
              l.adUnlockDuration(hours),
              style: context.text.caption.copyWith(color: c.textSecondary),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpace.m),
          Text(
            _error!,
            style: context.text.caption.copyWith(color: c.error),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: AppSpace.l),
        AppButton.primary(
          label: l.adUnlockWatch,
          icon: Icons.ondemand_video_outlined,
          onPressed: _watch,
          loading: _loading,
          expand: true,
        ),
        const SizedBox(height: AppSpace.s),
        AppButton.ghost(
          label: l.actionCancel,
          onPressed: _loading ? null : () => Navigator.of(context).pop(false),
          expand: true,
        ),
      ],
    );
  }
}
