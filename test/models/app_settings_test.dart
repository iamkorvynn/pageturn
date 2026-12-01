import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/app_settings.dart';

void main() {
  group('AppThemePreference', () {
    test('maps storage keys and ThemeMode correctly', () {
      expect(AppThemePreference.system.themeMode, ThemeMode.system);
      expect(AppThemePreference.light.themeMode, ThemeMode.light);
      expect(AppThemePreference.dark.themeMode, ThemeMode.dark);

      for (final pref in AppThemePreference.values) {
        expect(AppThemePreference.fromStorageKey(pref.storageKey), pref);
      }
      expect(AppThemePreference.fromStorageKey(null), AppThemePreference.system);
      expect(
        AppThemePreference.fromStorageKey('unknown'),
        AppThemePreference.system,
      );
    });
  });

  group('AppSettings', () {
    test('provides sensible default values', () {
      const settings = AppSettings();
      expect(settings.dailyPageGoal, 20);
      expect(settings.reminderEnabled, isFalse);
      expect(settings.reminderHour, 20);
      expect(settings.reminderMinute, 0);
      expect(settings.themePreference, AppThemePreference.system);
      expect(
        settings.reminderTimeOfDay,
        const TimeOfDay(hour: 20, minute: 0),
      );
    });

    test('copyWith clamps invalid bounds and updates values', () {
      const settings = AppSettings();
      final updated = settings.copyWith(
        dailyPageGoal: 0,
        reminderEnabled: true,
        reminderHour: 28,
        reminderMinute: -5,
        themePreference: AppThemePreference.dark,
      );
      expect(updated.dailyPageGoal, 1);
      expect(updated.reminderEnabled, isTrue);
      expect(updated.reminderHour, 23);
      expect(updated.reminderMinute, 0);
      expect(updated.themePreference, AppThemePreference.dark);
    });
  });
}
