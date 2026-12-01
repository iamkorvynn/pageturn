import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/streak_info.dart';

void main() {
  group('StreakInfo and CalendarDayEntry edge cases', () {
    test('CalendarDayEntry tracks past missed, read, goalMet, today, and future states', () {
      final pastMissed = CalendarDayEntry(
        date: DateTime(2026, 11, 29),
        pagesRead: 0,
        hasSession: false,
        goalMet: false,
        isToday: false,
        isFuture: false,
      );
      final todayGoal = CalendarDayEntry(
        date: DateTime(2026, 12, 1),
        pagesRead: 30,
        hasSession: true,
        goalMet: true,
        isToday: true,
        isFuture: false,
      );
      final futureCell = CalendarDayEntry(
        date: DateTime(2026, 12, 2),
        pagesRead: 0,
        hasSession: false,
        goalMet: false,
        isToday: false,
        isFuture: true,
      );

      expect(pastMissed.hasSession, isFalse);
      expect(pastMissed.isFuture, isFalse);
      expect(todayGoal.isToday, isTrue);
      expect(todayGoal.goalMet, isTrue);
      expect(futureCell.isFuture, isTrue);
      expect(futureCell.pagesRead, 0);
    });

    test('StreakInfo preserves longestStreak >= currentStreak and calendarDays', () {
      final info = StreakInfo(
        currentStreak: 2,
        longestStreak: 12,
        readToday: true,
        calendarDays: [
          CalendarDayEntry(
            date: DateTime(2026, 12, 1),
            pagesRead: 20,
            hasSession: true,
            goalMet: true,
            isToday: true,
            isFuture: false,
          ),
        ],
      );
      expect(info.currentStreak, 2);
      expect(info.longestStreak, 12);
      expect(info.readToday, isTrue);
      expect(info.calendarDays, hasLength(1));
    });
  });
}
