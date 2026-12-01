import 'package:intl/intl.dart';

/// Utilities for converting UTC epoch millis from SQLite to local calendar
/// days and formatting dates/times with `intl`.
class DateUtilsHelper {
  DateUtilsHelper._();

  static final DateFormat _dayKeyFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _shortDateFormat = DateFormat.yMMMd();
  static final DateFormat _monthDayFormat = DateFormat.MMMd();
  static final DateFormat _weekdayShortFormat = DateFormat.E();
  static final DateFormat _timeFormat = DateFormat.jm();

  /// Returns local midnight for [dt] (converting from UTC if needed).
  static DateTime startOfLocalDay(DateTime dt) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    return DateTime(local.year, local.month, local.day);
  }

  /// Converts UTC epoch milliseconds to local midnight [DateTime].
  static DateTime startOfLocalDayFromUtcMillis(int utcMillis) {
    final local = DateTime.fromMillisecondsSinceEpoch(utcMillis, isUtc: true)
        .toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Converts any [DateTime] to UTC epoch milliseconds.
  static int toUtcMillis(DateTime dt) => dt.toUtc().millisecondsSinceEpoch;

  /// Converts a local calendar date into UTC epoch millis anchored at local
  /// noon to avoid day shifts around midnight transitions.
  static int toUtcMillisForLocalDate(DateTime localDate) {
    final normalized = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
      12,
    );
    return normalized.toUtc().millisecondsSinceEpoch;
  }

  /// Returns a stable `yyyy-MM-dd` key in local time.
  static String localDayKey(DateTime dt) =>
      _dayKeyFormat.format(startOfLocalDay(dt));

  /// Returns a stable `yyyy-MM-dd` local key from UTC epoch milliseconds.
  static String localDayKeyFromUtcMillis(int utcMillis) =>
      _dayKeyFormat.format(startOfLocalDayFromUtcMillis(utcMillis));

  /// Returns [count] consecutive local calendar days ending on [now]'s day
  /// in ascending chronological order.
  static List<DateTime> recentLocalDays(int count, {DateTime? now}) {
    if (count <= 0) return const <DateTime>[];
    final today = startOfLocalDay(now ?? DateTime.now());
    return List<DateTime>.generate(count, (index) {
      final offset = count - 1 - index;
      return DateTime(today.year, today.month, today.day - offset);
    });
  }

  /// Computes whole calendar days between [from] and [to] in local calendar
  /// coordinates, immune to Daylight Saving Time 23/25-hour days.
  static int calendarDayDifference(DateTime from, DateTime to) {
    final a = startOfLocalDay(from);
    final b = startOfLocalDay(to);
    final utcA = DateTime.utc(a.year, a.month, a.day);
    final utcB = DateTime.utc(b.year, b.month, b.day);
    return utcB.difference(utcA).inDays;
  }

  /// Formats UTC epoch milliseconds as a concise local date (e.g. `Dec 1, 2026`).
  static String formatShortDate(int utcMillis) {
    final local = DateTime.fromMillisecondsSinceEpoch(utcMillis, isUtc: true)
        .toLocal();
    return _shortDateFormat.format(local);
  }

  /// Formats a local date as month and day (e.g. `Dec 1`).
  static String formatMonthDay(DateTime date) =>
      _monthDayFormat.format(startOfLocalDay(date));

  /// Formats a local date as an abbreviated weekday (e.g. `Tue`).
  static String formatWeekdayShort(DateTime date) =>
      _weekdayShortFormat.format(startOfLocalDay(date));

  /// Formats a 24-hour [hour] and [minute] into localized clock text.
  static String formatTimeOfDay(int hour, int minute) {
    final clampedHour = hour.clamp(0, 23);
    final clampedMinute = minute.clamp(0, 59);
    return _timeFormat.format(DateTime(2026, 1, 1, clampedHour, clampedMinute));
  }
}
