/// Pages read on a single local calendar day.
class DailyPagesEntry {
  const DailyPagesEntry({
    required this.date,
    required this.pagesRead,
    required this.goalMet,
  });

  final DateTime date;
  final int pagesRead;
  final bool goalMet;
}

/// Complete computed reading statistics from local library and session data.
class ReadingStats {
  const ReadingStats({
    required this.totalPagesRead,
    required this.booksFinished,
    required this.booksCurrentlyReading,
    required this.averagePagesLast30Days,
    required this.averageDaysToFinish,
    required this.mostReadAuthor,
    required this.mostReadAuthorPages,
    required this.pagesToday,
    required this.dailyGoal,
    required this.goalReachedToday,
    required this.dailySeries7,
    required this.dailySeries30,
  });

  static const ReadingStats empty = ReadingStats(
    totalPagesRead: 0,
    booksFinished: 0,
    booksCurrentlyReading: 0,
    averagePagesLast30Days: 0,
    averageDaysToFinish: null,
    mostReadAuthor: null,
    mostReadAuthorPages: 0,
    pagesToday: 0,
    dailyGoal: 20,
    goalReachedToday: false,
    dailySeries7: <DailyPagesEntry>[],
    dailySeries30: <DailyPagesEntry>[],
  );

  final int totalPagesRead;
  final int booksFinished;
  final int booksCurrentlyReading;
  final double averagePagesLast30Days;
  final double? averageDaysToFinish;
  final String? mostReadAuthor;
  final int mostReadAuthorPages;
  final int pagesToday;
  final int dailyGoal;
  final bool goalReachedToday;
  final List<DailyPagesEntry> dailySeries7;
  final List<DailyPagesEntry> dailySeries30;
}
