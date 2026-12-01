import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/utils/date_utils_helper.dart';
import 'package:pageturn/utils/streak_calculator.dart';

void main() {
  ReadingSession sessionOn(DateTime localDay, int pages, {int hour = 12}) {
    final dt = DateTime(localDay.year, localDay.month, localDay.day, hour);
    final millis = dt.toUtc().millisecondsSinceEpoch;
    return ReadingSession(
      bookId: 1,
      sessionDate: millis,
      pagesRead: pages,
      createdAt: millis,
    );
  }

  group('StreakCalculator.calculateCurrentStreak', () {
    final now = DateTime(2026, 12, 1, 16, 0);

    test('returns 0 when activeDays is empty', () {
      expect(StreakCalculator.calculateCurrentStreak({}, now: now), 0);
    });

    test('counts consecutive days including today', () {
      final days = {
        DateTime(2026, 11, 29),
        DateTime(2026, 11, 30),
        DateTime(2026, 12, 1),
      };
      expect(StreakCalculator.calculateCurrentStreak(days, now: now), 3);
    });

    test('keeps streak alive when yesterday was read and today not yet', () {
      final days = {
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 29),
        DateTime(2026, 11, 30),
      };
      expect(StreakCalculator.calculateCurrentStreak(days, now: now), 3);
    });

    test('breaks streak when yesterday and today were both missed', () {
      final days = {
        DateTime(2026, 11, 27),
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 29),
      };
      expect(StreakCalculator.calculateCurrentStreak(days, now: now), 0);
    });

    test('stops counting at a gap in history', () {
      final days = {
        DateTime(2026, 11, 25),
        DateTime(2026, 11, 26),
        // gap on Nov 27
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 29),
        DateTime(2026, 11, 30),
        DateTime(2026, 12, 1),
      };
      expect(StreakCalculator.calculateCurrentStreak(days, now: now), 4);
    });
  });

  group('StreakCalculator.calculateLongestStreak', () {
    test('returns 0 for empty set and 1 for single day', () {
      expect(StreakCalculator.calculateLongestStreak({}), 0);
      expect(StreakCalculator.calculateLongestStreak({DateTime(2026, 12, 1)}), 1);
    });

    test('finds longest run across multiple separated streaks', () {
      final days = {
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 2),
        DateTime(2026, 10, 3),
        DateTime(2026, 10, 4),
        DateTime(2026, 10, 5), // 5-day run
        DateTime(2026, 11, 10),
        DateTime(2026, 11, 11),
        DateTime(2026, 11, 12), // 3-day run
      };
      expect(StreakCalculator.calculateLongestStreak(days), 5);
    });
  });

  group('StreakCalculator.buildCalendarDays', () {
    test('builds Monday-aligned grid marking read, missed, today, and future', () {
      // Dec 1, 2026 is a Tuesday.
      final now = DateTime(2026, 12, 1, 10, 0);
      final pagesByDay = <DateTime, int>{
        DateTime(2026, 11, 30): 15,
        DateTime(2026, 12, 1): 25,
      };
      final grid = StreakCalculator.buildCalendarDays(
        pagesByDay,
        weeks: 4,
        dailyGoal: 20,
        now: now,
      );

      expect(grid.length, 28);
      expect(grid.first.date.weekday, DateTime.monday);
      expect(grid.last.date.weekday, DateTime.sunday);
      expect(grid.last.date, DateTime(2026, 12, 6));

      final mon = grid.firstWhere((e) => e.date == DateTime(2026, 11, 30));
      expect(mon.hasSession, isTrue);
      expect(mon.goalMet, isFalse);
      expect(mon.isToday, isFalse);
      expect(mon.isFuture, isFalse);

      final tue = grid.firstWhere((e) => e.date == DateTime(2026, 12, 1));
      expect(tue.hasSession, isTrue);
      expect(tue.goalMet, isTrue);
      expect(tue.isToday, isTrue);
      expect(tue.isFuture, isFalse);

      final wed = grid.firstWhere((e) => e.date == DateTime(2026, 12, 2));
      expect(wed.isFuture, isTrue);
      expect(wed.hasSession, isFalse);

      final pastMissed = grid.firstWhere((e) => e.date == DateTime(2026, 11, 29));
      expect(pastMissed.isFuture, isFalse);
      expect(pastMissed.hasSession, isFalse);
    });
  });

  group('StreakCalculator.compute', () {
    test('aggregates multiple sessions on same day and computes streaks', () {
      final now = DateTime(2026, 12, 1, 18, 0);
      final sessions = [
        sessionOn(DateTime(2026, 11, 29), 10),
        sessionOn(DateTime(2026, 11, 30), 8),
        sessionOn(DateTime(2026, 12, 1), 12, hour: 9),
        sessionOn(DateTime(2026, 12, 1), 10, hour: 17),
      ];
      final info = StreakCalculator.compute(
        sessions,
        dailyGoal: 20,
        weeks: 5,
        now: now,
      );

      expect(info.currentStreak, 3);
      expect(info.longestStreak, 3);
      expect(info.readToday, isTrue);
      expect(info.calendarDays.length, 35);

      final todayCell = info.calendarDays.firstWhere(
        (c) => c.date == DateUtilsHelper.startOfLocalDay(now),
      );
      expect(todayCell.pagesRead, 22);
      expect(todayCell.goalMet, isTrue);
    });

    test('ignores zero-page sessions when computing streaks', () {
      final now = DateTime(2026, 12, 1, 12, 0);
      final info = StreakCalculator.compute(
        [sessionOn(DateTime(2026, 12, 1), 0)],
        now: now,
      );
      expect(info.currentStreak, 0);
      expect(info.longestStreak, 0);
      expect(info.readToday, isFalse);
    });
  });
}
