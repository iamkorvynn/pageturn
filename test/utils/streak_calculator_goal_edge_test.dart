import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/utils/streak_calculator.dart';

void main() {
  ReadingSession sessionOn(DateTime localDay, int pages, {int hour = 12}) {
    final millis = DateTime(
      localDay.year,
      localDay.month,
      localDay.day,
      hour,
    ).toUtc().millisecondsSinceEpoch;
    return ReadingSession(
      bookId: 1,
      sessionDate: millis,
      pagesRead: pages,
      createdAt: millis,
    );
  }

  group('StreakCalculator goal and negative-page edge cases', () {
    test('sums multiple small sessions on same day to reach dailyGoal', () {
      final now = DateTime(2026, 12, 1, 21, 0);
      final info = StreakCalculator.compute(
        [
          sessionOn(DateTime(2026, 12, 1), 7, hour: 8),
          sessionOn(DateTime(2026, 12, 1), 8, hour: 13),
          sessionOn(DateTime(2026, 12, 1), 5, hour: 19),
        ],
        dailyGoal: 20,
        weeks: 1,
        now: now,
      );
      final todayCell = info.calendarDays.firstWhere((c) => c.isToday);
      expect(todayCell.pagesRead, 20);
      expect(todayCell.hasSession, isTrue);
      expect(todayCell.goalMet, isTrue);
    });

    test('ignores negative-page sessions in streak and calendar calculation', () {
      final now = DateTime(2026, 12, 1, 12, 0);
      final info = StreakCalculator.compute(
        [sessionOn(DateTime(2026, 12, 1), -10)],
        now: now,
      );
      expect(info.currentStreak, 0);
      expect(info.longestStreak, 0);
      expect(info.readToday, isFalse);
    });

    test('marks goalMet when dailyGoal is 1 and 1 page is logged', () {
      final now = DateTime(2026, 12, 1, 12, 0);
      final info = StreakCalculator.compute(
        [sessionOn(DateTime(2026, 12, 1), 1)],
        dailyGoal: 1,
        weeks: 1,
        now: now,
      );
      final todayCell = info.calendarDays.firstWhere((c) => c.isToday);
      expect(todayCell.goalMet, isTrue);
    });
  });
}
