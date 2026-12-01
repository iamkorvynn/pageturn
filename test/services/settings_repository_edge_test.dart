import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/services/settings_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('SettingsRepository fallback and atomic overwrite', () {
    late DatabaseHelper dbHelper;
    late SettingsRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      repo = SettingsRepository(dbHelper);
    });

    tearDown(() async => dbHelper.close());

    test('falls back to defaults when stored values are malformed', () async {
      final db = await dbHelper.database;
      await db.insert(DatabaseHelper.tableSettings, {
        'key': 'daily_page_goal',
        'value': 'not-a-number',
      });
      await db.insert(DatabaseHelper.tableSettings, {
        'key': 'reminder_hour',
        'value': 'invalid',
      });
      await db.insert(DatabaseHelper.tableSettings, {
        'key': 'theme_preference',
        'value': 'unknown_theme',
      });

      final loaded = await repo.loadSettings();
      expect(loaded.dailyPageGoal, AppSettings.defaultDailyPageGoal);
      expect(loaded.reminderHour, AppSettings.defaultReminderHour);
      expect(loaded.themePreference, AppThemePreference.system);
      expect(loaded.reminderEnabled, isFalse);
    });

    test('overwrites settings cleanly and resets back to defaults', () async {
      const first = AppSettings(
        dailyPageGoal: 50,
        reminderEnabled: true,
        reminderHour: 8,
        reminderMinute: 15,
        themePreference: AppThemePreference.dark,
      );
      await repo.saveSettings(first);
      expect(await repo.loadSettings(), first);

      const second = AppSettings(
        dailyPageGoal: 30,
        reminderEnabled: false,
        reminderHour: 21,
        reminderMinute: 45,
        themePreference: AppThemePreference.light,
      );
      await repo.saveSettings(second);
      expect(await repo.loadSettings(), second);

      final reset = await repo.resetSettings();
      expect(reset, const AppSettings());
      expect(await repo.loadSettings(), const AppSettings());
    });
  });
}
