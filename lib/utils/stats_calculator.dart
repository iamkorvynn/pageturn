import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/models/reading_stats.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

/// Pure calculator for daily pages charts, goals, and library statistics.
class StatsCalculator {
  StatsCalculator._();

  /// Groups session pages by local calendar midnight.
  static Map<DateTime, int> groupPagesByLocalDay(
    List<ReadingSession> sessions,
  ) {
    final result = <DateTime, int>{};
    for (final session in sessions) {
      if (session.pagesRead <= 0) continue;
      final day = DateUtilsHelper.startOfLocalDayFromUtcMillis(
        session.sessionDate,
      );
      result[day] = (result[day] ?? 0) + session.pagesRead;
    }
    return result;
  }

  /// Builds a contiguous [days]-length ascending series ending on [now]'s
  /// local calendar day.
  static List<DailyPagesEntry> buildDailySeries(
    Map<DateTime, int> pagesByDay, {
    required int days,
    required int dailyGoal,
    DateTime? now,
  }) {
    final localDays = DateUtilsHelper.recentLocalDays(days, now: now);
    return localDays.map((day) {
      final pages = pagesByDay[day] ?? 0;
      return DailyPagesEntry(
        date: day,
        pagesRead: pages,
        goalMet: pages >= dailyGoal && pages > 0,
      );
    }).toList();
  }

  /// Computes average pages read per day over the last 30 local calendar days
  /// (inclusive of today).
  static double averagePagesLast30Days(
    Map<DateTime, int> pagesByDay, {
    DateTime? now,
  }) {
    final window = DateUtilsHelper.recentLocalDays(30, now: now);
    var total = 0;
    for (final day in window) {
      total += pagesByDay[day] ?? 0;
    }
    return total / 30.0;
  }

  /// Computes average calendar days to finish across finished books.
  ///
  /// Uses each finished book's `startedAt` when present, falling back to its
  /// earliest logged session date or `createdAt`. Returns null when no finished
  /// books exist.
  static double? averageDaysToFinish(
    List<Book> books,
    List<ReadingSession> sessions,
  ) {
    final earliestSessionByBook = <int, int>{};
    for (final s in sessions) {
      final existing = earliestSessionByBook[s.bookId];
      if (existing == null || s.sessionDate < existing) {
        earliestSessionByBook[s.bookId] = s.sessionDate;
      }
    }

    var totalDays = 0;
    var count = 0;
    for (final book in books) {
      if (book.status != BookStatus.finished || book.finishedAt == null) {
        continue;
      }
      final startMillis =
          book.startedAt ??
          (book.id != null ? earliestSessionByBook[book.id!] : null) ??
          book.createdAt;
      final startDay = DateUtilsHelper.startOfLocalDayFromUtcMillis(startMillis);
      final finishDay = DateUtilsHelper.startOfLocalDayFromUtcMillis(
        book.finishedAt!,
      );
      final days = DateUtilsHelper.calendarDayDifference(startDay, finishDay);
      totalDays += days < 0 ? 0 : days;
      count++;
    }

    if (count == 0) return null;
    return totalDays / count;
  }

  /// Finds the author with the highest total pages read from logged sessions.
  ///
  /// Ties break alphabetically by author name. Returns `(null, 0)` if no pages
  /// have been logged for existing books.
  static ({String? author, int pages}) mostReadAuthor(
    List<Book> books,
    List<ReadingSession> sessions,
  ) {
    final booksById = <int, Book>{
      for (final book in books)
        if (book.id != null) book.id!: book,
    };
    final pagesByAuthor = <String, int>{};
    for (final session in sessions) {
      if (session.pagesRead <= 0) continue;
      final book = booksById[session.bookId];
      if (book == null) continue;
      final author = book.author.trim();
      if (author.isEmpty) continue;
      pagesByAuthor[author] = (pagesByAuthor[author] ?? 0) + session.pagesRead;
    }

    if (pagesByAuthor.isEmpty) {
      return (author: null, pages: 0);
    }

    String? bestAuthor;
    var bestPages = -1;
    for (final entry in pagesByAuthor.entries) {
      if (entry.value > bestPages ||
          (entry.value == bestPages &&
              bestAuthor != null &&
              entry.key.toLowerCase().compareTo(bestAuthor.toLowerCase()) < 0)) {
        bestAuthor = entry.key;
        bestPages = entry.value;
      }
    }
    return (author: bestAuthor, pages: bestPages < 0 ? 0 : bestPages);
  }

  /// Computes complete [ReadingStats] from books, sessions, and daily goal.
  static ReadingStats compute({
    required List<Book> books,
    required List<ReadingSession> sessions,
    required int dailyPageGoal,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final today = DateUtilsHelper.startOfLocalDay(referenceNow);
    final goal = dailyPageGoal < 1 ? 1 : dailyPageGoal;

    final pagesByDay = groupPagesByLocalDay(sessions);
    var totalPagesRead = 0;
    for (final session in sessions) {
      if (session.pagesRead > 0) {
        totalPagesRead += session.pagesRead;
      }
    }

    final booksFinished = books
        .where((b) => b.status == BookStatus.finished)
        .length;
    final booksCurrentlyReading = books
        .where((b) => b.status == BookStatus.reading)
        .length;
    final pagesToday = pagesByDay[today] ?? 0;
    final topAuthor = mostReadAuthor(books, sessions);

    return ReadingStats(
      totalPagesRead: totalPagesRead,
      booksFinished: booksFinished,
      booksCurrentlyReading: booksCurrentlyReading,
      averagePagesLast30Days: averagePagesLast30Days(
        pagesByDay,
        now: referenceNow,
      ),
      averageDaysToFinish: averageDaysToFinish(books, sessions),
      mostReadAuthor: topAuthor.author,
      mostReadAuthorPages: topAuthor.pages,
      pagesToday: pagesToday,
      dailyGoal: goal,
      goalReachedToday: pagesToday >= goal,
      dailySeries7: buildDailySeries(
        pagesByDay,
        days: 7,
        dailyGoal: goal,
        now: referenceNow,
      ),
      dailySeries30: buildDailySeries(
        pagesByDay,
        days: 30,
        dailyGoal: goal,
        now: referenceNow,
      ),
    );
  }
}
