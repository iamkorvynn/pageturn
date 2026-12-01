import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/streak_info.dart';

void main() {
  group('StreakInfo and CalendarDayEntry', () {
    test('StreakInfo.empty has zero streaks and empty calendar', () {
      expect(StreakInfo.empty.currentStreak, 0);
      expect(StreakInfo.empty.longestStreak, 0);
      expect(StreakInfo.empty.readToday, isFalse);
      expect(StreakInfo.empty.calendarDays, isEmpty);
    });

    test('CalendarDayEntry stores all flags accurately', () {
      final entry = CalendarDayEntry(
        date: DateTime(2026, 12, 1),
        pagesRead: 25,
        hasSession: true,
        goalMet: true,
        isToday: true,
        isFuture: false,
      );
      expect(entry.date, DateTime(2026, 12, 1));
      expect(entry.pagesRead, 25);
      expect(entry.hasSession, isTrue);
      expect(entry.goalMet, isTrue);
      expect(entry.isToday, isTrue);
      expect(entry.isFuture, isFalse);
    });
  });
}
