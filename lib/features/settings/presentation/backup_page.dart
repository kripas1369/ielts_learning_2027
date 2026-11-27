import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/backup_service.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/sheets.dart';
import '../../../l10n/app_localizations.dart';
import 'screens/data_screens.dart';

class BackupPage extends ConsumerWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backup = ref.read(backupServiceProvider);
    final l = AppL10n.of(context);

    return BackupScreen(
      onExport: () async {
        await backup.copyExportToClipboard();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l.settingsExport)),
          );
        }
      },
      onImport: () => _importBackup(context, ref),
    );
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final l = AppL10n.of(context);
    final controller = TextEditingController();
    final confirmed = await showAppSheet<bool>(
      context: context,
      title: l.settingsImport,
      child: TextField(
        controller: controller,
        maxLines: 8,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          hintText: 'Paste backup JSON',
        ),
      ),
      primaryAction: AppButton.primary(
        label: l.settingsImport,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(backupServiceProvider).importJson(controller.text);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Progress imported')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.errorGeneric)),
        );
      }
    }
  }
}
