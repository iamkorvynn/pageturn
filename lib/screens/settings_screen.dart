import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';
import 'package:pageturn/utils/date_utils_helper.dart';
import 'package:pageturn/widgets/confirm_dialog.dart';
import 'package:pageturn/widgets/daily_goal_dialog.dart';

/// Settings tab for configuring daily page goal (with inline stepper + dialog),
/// reading reminder, paper/ink theme, and clearing all local data.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appState});

  final AppState appState;

  Future<void> _editDailyGoal(BuildContext context, int currentGoal) async {
    final nextGoal = await showDailyGoalDialog(
      context: context,
      initialGoal: currentGoal,
    );
    if (nextGoal == null) return;
    await appState.updateDailyPageGoal(nextGoal);
  }

  Future<void> _stepDailyGoal(int currentGoal, int delta) async {
    final nextGoal = (currentGoal + delta).clamp(1, 10000);
    if (nextGoal == currentGoal) return;
    await appState.updateDailyPageGoal(nextGoal);
  }

  Future<void> _toggleReminder(BuildContext context, bool enabled) async {
    final ok = await appState.setReminderEnabled(enabled);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Notification permission is required to enable daily reminders.',
          ),
        ),
      );
    }
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    TimeOfDay current,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
    );
    if (picked == null) return;
    await appState.updateReminderTime(picked);
  }

  Future<void> _clearAllData(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Clear all data?',
      message:
          'This permanently deletes every book, reading session, streak, and resets settings.',
      confirmLabel: 'Clear Everything',
      isDestructive: true,
    );
    if (!confirmed) return;
    await appState.clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All local reading data cleared.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final settings = appState.settings;
        final scheme = Theme.of(context).colorScheme;
        final custom = Theme.of(context).extension<PageTurnColors>();

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                Text(
                  'Reading Goal',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    key: const ValueKey<String>('settings_daily_goal_tile'),
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.flag_outlined,
                        color: scheme.primary,
                        size: 20,
                      ),
                    ),
                    title: const Text('Daily page goal'),
                    subtitle: Text('${settings.dailyPageGoal} pages per day'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Decrease daily goal',
                          visualDensity: VisualDensity.compact,
                          onPressed: settings.dailyPageGoal > 1
                              ? () => _stepDailyGoal(settings.dailyPageGoal, -5)
                              : null,
                          icon: const Icon(Icons.remove, size: 18),
                        ),
                        const SizedBox(width: 4),
                        IconButton.filled(
                          tooltip: 'Increase daily goal',
                          visualDensity: VisualDensity.compact,
                          onPressed: settings.dailyPageGoal < 10000
                              ? () => _stepDailyGoal(settings.dailyPageGoal, 5)
                              : null,
                          icon: const Icon(Icons.add, size: 18),
                        ),
                      ],
                    ),
                    onTap: () =>
                        _editDailyGoal(context, settings.dailyPageGoal),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Daily Reminder',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        key: const ValueKey<String>('settings_reminder_switch'),
                        secondary: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer.withValues(
                              alpha: 0.7,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.notifications_outlined,
                            color: scheme.primary,
                            size: 20,
                          ),
                        ),
                        title: const Text('Daily reading reminder'),
                        subtitle: Text(
                          settings.reminderEnabled
                              ? 'Scheduled daily at ${DateUtilsHelper.formatTimeOfDay(settings.reminderHour, settings.reminderMinute)}'
                              : 'Reminders are off',
                        ),
                        value: settings.reminderEnabled,
                        onChanged: (val) => _toggleReminder(context, val),
                      ),
                      Divider(height: 1, color: scheme.outlineVariant),
                      ListTile(
                        key: const ValueKey<String>(
                          'settings_reminder_time_tile',
                        ),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.schedule_outlined,
                            color: scheme.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                        title: const Text('Reminder time'),
                        subtitle: Text(
                          DateUtilsHelper.formatTimeOfDay(
                            settings.reminderHour,
                            settings.reminderMinute,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                        ),
                        onTap: () => _pickReminderTime(
                          context,
                          settings.reminderTimeOfDay,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Appearance',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<AppThemePreference>(
                            segments: const <ButtonSegment<AppThemePreference>>[
                              ButtonSegment<AppThemePreference>(
                                value: AppThemePreference.system,
                                label: Text('System'),
                              ),
                              ButtonSegment<AppThemePreference>(
                                value: AppThemePreference.light,
                                label: Text('Paper'),
                              ),
                              ButtonSegment<AppThemePreference>(
                                value: AppThemePreference.dark,
                                label: Text('Ink'),
                              ),
                            ],
                            selected: <AppThemePreference>{
                              settings.themePreference,
                            },
                            onSelectionChanged: (selection) {
                              appState.updateThemePreference(selection.first);
                            },
                            showSelectedIcon: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Data & Storage',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    key: const ValueKey<String>('settings_clear_data_tile'),
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: scheme.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.delete_forever_outlined,
                        color: scheme.error,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'Clear all data',
                      style: TextStyle(
                        color: scheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Delete all books, sessions, and reset settings',
                    ),
                    onTap: () => _clearAllData(context),
                  ),
                ),
                const SizedBox(height: 22),
                Center(
                  child: Column(
                    children: [
                      Text(
                        'PageTurn • Local-only reading tracker',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'v1.1.0',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: custom?.inkMuted ?? scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
