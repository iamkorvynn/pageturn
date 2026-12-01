import 'package:material_ui/material_ui.dart';

/// Theme preference persisted in local settings.
enum AppThemePreference {
  system('system', 'System default'),
  light('light', 'Warm paper (Light)'),
  dark('dark', 'Warm ink (Dark)');

  const AppThemePreference(this.storageKey, this.label);

  final String storageKey;
  final String label;

  /// Converts to Flutter's [ThemeMode].
  ThemeMode get themeMode {
    switch (this) {
      case AppThemePreference.system:
        return ThemeMode.system;
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  /// Parses a stored string key, defaulting to [AppThemePreference.system].
  static AppThemePreference fromStorageKey(String? key) {
    for (final value in AppThemePreference.values) {
      if (value.storageKey == key) {
        return value;
      }
    }
    return AppThemePreference.system;
  }
}

/// User preferences persisted locally in SQLite.
class AppSettings {
  const AppSettings({
    this.dailyPageGoal = defaultDailyPageGoal,
    this.reminderEnabled = false,
    this.reminderHour = defaultReminderHour,
    this.reminderMinute = defaultReminderMinute,
    this.themePreference = AppThemePreference.system,
  });

  static const int defaultDailyPageGoal = 20;
  static const int defaultReminderHour = 20;
  static const int defaultReminderMinute = 0;

  final int dailyPageGoal;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final AppThemePreference themePreference;

  /// Reminder time as Material [TimeOfDay].
  TimeOfDay get reminderTimeOfDay =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  /// Creates an updated copy of [AppSettings].
  AppSettings copyWith({
    int? dailyPageGoal,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    AppThemePreference? themePreference,
  }) {
    return AppSettings(
      dailyPageGoal: (dailyPageGoal ?? this.dailyPageGoal).clamp(1, 10000),
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: (reminderHour ?? this.reminderHour).clamp(0, 23),
      reminderMinute: (reminderMinute ?? this.reminderMinute).clamp(0, 59),
      themePreference: themePreference ?? this.themePreference,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.dailyPageGoal == dailyPageGoal &&
        other.reminderEnabled == reminderEnabled &&
        other.reminderHour == reminderHour &&
        other.reminderMinute == reminderMinute &&
        other.themePreference == themePreference;
  }

  @override
  int get hashCode => Object.hash(
    dailyPageGoal,
    reminderEnabled,
    reminderHour,
    reminderMinute,
    themePreference,
  );
}
