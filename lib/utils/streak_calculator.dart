import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/models/streak_info.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

/// Pure calculator for reading streaks and the multi-week streak calendar.
class StreakCalculator {
  StreakCalculator._();

  /// Computes full [StreakInfo] from [sessions] using local calendar days.
  static StreakInfo compute(
    List<ReadingSession> sessions, {
    int dailyGoal = 20,
    int weeks = 5,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final today = DateUtilsHelper.startOfLocalDay(referenceNow);

    final pagesByDay = <DateTime, int>{};
    for (final session in sessions) {
      if (session.pagesRead <= 0) continue;
      final day = DateUtilsHelper.startOfLocalDayFromUtcMillis(
        session.sessionDate,
      );
      pagesByDay[day] = (pagesByDay[day] ?? 0) + session.pagesRead;
    }

    final activeDays = pagesByDay.keys.toSet();
    final readToday = activeDays.contains(today);
    final currentStreak = calculateCurrentStreak(activeDays, now: referenceNow);
    final longestStreak = calculateLongestStreak(activeDays);
    final calendarDays = buildCalendarDays(
      pagesByDay,
      weeks: weeks,
      dailyGoal: dailyGoal,
      now: referenceNow,
    );

    return StreakInfo(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      readToday: readToday,
      calendarDays: calendarDays,
    );
  }

  /// Counts consecutive active local days ending at today (or yesterday if
  /// today has not been logged yet). A missed day prior to yesterday yields 0.
  static int calculateCurrentStreak(
    Set<DateTime> activeDays, {
    DateTime? now,
  }) {
    if (activeDays.isEmpty) return 0;
    final normalized = activeDays.map(DateUtilsHelper.startOfLocalDay).toSet();
    final today = DateUtilsHelper.startOfLocalDay(now ?? DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    DateTime cursor;
    if (normalized.contains(today)) {
      cursor = today;
    } else if (normalized.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    var count = 0;
    while (normalized.contains(cursor)) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  /// Finds the longest consecutive run of active local days in [activeDays].
  static int calculateLongestStreak(Set<DateTime> activeDays) {
    if (activeDays.isEmpty) return 0;
    final sorted = activeDays.map(DateUtilsHelper.startOfLocalDay).toSet().toList()
      ..sort();

    var longest = 1;
    var current = 1;
    for (var i = 1; i < sorted.length; i++) {
      final diff = DateUtilsHelper.calendarDayDifference(
        sorted[i - 1],
        sorted[i],
      );
      if (diff == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }
    return longest;
  }

  /// Builds a Monday-to-Sunday aligned list of [weeks * 7] calendar entries
  /// ending with the week that contains [now].
  static List<CalendarDayEntry> buildCalendarDays(
    Map<DateTime, int> pagesByDay, {
    int weeks = 5,
    int dailyGoal = 20,
    DateTime? now,
  }) {
    if (weeks <= 0) return const <CalendarDayEntry>[];
    final today = DateUtilsHelper.startOfLocalDay(now ?? DateTime.now());
    final startOfCurrentWeek = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - DateTime.monday),
    );
    final gridStart = DateTime(
      startOfCurrentWeek.year,
      startOfCurrentWeek.month,
      startOfCurrentWeek.day - ((weeks - 1) * 7),
    );

    final totalCells = weeks * 7;
    return List<CalendarDayEntry>.generate(totalCells, (index) {
      final day = DateTime(gridStart.year, gridStart.month, gridStart.day + index);
      final pages = pagesByDay[day] ?? 0;
      final isFuture = DateUtilsHelper.calendarDayDifference(today, day) > 0;
      final hasSession = !isFuture && pages > 0;
      return CalendarDayEntry(
        date: day,
        pagesRead: isFuture ? 0 : pages,
        hasSession: hasSession,
        goalMet: hasSession && pages >= dailyGoal,
        isToday: day == today,
        isFuture: isFuture,
      );
    });
  }
}
