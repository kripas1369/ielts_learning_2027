import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/inputs.dart';
import '../../../../core/widgets/inset_list.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/states.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/settings_view_state.dart';

/// Export and import, described in plain language before anything happens.
class BackupScreen extends StatelessWidget {
  const BackupScreen({
    super.key,
    required this.onExport,
    required this.onImport,
    this.lastBackupLabel,
    this.busy = false,
  });

  final VoidCallback onExport;
  final VoidCallback onImport;

  /// Preformatted by the engine.
  final String? lastBackupLabel;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppScaffold(
      title: l.backupTitle,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          InlineNotice(text: l.settingsExportNote),
          const Gap.xl(),
          Text(l.settingsExport, style: context.text.headline),
          const Gap.s(),
          Text(
            l.backupExportBody,
            style: context.text.body.copyWith(color: c.textSecondary),
          ),
          const Gap.base(),
          AppButton.primary(
            label: l.settingsExport,
            icon: Icons.upload_file_outlined,
            loading: busy,
            onPressed: onExport,
          ),
          if (lastBackupLabel != null) ...[
            const Gap.s(),
            Text(
              lastBackupLabel!,
              style: context.text.caption.copyWith(color: c.textTertiary),
            ),
          ],
          const Gap.xxl(),
          Text(l.settingsImport, style: context.text.headline),
          const Gap.s(),
          Text(
            l.backupImportBody,
            style: context.text.body.copyWith(color: c.textSecondary),
          ),
          const Gap.base(),
          AppButton.secondary(
            label: l.settingsImport,
            icon: Icons.download_outlined,
            onPressed: () => _confirmImport(context),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmImport(BuildContext context) async {
    final l = AppL10n.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l.settingsImport,
      body: l.backupImportBody,
      confirmLabel: l.settingsImport,
      cancelLabel: l.actionCancel,
      destructive: true,
    );
    if (confirmed) onImport();
  }
}

/// Reminder time and frequency, with the switch that governs both on top.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({
    super.key,
    required this.state,
    required this.onToggleReminders,
    required this.onTimeChanged,
    required this.onFrequencyChanged,
    this.onEditCustomWeekdays,
  });

  final SettingsViewState state;
  final ValueChanged<bool> onToggleReminders;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final ValueChanged<ReminderFrequency> onFrequencyChanged;
  final VoidCallback? onEditCustomWeekdays;

  String _weekdaySummary(AppL10n l) {
    final labels = {
      1: l.weekdayMonday,
      2: l.weekdayTuesday,
      3: l.weekdayWednesday,
      4: l.weekdayThursday,
      5: l.weekdayFriday,
      6: l.weekdaySaturday,
      7: l.weekdaySunday,
    };
    final days = state.customWeekdays.toList()..sort();
    return days.map((d) => labels[d]!).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);

    return AppScaffold(
      title: l.settingsNotifications,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpace.xxl),
        children: [
          InsetGroup(
            children: [
              InsetRow(
                title: l.settingsNotificationsOn,
                icon: Icons.notifications_none_rounded,
                trailing: Switch(
                  value: state.remindersOn,
                  onChanged: onToggleReminders,
                ),
              ),
            ],
          ),
          if (state.remindersOn) ...[
            const Gap.xl(),
            InsetGroup(
              header: l.settingsNotificationTime,
              children: [
                InsetRow(
                  title: l.settingsNotificationTime,
                  value: state.reminderTimeLabel,
                  icon: Icons.schedule_rounded,
                  onTap: () => _pickTime(context),
                ),
              ],
            ),
            const Gap.xl(),
            InsetGroup(
              header: l.settingsFrequency,
              children: [
                for (final frequency in ReminderFrequency.values)
                  ChoiceRow(
                    label: switch (frequency) {
                      ReminderFrequency.daily => l.frequencyDaily,
                      ReminderFrequency.weekdays => l.frequencyWeekdays,
                      ReminderFrequency.custom => l.frequencyCustom,
                      ReminderFrequency.off => l.frequencyOff,
                    },
                    selected: frequency == state.frequency,
                    onTap: () => onFrequencyChanged(frequency),
                  ),
              ],
            ),
            if (state.frequency == ReminderFrequency.custom) ...[
              const Gap.xl(),
              InsetGroup(
                header: l.settingsStudyDays,
                children: [
                  InsetRow(
                    title: l.settingsStudyDays,
                    value: _weekdaySummary(l),
                    icon: Icons.calendar_month_rounded,
                    onTap: onEditCustomWeekdays,
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final parts = state.reminderTimeLabel.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 19,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) onTimeChanged(picked);
  }
}

/// Where the practice content comes from, stated without spin.
class SourceLink {
  const SourceLink({
    required this.title,
    required this.description,
    required this.url,
  });

  final String title;
  final String description;
  final String url;
}

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({
    super.key,
    required this.sources,
    required this.onOpenUrl,
  });

  final List<SourceLink> sources;
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.colors;

    return AppScaffold(
      title: l.settingsSources,
      child: ListView(
        padding: const EdgeInsets.only(
          top: AppSpace.l,
          bottom: AppSpace.xxl,
        ),
        children: [
          InlineNotice(text: l.disclaimerBanner),
          const Gap.l(),
          Text(
            l.sourcesIntro,
            style: context.text.body.copyWith(color: c.textSecondary),
          ),
          const Gap.xl(),
          InsetGroup(
            children: [
              for (final source in sources)
                InsetRow(
                  title: source.title,
                  subtitle: source.description,
                  icon: Icons.link_rounded,
                  onTap: () => onOpenUrl(source.url),
                ),
            ],
          ),
          const Gap.xl(),
          Text(
            l.aboutContentKinds,
            style: context.text.caption.copyWith(color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}
