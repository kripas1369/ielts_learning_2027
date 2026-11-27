import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../domain/content/content_models.dart';
import '../../../domain/sentences/sentence_builder.dart';
import '../../../l10n/app_localizations.dart';
import '../../skills/application/skills_audio.dart';

/// Sentence builder: rebuild a German sentence by tapping its words in order.
///
/// Optional [unitId] limits the sentences to one course unit.
class SentenceBuilderPage extends ConsumerStatefulWidget {
  const SentenceBuilderPage({super.key, this.unitId});

  final String? unitId;

  static const roundSize = 8;

  @override
  ConsumerState<SentenceBuilderPage> createState() =>
      _SentenceBuilderPageState();
}

class _SentenceBuilderPageState extends ConsumerState<SentenceBuilderPage> {
  final _random = Random();
  late List<SentenceItem> _items;
  SentenceBuilderRound? _round;
  int _index = 0;
  int _correct = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final content = ref.read(contentRepositoryProvider);
    var pool = content.getSentences(unitId: widget.unitId);
    if (pool.isEmpty) pool = content.getSentences();
    _items = List.of(pool)..shuffle(_random);
    _items = _items.take(SentenceBuilderPage.roundSize).toList();
    _index = 0;
    _correct = 0;
    _done = false;
    _startCurrent();
  }

  void _startCurrent() {
    _round = _items.isEmpty
        ? null
        : SentenceBuilderRound(item: _items[_index], random: _random);
  }

  void _place(int bankIndex) {
    _round?.place(bankIndex);
    setState(() {});
  }

  void _removeAt(int position) {
    _round?.removeAt(position);
    setState(() {});
  }

  void _clear() {
    _round?.reset();
    setState(() {});
  }

  Future<void> _check() async {
    final round = _round;
    if (round == null) return;
    final result = round.check();
    if (result == true) _correct++;
    setState(() {});
    if (result != null) {
      await ref.read(studyServiceProvider).recordSkillsActivity();
    }
  }

  Future<void> _next() async {
    if (_index >= _items.length - 1) {
      final purchased = ref.read(premiumServiceProvider).purchasedPremium;
      if (!purchased) {
        await ref.read(adServiceProvider).maybeShowResultAd();
      }
      if (!mounted) return;
      setState(() => _done = true);
      return;
    }
    _index++;
    _startCurrent();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final round = _round;
    return AppScaffold(
      title: l.sbTitle,
      child: round == null
          ? Center(child: Text(l.sbEmpty))
          : _done
          ? _Done(
              correct: _correct,
              total: _items.length,
              onAgain: () => setState(_newRound),
            )
          : _Round(
              round: round,
              index: _index,
              total: _items.length,
              onPlace: _place,
              onRemove: _removeAt,
              onClear: _clear,
              onCheck: _check,
              onNext: _next,
              onSpeak: () => playTerm(ref, round.item.text),
              onSpeakSlow: () =>
                  playTerm(ref, round.item.text, slow: true),
            ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({
    required this.round,
    required this.index,
    required this.total,
    required this.onPlace,
    required this.onRemove,
    required this.onClear,
    required this.onCheck,
    required this.onNext,
    required this.onSpeak,
    required this.onSpeakSlow,
  });

  final SentenceBuilderRound round;
  final int index;
  final int total;
  final ValueChanged<int> onPlace;
  final ValueChanged<int> onRemove;
  final VoidCallback onClear;
  final Future<void> Function() onCheck;
  final VoidCallback onNext;
  final VoidCallback onSpeak;
  final VoidCallback onSpeakSlow;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    final item = round.item;
    final checked = round.checked;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.xxl),
      children: [
        Text(
          '${index + 1} / $total',
          style: context.text.label.copyWith(color: c.textSecondary),
        ),
        const Gap.s(),
        Container(
          padding: const EdgeInsets.all(AppSpace.base),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: c.separator),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.sbMeaning,
                style: context.text.caption.copyWith(color: c.textTertiary),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(item.ne, style: context.text.bodyStrong),
              const SizedBox(height: AppSpace.xs),
              Text(
                item.en,
                style: context.text.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        const Gap.m(),
        Text(l.sbInstruction, style: context.text.body),
        const Gap.s(),
        _AnswerRow(words: round.answer, enabled: !checked, onRemove: onRemove),
        const Gap.m(),
        Wrap(
          spacing: AppSpace.s,
          runSpacing: AppSpace.s,
          children: [
            for (final i in round.available)
              _WordChip(
                label: round.bank[i],
                enabled: !checked,
                onTap: () => onPlace(i),
              ),
          ],
        ),
        const Gap.l(),
        if (!checked)
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: l.sbClear,
                  onPressed: round.answer.isEmpty ? null : onClear,
                ),
              ),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: AppButton.primary(
                  label: l.sbCheck,
                  onPressed: round.complete ? () => onCheck() : null,
                ),
              ),
            ],
          )
        else ...[
          _Feedback(correct: round.correct),
          const Gap.m(),
          Container(
            padding: const EdgeInsets.all(AppSpace.base),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: c.separator),
            ),
            child: Row(
              children: [
                Expanded(child: Text(item.text, style: context.text.headline)),
                IconButton(
                  tooltip: l.wordListen,
                  icon: Icon(Icons.volume_up_rounded, color: c.primary),
                  onPressed: onSpeak,
                ),
                IconButton(
                  tooltip: l.wordListenSlow,
                  icon: Icon(Icons.slow_motion_video_rounded, color: c.primary),
                  onPressed: onSpeakSlow,
                ),
              ],
            ),
          ),
          const Gap.s(),
          Text(item.explanation, style: context.text.body),
          const SizedBox(height: AppSpace.xs),
          Text(
            item.explanationNepali,
            style: context.text.caption.copyWith(color: c.textSecondary),
          ),
          const Gap.l(),
          AppButton.primary(label: l.sbNext, onPressed: onNext),
        ],
      ],
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.words,
    required this.enabled,
    required this.onRemove,
  });

  final List<String> words;
  final bool enabled;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.all(AppSpace.s),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: c.separator),
      ),
      child: words.isEmpty
          ? Text('…', style: context.text.body.copyWith(color: c.textTertiary))
          : Wrap(
              spacing: AppSpace.s,
              runSpacing: AppSpace.s,
              children: [
                for (var i = 0; i < words.length; i++)
                  _WordChip(
                    label: words[i],
                    enabled: enabled,
                    filled: true,
                    onTap: () => onRemove(i),
                  ),
              ],
            ),
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({
    required this.label,
    required this.enabled,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final bool enabled;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: filled ? c.primarySoft : c.surface,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.base,
            vertical: AppSpace.s,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: filled ? c.primary : c.separator),
          ),
          child: Text(
            label,
            style: context.text.body.copyWith(
              color: enabled ? c.textPrimary : c.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.correct});

  final bool correct;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.base),
      decoration: BoxDecoration(
        color: correct ? c.successSoft : c.errorSoft,
        borderRadius: AppRadius.lgAll,
      ),
      child: Row(
        children: [
          Icon(
            correct ? Icons.check_circle : Icons.cancel,
            color: correct ? c.success : c.error,
          ),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Text(
              correct ? l.sbCorrect : l.sbWrong,
              style: context.text.bodyStrong.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({
    required this.correct,
    required this.total,
    required this.onAgain,
  });

  final int correct;
  final int total;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.xxl),
      children: [
        Text(l.sbDone, style: context.text.title, textAlign: TextAlign.center),
        const Gap.m(),
        Text(
          l.sbRoundScore(correct, total),
          style: context.text.bodyStrong,
          textAlign: TextAlign.center,
        ),
        const Gap.l(),
        AppButton.primary(label: l.sbPracticeAgain, onPressed: onAgain),
      ],
    );
  }
}
