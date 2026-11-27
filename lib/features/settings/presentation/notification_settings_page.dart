import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../application/settings_controller.dart';
import 'state/settings_view_state.dart';
import 'screens/data_screens.dart';

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return NotificationSettingsScreen(
      state: state,
      onToggleReminders: controller.setRemindersEnabled,
      onTimeChanged: controller.setReminderTime,
      onFrequencyChanged: (frequency) async {
        await controller.setReminderFrequency(frequency);
        if (!context.mounted) return;
        if (frequency == ReminderFrequency.custom) {
          await showStudyWeekdayPicker(context, ref);
        }
      },
      onEditCustomWeekdays: () => showStudyWeekdayPicker(context, ref),
    );
  }
}

/// Custom weekday picker for notification reminders (UI-10).
Future<void> showStudyWeekdayPicker(
  BuildContext context,
  WidgetRef ref,
) async {
  final settings = ref.read(settingsControllerProvider);
  final selected = Set<int>.from(settings.customWeekdays);
  final controller = ref.read(settingsControllerProvider.notifier);
  final l = AppL10n.of(context);

  final weekdays = {
    1: l.weekdayMonday,
    2: l.weekdayTuesday,
    3: l.weekdayWednesday,
    4: l.weekdayThursday,
    5: l.weekdayFriday,
    6: l.weekdaySaturday,
    7: l.weekdaySunday,
  };

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.settingsStudyDays,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  l.frequencyCustom,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                for (final entry in weekdays.entries)
                  CheckboxListTile(
                    title: Text(entry.value),
                    value: selected.contains(entry.key),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          selected.add(entry.key);
                        } else if (selected.length > 1) {
                          selected.remove(entry.key);
                        }
                      });
                    },
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    await controller.setCustomWeekdays(selected);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(l.actionSave),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
