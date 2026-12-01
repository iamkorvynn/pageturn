import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator.buildCalendarDays alignment', () {
    test('returns empty list for non-positive weeks', () {
      expect(StreakCalculator.buildCalendarDays(const {}, weeks: 0), isEmpty);
      expect(StreakCalculator.buildCalendarDays(const {}, weeks: -2), isEmpty);
    });

    test('aligns Monday-to-Sunday when now is Monday and when now is Sunday', () {
      // Nov 30, 2026 is Monday; Dec 6, 2026 is Sunday.
      final monday = DateTime(2026, 11, 30, 10, 0);
      final monGrid = StreakCalculator.buildCalendarDays(
        {DateTime(2026, 11, 30): 25},
        weeks: 1,
        now: monday,
      );
      expect(monGrid.length, 7);
      expect(monGrid.first.date, DateTime(2026, 11, 30));
      expect(monGrid.first.isToday, isTrue);
      expect(monGrid.skip(1).every((c) => c.isFuture), isTrue);

      final sunday = DateTime(2026, 12, 6, 21, 0);
      final sunGrid = StreakCalculator.buildCalendarDays(
        {DateTime(2026, 12, 6): 30},
        weeks: 1,
        now: sunday,
      );
      expect(sunGrid.length, 7);
      expect(sunGrid.first.date, DateTime(2026, 11, 30));
      expect(sunGrid.last.date, DateTime(2026, 12, 6));
      expect(sunGrid.last.isToday, isTrue);
      expect(sunGrid.any((c) => c.isFuture), isFalse);
    });

    test('zeros out future pages even if map has future keys', () {
      final now = DateTime(2026, 12, 1, 10, 0);
      final grid = StreakCalculator.buildCalendarDays(
        {DateTime(2026, 12, 3): 99},
        weeks: 1,
        now: now,
      );
      final futureCell = grid.firstWhere((c) => c.date == DateTime(2026, 12, 3));
      expect(futureCell.isFuture, isTrue);
      expect(futureCell.pagesRead, 0);
      expect(futureCell.hasSession, isFalse);
      expect(futureCell.goalMet, isFalse);
    });
  });
}
