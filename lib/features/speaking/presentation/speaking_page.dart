import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/config/premium_access.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../domain/content/content_models.dart';
import '../../../domain/speaking/speech_comparison.dart';
import '../../../l10n/app_localizations.dart';
import '../../ads/presentation/unlock_ad_sheet.dart';
import '../../skills/application/skills_audio.dart';

/// Say a German sentence aloud. The recogniser runs on the device; the words
/// it heard are compared with the target. A typed fallback keeps the page
/// useful where speech recognition is unavailable.
class SpeakingPage extends ConsumerStatefulWidget {
  const SpeakingPage({super.key});

  @override
  ConsumerState<SpeakingPage> createState() => _SpeakingPageState();
}

class _SpeakingPageState extends ConsumerState<SpeakingPage> {
  final _typed = TextEditingController();
  int _index = 0;
  int _speakResultCount = 0;
  bool _listening = false;
  bool _speechUnavailable = false;
  String _heard = '';
  SpeechComparison? _comparison;

  @override
  void initState() {
    super.initState();
    // Rebuild so the typed-check button enables as soon as text is entered.
    _typed.addListener(() => setState(() {}));
  }

  @override
  void deactivate() {
    ref.read(speechInputServiceProvider).stop();
    stopAudio(ref);
    super.deactivate();
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _resetRound() {
    _heard = '';
    _comparison = null;
    _typed.clear();
  }

  Future<void> _finish(SentenceItem sentence) async {
    final result = compareSpeech(sentence.text, _heard);
    _speakResultCount++;
    if (mounted) {
      setState(() => _listening = false);
    }
    final purchased = ref.read(premiumServiceProvider).purchasedPremium;
    if (_speakResultCount % 3 == 0 &&
        PremiumAccess.showAds(purchasedPremium: purchased)) {
      await ref.read(adServiceProvider).showInterstitial();
    }
    if (!mounted) return;
    setState(() {
      _comparison = result;
    });
  }

  Future<void> _toggleMic(SentenceItem sentence) async {
    final speech = ref.read(speechInputServiceProvider);
    if (_listening) {
      await speech.stop();
      if (mounted) _finish(sentence);
      return;
    }
    await stopAudio(ref);
    setState(() {
      _resetRound();
      _speechUnavailable = false;
      _listening = true;
    });
    final started = await speech.listen(
      onWords: (words, finalResult) {
        if (!mounted) return;
        setState(() => _heard = words);
        if (finalResult) _finish(sentence);
      },
      onDone: () {
        if (!mounted || !_listening) return;
        if (_heard.trim().isNotEmpty) {
          _finish(sentence);
        } else {
          setState(() => _listening = false);
        }
      },
    );
    if (!started && mounted) {
      setState(() {
        _listening = false;
        _speechUnavailable = true;
      });
    }
  }

  void _checkTyped(SentenceItem sentence) {
    setState(() {
      _heard = _typed.text;
      _comparison = compareSpeech(sentence.text, _heard);
    });
  }

  Future<void> _next(int count) async {
    final nextIndex = (_index + 1) % count;
    final ads = ref.read(adServiceProvider);
    final purchased = ref.read(premiumServiceProvider).purchasedPremium;
    if (ads.isSpeakingIndexLocked(nextIndex, purchasedPremium: purchased)) {
      final unlocked = await showAdUnlockSheet(
        context: context,
        ref: ref,
        contentId: AdConfig.speakingAllId,
        contentTitle: AppL10n.of(context).speakingTitle,
      );
      if (!unlocked || !mounted) return;
    }
    setState(() {
      _index = nextIndex;
      _speechUnavailable = false;
      _listening = false;
      _resetRound();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final sentences = ref.watch(contentRepositoryProvider).getSentences();

    if (sentences.isEmpty) {
      return AppScaffold(
        title: l.speakingTitle,
        child: Center(child: Text(l.speakingNone)),
      );
    }

    final sentence = sentences[_index % sentences.length];
    final comparison = _comparison;

    return AppScaffold(
      title: l.speakingTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, AppSpace.s, 0, AppSpace.xxl),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpace.base),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: c.separator, width: 0.75),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${(_index % sentences.length) + 1} / ${sentences.length} · Read aloud',
                  style: context.text.caption.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap.s(),
                Text(sentence.text, style: context.text.title),
                if (sentence.en.trim().isNotEmpty &&
                    sentence.en.trim().toLowerCase() !=
                        sentence.text.trim().toLowerCase()) ...[
                  const Gap.xs(),
                  Text(
                    sentence.en,
                    style: context.text.bodySmall.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
                if (sentence.ne.trim().isNotEmpty) ...[
                  const Gap.s(),
                  Text(
                    sentence.ne,
                    style: context.text.caption.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
                const Gap.m(),
                Wrap(
                  spacing: AppSpace.s,
                  runSpacing: AppSpace.s,
                  children: [
                    AppButton.secondary(
                      label: l.speakingListen,
                      icon: Icons.volume_up_rounded,
                      onPressed: () => playTerm(ref, sentence.text),
                    ),
                    AppButton.ghost(
                      label: l.speakingListenSlow,
                      icon: Icons.slow_motion_video_rounded,
                      onPressed: () =>
                          playTerm(ref, sentence.text, slow: true),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Gap.base(),
          AppButton.primary(
            label: _listening ? l.speakingStop : l.speakingStart,
            icon: _listening ? Icons.stop_rounded : Icons.mic_rounded,
            onPressed: () => _toggleMic(sentence),
            expand: true,
          ),
          if (_listening) ...[
            const Gap.m(),
            _ListeningCard(
              title: l.speakingListening,
              heard: _heard,
            ),
          ],
          if (_speechUnavailable) ...[
            const Gap.s(),
            Text(
              l.speakingUnavailable,
              style: context.text.caption.copyWith(color: c.error),
            ),
          ],
          if (comparison != null) ...[
            const Gap.base(),
            Container(
              padding: const EdgeInsets.all(AppSpace.base),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: c.separator, width: 0.75),
              ),
              child: _ResultCard(comparison: comparison),
            ),
          ],
          const Gap.base(),
          TextField(
            controller: _typed,
            decoration: InputDecoration(
              labelText: l.speakingTypeLabel,
              filled: true,
              fillColor: c.surface,
              border: OutlineInputBorder(
                borderRadius: AppRadius.mdAll,
                borderSide: BorderSide(color: c.separator),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.mdAll,
                borderSide: BorderSide(color: c.separator),
              ),
            ),
            onSubmitted: (_) => _checkTyped(sentence),
          ),
          const Gap.s(),
          AppButton.secondary(
            label: l.speakingCheckTyped,
            icon: Icons.keyboard_outlined,
            onPressed: _typed.text.trim().isEmpty
                ? null
                : () => _checkTyped(sentence),
            expand: true,
          ),
          const Gap.m(),
          AppButton.primary(
            label: l.speakingNext,
            icon: Icons.arrow_forward_rounded,
            onPressed: () => _next(sentences.length),
            expand: true,
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.comparison});

  final SpeechComparison comparison;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final missed = comparison.missing;
    final extra = comparison.extra;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.speakingResult(comparison.percent),
          style: context.text.headline.copyWith(
            color: comparison.perfect ? c.success : c.textPrimary,
          ),
        ),
        const Gap.s(),
        if (comparison.perfect)
          Text(l.speakingPerfect, style: context.text.body)
        else ...[
          Wrap(
            spacing: AppSpace.s,
            runSpacing: AppSpace.s,
            children: [
              for (final word in comparison.alignment)
                if (word.status != SpokenWordStatus.extra)
                  _WordChip(
                    text: word.text,
                    matched: word.status == SpokenWordStatus.matched,
                  ),
            ],
          ),
          if (missed.isNotEmpty) ...[
            const Gap.s(),
            Text(
              l.speakingMissed(missed.join(' ')),
              style: context.text.caption.copyWith(color: c.error),
            ),
          ],
          if (extra.isNotEmpty) ...[
            const Gap.s(),
            Text(
              l.speakingExtra(extra.join(' ')),
              style: context.text.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.text, required this.matched});

  final String text;
  final bool matched;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = matched ? c.success : c.error;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: matched ? c.successSoft : c.errorSoft,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(text, style: context.text.body.copyWith(color: color)),
    );
  }
}

class _ListeningCard extends StatefulWidget {
  const _ListeningCard({required this.title, required this.heard});

  final String title;
  final String heard;

  @override
  State<_ListeningCard> createState() => _ListeningCardState();
}

class _ListeningCardState extends State<_ListeningCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.base),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: c.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.12).animate(
              CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
            ),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.primary,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(Icons.mic_rounded, color: c.onPrimary, size: 22),
            ),
          ),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: context.text.bodyStrong.copyWith(color: c.primary),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.heard.isEmpty
                      ? 'Speak the sentence clearly…'
                      : widget.heard,
                  style: context.text.bodySmall.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
