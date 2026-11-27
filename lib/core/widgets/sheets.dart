import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';

/// Standard modal sheet: drag handle, title, scrollable body, safe-area
/// padding. Used for notes, reports, pickers and short explanations.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
  Widget? primaryAction,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    builder: (context) => AppSheetFrame(
      title: title,
      primaryAction: primaryAction,
      child: child,
    ),
  );
}

class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({
    super.key,
    required this.title,
    required this.child,
    this.primaryAction,
  });

  final String title;
  final Widget child;
  final Widget? primaryAction;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.l,
                0,
                AppSpace.l,
                AppSpace.base,
              ),
              child: Semantics(
                header: true,
                child: Text(title, style: context.text.title),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
                child: child,
              ),
            ),
            if (primaryAction != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.l,
                  AppSpace.base,
                  AppSpace.l,
                  AppSpace.base,
                ),
                child: primaryAction!,
              )
            else
              const SizedBox(height: AppSpace.l),
          ],
        ),
      ),
    );
  }
}

/// Destructive or interrupting confirmation. Cancel is always the easy path.
Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final c = context.colors;
      return AlertDialog(
        title: Text(title),
        content: Text(body),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpace.base,
          0,
          AppSpace.base,
          AppSpace.base,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              cancelLabel,
              style: context.text.label.copyWith(color: c.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              confirmLabel,
              style: context.text.label.copyWith(
                color: destructive ? c.error : c.primary,
              ),
            ),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Sticky bottom action bar that sits above the safe area.
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({
    super.key,
    required this.child,
    this.secondary,
    this.above,
  });

  final Widget child;
  final Widget? secondary;

  /// Optional content rendered above the buttons, such as an ad slot.
  final Widget? above;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.canvas,
        border: Border(top: BorderSide(color: c.separator)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?above,
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              AppSpace.s,
              AppSpace.l,
              AppSpace.s,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                child,
                if (secondary != null) ...[
                  const SizedBox(height: AppSpace.s),
                  secondary!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple text-entry sheet body used for notes.
class NoteSheetBody extends StatefulWidget {
  const NoteSheetBody({
    super.key,
    required this.initialValue,
    required this.hint,
    required this.saveLabel,
    required this.onSave,
  });

  final String initialValue;
  final String hint;
  final String saveLabel;
  final ValueChanged<String> onSave;

  @override
  State<NoteSheetBody> createState() => _NoteSheetBodyState();
}

class _NoteSheetBodyState extends State<NoteSheetBody> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          maxLines: 5,
          autofocus: true,
          decoration: InputDecoration(hintText: widget.hint),
        ),
        const SizedBox(height: AppSpace.base),
        AppButton.primary(
          label: widget.saveLabel,
          onPressed: () {
            widget.onSave(_controller.text.trim());
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
