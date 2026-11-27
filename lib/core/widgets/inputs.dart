import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

/// Instant, offline search field. No submit button, no spinner.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
    this.onTap,
    this.readOnly = false,
  });

  final String hint;
  final String value;
  final ValueChanged<String> onChanged;
  final bool autofocus;
  final VoidCallback? onTap;
  final bool readOnly;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only follow the parent when it diverges, so typing is never interrupted.
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      autofocus: widget.autofocus,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      textInputAction: TextInputAction.search,
      style: context.text.body,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(Icons.search, size: 20, color: c.textTertiary),
        suffixIcon: widget.value.isEmpty
            ? null
            : IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: c.textTertiary,
                ),
                onPressed: () => widget.onChanged(''),
              ),
      ),
    );
  }
}

class AppFilterChip {
  const AppFilterChip({
    required this.id,
    required this.label,
    required this.selected,
  });

  final String id;
  final String label;
  final bool selected;
}

/// Horizontally scrollable filters. Selected uses a soft tint, not a blue blob.
class FilterChipRow extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.chips,
    required this.onToggle,
  });

  final List<AppFilterChip> chips;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s),
        itemBuilder: (context, i) {
          final chip = chips[i];
          return Semantics(
            button: true,
            selected: chip.selected,
            label: chip.label,
            child: ExcludeSemantics(
              child: Material(
                color: chip.selected ? c.primarySoft : c.surface,
                borderRadius: AppRadius.pillAll,
                child: InkWell(
                  onTap: () => onToggle(chip.id),
                  borderRadius: AppRadius.pillAll,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.base,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.pillAll,
                      border: Border.all(
                        color: chip.selected ? c.primary : c.separator,
                      ),
                    ),
                    child: Text(
                      chip.label,
                      style: context.text.label.copyWith(
                        color: chip.selected ? c.primary : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Radio-style selection row for language, theme and goal pickers.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.badge,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? detail;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: c.surface,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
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
                            label,
                            style: context.text.body,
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
                    if (badge != null) ...[
                      const SizedBox(width: AppSpace.s),
                      Text(
                        badge!,
                        style: context.text.labelSmall.copyWith(
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpace.s),
                    ] else
                      const SizedBox(width: AppSpace.s),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      size: 22,
                      color: selected ? c.primary : c.separator,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
