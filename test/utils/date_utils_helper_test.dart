import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

void main() {
  group('DateUtilsHelper', () {
    test('startOfLocalDay strips hours, minutes, and seconds', () {
      final dt = DateTime(2026, 12, 1, 18, 45, 30, 123);
      expect(DateUtilsHelper.startOfLocalDay(dt), DateTime(2026, 12, 1));
    });

    test('startOfLocalDayFromUtcMillis maps UTC millis to local calendar day', () {
      final localNoon = DateTime(2026, 12, 1, 12, 0);
      final millis = localNoon.toUtc().millisecondsSinceEpoch;
      expect(
        DateUtilsHelper.startOfLocalDayFromUtcMillis(millis),
        DateTime(2026, 12, 1),
      );
    });

    test('localDayKey and localDayKeyFromUtcMillis produce yyyy-MM-dd', () {
      final dt = DateTime(2026, 12, 1, 21, 15);
      final millis = dt.toUtc().millisecondsSinceEpoch;
      expect(DateUtilsHelper.localDayKey(dt), '2026-12-01');
      expect(DateUtilsHelper.localDayKeyFromUtcMillis(millis), '2026-12-01');
    });

    test('toUtcMillisForLocalDate round-trips to the same local date', () {
      final localDate = DateTime(2026, 11, 15);
      final millis = DateUtilsHelper.toUtcMillisForLocalDate(localDate);
      expect(
        DateUtilsHelper.startOfLocalDayFromUtcMillis(millis),
        DateTime(2026, 11, 15),
      );
    });

    test('recentLocalDays returns ascending days ending at now', () {
      final now = DateTime(2026, 12, 1, 15, 0);
      final days = DateUtilsHelper.recentLocalDays(7, now: now);
      expect(days.length, 7);
      expect(days.first, DateTime(2026, 11, 25));
      expect(days.last, DateTime(2026, 12, 1));
    });

    test('recentLocalDays returns empty list for non-positive count', () {
      expect(DateUtilsHelper.recentLocalDays(0), isEmpty);
      expect(DateUtilsHelper.recentLocalDays(-3), isEmpty);
    });

    test('calendarDayDifference computes signed day deltas across months', () {
      expect(
        DateUtilsHelper.calendarDayDifference(
          DateTime(2026, 11, 28, 23, 50),
          DateTime(2026, 12, 1, 0, 5),
        ),
        3,
      );
      expect(
        DateUtilsHelper.calendarDayDifference(
          DateTime(2026, 12, 5),
          DateTime(2026, 12, 1),
        ),
        -4,
      );
    });

    test('formatters format dates and times without throwing', () {
      final millis = DateUtilsHelper.toUtcMillisForLocalDate(
        DateTime(2026, 12, 1),
      );
      expect(DateUtilsHelper.formatShortDate(millis), contains('2026'));
      expect(
        DateUtilsHelper.formatMonthDay(DateTime(2026, 12, 1)),
        contains('Dec'),
      );
      expect(
        DateUtilsHelper.formatWeekdayShort(DateTime(2026, 12, 1)),
        isNotEmpty,
      );
      expect(DateUtilsHelper.formatTimeOfDay(20, 5), contains('05'));
    });
  });
}
