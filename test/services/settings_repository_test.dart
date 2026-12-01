import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/services/settings_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('SettingsRepository', () {
    late DatabaseHelper dbHelper;
    late SettingsRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      repo = SettingsRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('loadSettings returns defaults when table is empty', () async {
      final settings = await repo.loadSettings();
      expect(settings, const AppSettings());
    });

    test('saveSettings persists and loadSettings restores all fields', () async {
      const custom = AppSettings(
        dailyPageGoal: 35,
        reminderEnabled: true,
        reminderHour: 21,
        reminderMinute: 15,
        themePreference: AppThemePreference.dark,
      );
      await repo.saveSettings(custom);

      final loaded = await repo.loadSettings();
      expect(loaded, custom);
    });

    test('resetSettings restores default settings', () async {
      await repo.saveSettings(
        const AppSettings(dailyPageGoal: 50, reminderEnabled: true),
      );
      final reset = await repo.resetSettings();
      expect(reset, const AppSettings());
      expect(await repo.loadSettings(), const AppSettings());
    });
  });
}
