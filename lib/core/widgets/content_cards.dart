import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import 'inset_list.dart';
import 'misc.dart';
import 'progress.dart';

/// The single strong action on a hub screen.
class HeroActionCard extends StatelessWidget {
  const HeroActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
    this.icon = Icons.play_arrow_rounded,
    this.progress,
    this.badge,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;
  final IconData icon;
  final double? progress;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: '$title. $subtitle. $actionLabel',
      child: ExcludeSemantics(
        child: Material(
          color: c.primary,
          borderRadius: AppRadius.lgAll,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.lgAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.base,
                vertical: AppSpace.m,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title,
                                    style: context.text.bodyStrong.copyWith(
                                      color: c.onPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (badge != null) ...[
                                  const SizedBox(width: AppSpace.s),
                                  badge!,
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: context.text.caption.copyWith(
                                color: c.onPrimary.withValues(alpha: 0.85),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.m),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.m,
                          vertical: AppSpace.s,
                        ),
                        decoration: BoxDecoration(
                          color: c.onPrimary.withValues(alpha: 0.18),
                          borderRadius: AppRadius.pillAll,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 16, color: c.onPrimary),
                            const SizedBox(width: AppSpace.xs),
                            Text(
                              actionLabel,
                              style: context.text.caption.copyWith(
                                color: c.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: AppSpace.s),
                    AppProgressBar(
                      value: progress!,
                      color: c.onPrimary,
                      trackColor: c.onPrimary.withValues(alpha: 0.24),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary tile used in pairs under the hero.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.detail,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: detail == null ? label : '$label. $detail',
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          borderRadius: AppRadius.lgAll,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.lgAll,
            child: Container(
              padding: const EdgeInsets.all(AppSpace.base),
              decoration: BoxDecoration(
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: c.separator),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: c.primary),
                  const SizedBox(height: AppSpace.m),
                  Text(
                    label,
                    style: context.text.bodyStrong,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      detail!,
                      style: context.text.caption.copyWith(
                        color: c.textTertiary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Topic or vocabulary category row with progress and optional lock.
class TopicRow extends StatelessWidget {
  const TopicRow({
    super.key,
    required this.title,
    required this.detail,
    required this.progress,
    required this.onTap,
    this.accuracyLabel,
    this.locked = false,
    this.lockLabel,
  });

  final String title;
  final String detail;
  final double progress;
  final VoidCallback onTap;
  final String? accuracyLabel;
  final bool locked;
  final String? lockLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: [
        title,
        detail,
        ?accuracyLabel,
        if (locked && lockLabel != null) lockLabel!,
      ].join('. '),
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: context.text.bodyStrong.copyWith(
                            color: locked ? c.textSecondary : c.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpace.s),
                      if (locked)
                        AppBadge(
                          label: lockLabel ?? '',
                          icon: Icons.lock_outline,
                        )
                      else if (accuracyLabel != null)
                        Text(
                          accuracyLabel!,
                          style: context.text.labelSmall.copyWith(
                            color: c.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s),
                  Row(
                    children: [
                      Expanded(
                        child: AppProgressBar(
                          value: locked ? 0 : progress,
                          height: 5,
                        ),
                      ),
                      const SizedBox(width: AppSpace.m),
                      Text(
                        detail,
                        style: context.text.caption.copyWith(
                          color: c.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The English word as a typeset hero, not a list item.
class VocabHeroCard extends StatelessWidget {
  const VocabHeroCard({
    super.key,
    required this.term,
    required this.gloss,
    required this.audioAvailable,
    required this.audioPlaying,
    required this.onPlayAudio,
    required this.listenLabel,
    this.pronunciation,
    this.pronunciationLabel,
    this.plural,
    this.levelBadge,
    this.exampleTerm,
    this.exampleGloss,
    this.exampleEn,
    this.exampleLabel,
    this.masteryLabel,
    this.masteryValue,
    this.saved = false,
    this.onToggleSave,
    this.saveLabel,
  });

  final String term;
  final String gloss;
  final bool audioAvailable;
  final bool audioPlaying;
  final VoidCallback onPlayAudio;
  final String listenLabel;
  final String? pronunciation;
  final String? pronunciationLabel;
  final String? plural;
  final String? levelBadge;
  final String? exampleTerm;
  final String? exampleGloss;
  final String? exampleEn;
  final String? exampleLabel;
  final String? masteryLabel;
  final double? masteryValue;
  final bool saved;
  final VoidCallback? onToggleSave;
  final String? saveLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasPronunciation =
        pronunciation != null && pronunciation!.trim().isNotEmpty;
    final hasPlural = plural != null && plural!.trim().isNotEmpty;
    final hasLevel = levelBadge != null && levelBadge!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.xlAll,
        border: Border.all(color: c.separator),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasLevel) ...[
                      AppBadge(label: levelBadge!),
                      const SizedBox(height: AppSpace.s),
                    ],
                    Text(
                      term,
                      style: context.text.titleXL,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onToggleSave != null) ...[
                const SizedBox(width: AppSpace.s),
                IconButton(
                  onPressed: onToggleSave,
                  tooltip: saveLabel,
                  icon: Icon(
                    saved ? Icons.bookmark_rounded : Icons.bookmark_border,
                    color: saved ? c.primary : c.textTertiary,
                  ),
                ),
              ],
            ],
          ),
          if (hasPlural) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              'Pl. $plural',
              style: context.text.caption.copyWith(color: c.textTertiary),
            ),
          ],
          const SizedBox(height: AppSpace.xs),
          Text(
            gloss,
            style: context.text.body.copyWith(color: c.textSecondary),
          ),
          if (hasPronunciation) ...[
            const SizedBox(height: AppSpace.m),
            Text(
              '${pronunciationLabel ?? ''} $pronunciation'.trim(),
              style: context.text.caption.copyWith(color: c.textTertiary),
            ),
          ],
          const SizedBox(height: AppSpace.base),
          AudioIconButton(
            available: audioAvailable,
            playing: audioPlaying,
            semanticLabel: listenLabel,
            onPressed: onPlayAudio,
          ),
          if (exampleTerm != null && exampleTerm!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpace.l),
            Container(
              padding: const EdgeInsets.all(AppSpace.m),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: AppRadius.mdAll,
                border: Border(
                  left: BorderSide(color: c.primary, width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (exampleLabel != null) ...[
                    Text(
                      exampleLabel!.toUpperCase(),
                      style: context.text.labelSmall.copyWith(
                        color: c.textTertiary,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                  ],
                  Text(exampleTerm!, style: context.text.bodyStrong),
                  if (exampleGloss != null &&
                      exampleGloss!.trim().isNotEmpty) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      exampleGloss!,
                      style: context.text.body.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                  if (exampleEn != null && exampleEn!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      exampleEn!,
                      style: context.text.caption.copyWith(
                        color: c.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (masteryValue != null && masteryLabel != null) ...[
            const SizedBox(height: AppSpace.l),
            Row(
              children: [
                Expanded(
                  child: AppProgressBar(value: masteryValue!, height: 6),
                ),
                const SizedBox(width: AppSpace.m),
                Text(
                  masteryLabel!,
                  style: context.text.labelSmall.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One face of a flashcard.
class FlashcardFace extends StatelessWidget {
  const FlashcardFace({
    super.key,
    required this.headword,
    this.secondary,
    this.example,
    this.hint,
  });

  final String headword;
  final String? secondary;
  final String? example;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.xlAll,
        border: Border.all(color: c.separator),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            headword,
            style: context.text.titleXL,
            textAlign: TextAlign.center,
          ),
          if (secondary != null) ...[
            const SizedBox(height: AppSpace.m),
            Text(
              secondary!,
              style: context.text.body.copyWith(color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
          if (example != null) ...[
            const SizedBox(height: AppSpace.l),
            Text(
              example!,
              style: context.text.caption.copyWith(color: c.textTertiary),
              textAlign: TextAlign.center,
            ),
          ],
          if (hint != null) ...[
            const SizedBox(height: AppSpace.xl),
            Text(
              hint!,
              style: context.text.labelSmall.copyWith(color: c.textTertiary),
            ),
          ],
        ],
      ),
    );
  }
}

/// Everyday phrase row with optional audio.
class PhraseRow extends StatelessWidget {
  const PhraseRow({
    super.key,
    required this.term,
    required this.gloss,
    required this.audioAvailable,
    required this.onPlayAudio,
    required this.listenLabel,
    this.onTap,
  });

  final String term;
  final String gloss;
  final bool audioAvailable;
  final VoidCallback onPlayAudio;
  final String listenLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.base,
            vertical: AppSpace.m,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      term,
                      style: context.text.bodyStrong,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      gloss,
                      style: context.text.body.copyWith(
                        color: c.textSecondary,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s),
              AudioIconButton(
                available: audioAvailable,
                playing: false,
                semanticLabel: listenLabel,
                onPressed: onPlayAudio,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiet achievement tile. Never a game map.
class AchievementTile extends StatelessWidget {
  const AchievementTile({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
    required this.lockedLabel,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
  final String lockedLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '$title. $description. ${unlocked ? '' : lockedLabel}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(AppSpace.base),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(
              color: unlocked ? c.primarySoft : c.separator,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: unlocked ? c.primarySoft : c.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  unlocked ? icon : Icons.lock_outline,
                  size: 18,
                  color: unlocked ? c.primary : c.textTertiary,
                ),
              ),
              const SizedBox(height: AppSpace.m),
              Text(
                title,
                style: context.text.bodyStrong.copyWith(
                  color: unlocked ? c.textPrimary : c.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                description,
                style: context.text.caption.copyWith(color: c.textTertiary),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single benefit line on the paywall. No hype styling.
class BenefitRow extends StatelessWidget {
  const BenefitRow({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_rounded, size: 20, color: c.success),
          const SizedBox(width: AppSpace.m),
          Expanded(child: Text(label, style: context.text.body)),
        ],
      ),
    );
  }
}

/// Compact metric used in summaries and result screens.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.value,
    required this.label,
    this.tone,
  });

  final String value;
  final String label;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '$label $value',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.m,
            vertical: AppSpace.base,
          ),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: c.separator),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: context.text.numberSmall.copyWith(
                  color: tone ?? c.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                label,
                style: context.text.caption.copyWith(color: c.textTertiary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
