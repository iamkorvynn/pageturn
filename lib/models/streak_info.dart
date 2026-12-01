/// Single local calendar day cell in the streak calendar view.
class CalendarDayEntry {
  const CalendarDayEntry({
    required this.date,
    required this.pagesRead,
    required this.hasSession,
    required this.goalMet,
    required this.isToday,
    required this.isFuture,
  });

  /// Local calendar midnight for this day.
  final DateTime date;

  /// Total pages logged on this local calendar day.
  final int pagesRead;

  /// Whether at least one session (> 0 pages) was logged on this day.
  final bool hasSession;

  /// Whether [pagesRead] met or exceeded the configured daily goal.
  final bool goalMet;

  /// Whether this cell represents the current local calendar day.
  final bool isToday;

  /// Whether this cell lies after today (trailing days of the current week).
  final bool isFuture;
}

/// Aggregated streak metrics and multi-week calendar state.
class StreakInfo {
  const StreakInfo({
    required this.currentStreak,
    required this.longestStreak,
    required this.readToday,
    required this.calendarDays,
  });

  static const StreakInfo empty = StreakInfo(
    currentStreak: 0,
    longestStreak: 0,
    readToday: false,
    calendarDays: <CalendarDayEntry>[],
  );

  /// Consecutive days ending today (or yesterday if today is not yet logged).
  final int currentStreak;

  /// Maximum consecutive reading days across all recorded history.
  final int longestStreak;

  /// Whether at least one session (> 0 pages) is logged for today.
  final bool readToday;

  /// Ordered list of days for the calendar grid (Monday-aligned weeks).
  final List<CalendarDayEntry> calendarDays;
}
