import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

void main() {
  group('DateUtilsHelper.recentLocalDays', () {
    test('count=1 returns only today midnight', () {
      final now = DateTime(2026, 12, 1, 22, 15);
      final days = DateUtilsHelper.recentLocalDays(1, now: now);
      expect(days, <DateTime>[DateTime(2026, 12, 1)]);
    });

    test('crosses month and year boundaries cleanly for 30 days', () {
      final now = DateTime(2026, 1, 10, 12, 0);
      final days = DateUtilsHelper.recentLocalDays(30, now: now);
      expect(days.length, 30);
      expect(days.first, DateTime(2025, 12, 12));
      expect(days.last, DateTime(2026, 1, 10));
      for (var i = 1; i < days.length; i++) {
        expect(
          DateUtilsHelper.calendarDayDifference(days[i - 1], days[i]),
          1,
        );
      }
    });

    test('normalizes UTC now input to local day', () {
      final localNow = DateTime(2026, 12, 1, 12, 0);
      final utcNow = localNow.toUtc();
      final days = DateUtilsHelper.recentLocalDays(3, now: utcNow);
      expect(days.last, DateUtilsHelper.startOfLocalDay(utcNow));
    });
  });
}
