import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/app_settings.dart';

void main() {
  group('AppSettings and AppThemePreference', () {
    test('AppThemePreference defaults to system for unknown or empty keys', () {
      expect(AppThemePreference.fromStorageKey(null), AppThemePreference.system);
      expect(AppThemePreference.fromStorageKey(''), AppThemePreference.system);
      expect(
        AppThemePreference.fromStorageKey('DARK'),
        AppThemePreference.system,
      );
      expect(
        AppThemePreference.fromStorageKey('sepia'),
        AppThemePreference.system,
      );
    });

    test('AppThemePreference exposes non-empty labels and distinct modes', () {
      expect(AppThemePreference.system.themeMode, ThemeMode.system);
      expect(AppThemePreference.light.themeMode, ThemeMode.light);
      expect(AppThemePreference.dark.themeMode, ThemeMode.dark);
      for (final pref in AppThemePreference.values) {
        expect(pref.label.trim(), isNotEmpty);
        expect(pref.storageKey.trim(), isNotEmpty);
      }
    });

    test('reminderTimeOfDay reflects updated reminderHour and reminderMinute', () {
      const base = AppSettings();
      expect(base.reminderTimeOfDay, const TimeOfDay(hour: 20, minute: 0));
      final updated = base.copyWith(reminderHour: 7, reminderMinute: 45);
      expect(updated.reminderTimeOfDay, const TimeOfDay(hour: 7, minute: 45));
    });
  });
}
