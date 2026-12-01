import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/app_settings.dart';

void main() {
  group('AppSettings bounds and equality', () {
    test('clamps dailyPageGoal between 1 and 10000', () {
      const base = AppSettings();
      expect(base.copyWith(dailyPageGoal: -50).dailyPageGoal, 1);
      expect(base.copyWith(dailyPageGoal: 1).dailyPageGoal, 1);
      expect(base.copyWith(dailyPageGoal: 50000).dailyPageGoal, 10000);
    });

    test('clamps reminderHour 0..23 and reminderMinute 0..59', () {
      const base = AppSettings();
      final low = base.copyWith(reminderHour: -2, reminderMinute: -1);
      expect(low.reminderHour, 0);
      expect(low.reminderMinute, 0);

      final high = base.copyWith(reminderHour: 24, reminderMinute: 60);
      expect(high.reminderHour, 23);
      expect(high.reminderMinute, 59);
    });

    test('equality and hashCode reflect all settings fields', () {
      const a = AppSettings(dailyPageGoal: 25, reminderEnabled: true);
      const b = AppSettings(dailyPageGoal: 25, reminderEnabled: true);
      const c = AppSettings(dailyPageGoal: 30, reminderEnabled: true);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });
  });
}
