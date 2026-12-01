import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:sqflite/sqflite.dart';

/// Persistence repository for [AppSettings] in SQLite key-value storage.
class SettingsRepository {
  SettingsRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  static const String _keyDailyGoal = 'daily_page_goal';
  static const String _keyReminderEnabled = 'reminder_enabled';
  static const String _keyReminderHour = 'reminder_hour';
  static const String _keyReminderMinute = 'reminder_minute';
  static const String _keyThemePreference = 'theme_preference';

  /// Loads persisted settings or returns defaults when unset.
  Future<AppSettings> loadSettings() async {
    final db = await _dbHelper.database;
    final rows = await db.query(DatabaseHelper.tableSettings);
    if (rows.isEmpty) {
      return const AppSettings();
    }

    final map = <String, String>{
      for (final row in rows)
        if (row['key'] is String && row['value'] is String)
          row['key']! as String: row['value']! as String,
    };

    return AppSettings(
      dailyPageGoal:
          int.tryParse(map[_keyDailyGoal] ?? '') ??
          AppSettings.defaultDailyPageGoal,
      reminderEnabled: map[_keyReminderEnabled] == 'true',
      reminderHour:
          int.tryParse(map[_keyReminderHour] ?? '') ??
          AppSettings.defaultReminderHour,
      reminderMinute:
          int.tryParse(map[_keyReminderMinute] ?? '') ??
          AppSettings.defaultReminderMinute,
      themePreference: AppThemePreference.fromStorageKey(
        map[_keyThemePreference],
      ),
    );
  }

  /// Persists [settings] atomically in SQLite.
  Future<void> saveSettings(AppSettings settings) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      final entries = <String, String>{
        _keyDailyGoal: settings.dailyPageGoal.toString(),
        _keyReminderEnabled: settings.reminderEnabled.toString(),
        _keyReminderHour: settings.reminderHour.toString(),
        _keyReminderMinute: settings.reminderMinute.toString(),
        _keyThemePreference: settings.themePreference.storageKey,
      };
      for (final entry in entries.entries) {
        await txn.insert(
          DatabaseHelper.tableSettings,
          <String, Object?>{'key': entry.key, 'value': entry.value},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Resets all persisted settings back to defaults.
  Future<AppSettings> resetSettings() async {
    final db = await _dbHelper.database;
    await db.delete(DatabaseHelper.tableSettings);
    return const AppSettings();
  }
}
