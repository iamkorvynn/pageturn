import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator year and leap-year boundaries', () {
    test('counts streak seamlessly across Dec 31 to Jan 1', () {
      final now = DateTime(2027, 1, 2, 11, 0);
      final days = {
        DateTime(2026, 12, 30),
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 1),
        DateTime(2027, 1, 2),
      };
      expect(StreakCalculator.calculateCurrentStreak(days, now: now), 4);
      expect(StreakCalculator.calculateLongestStreak(days), 4);
    });

    test('handles Feb 28 -> Feb 29 -> Mar 1 in leap year 2024', () {
      final now = DateTime(2024, 3, 1, 9, 0);
      final days = {
        DateTime(2024, 2, 28),
        DateTime(2024, 2, 29),
        DateTime(2024, 3, 1),
      };
      expect(StreakCalculator.calculateCurrentStreak(days, now: now), 3);
      expect(StreakCalculator.calculateLongestStreak(days), 3);
    });

    test('deduplicates activeDays with different times on same calendar day', () {
      final now = DateTime(2026, 12, 1, 20, 0);
      final days = {
        DateTime(2026, 11, 30, 8, 0),
        DateTime(2026, 11, 30, 22, 0),
        DateTime(2026, 12, 1, 7, 0),
      };
      expect(StreakCalculator.calculateCurrentStreak(days, now: now), 2);
      expect(StreakCalculator.calculateLongestStreak(days), 2);
    });
  });
}
