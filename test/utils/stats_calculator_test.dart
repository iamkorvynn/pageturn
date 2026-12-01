import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/utils/stats_calculator.dart';

void main() {
  int utcMillis(DateTime localDt) => localDt.toUtc().millisecondsSinceEpoch;

  Book makeBook({
    required int id,
    required String author,
    BookStatus status = BookStatus.reading,
    int totalPages = 300,
    int currentPage = 0,
    DateTime? startedAt,
    DateTime? finishedAt,
    DateTime? createdAt,
  }) {
    final created = createdAt ?? DateTime(2026, 11, 1, 10);
    return Book(
      id: id,
      title: 'Book $id',
      author: author,
      totalPages: totalPages,
      currentPage: currentPage,
      status: status,
      createdAt: utcMillis(created),
      updatedAt: utcMillis(created),
      startedAt: startedAt != null ? utcMillis(startedAt) : null,
      finishedAt: finishedAt != null ? utcMillis(finishedAt) : null,
    );
  }

  ReadingSession makeSession({
    required int bookId,
    required DateTime localDate,
    required int pages,
  }) {
    final millis = utcMillis(localDate);
    return ReadingSession(
      bookId: bookId,
      sessionDate: millis,
      pagesRead: pages,
      createdAt: millis,
    );
  }

  group('StatsCalculator', () {
    final now = DateTime(2026, 12, 1, 14, 0);

    test('computes empty stats when library and sessions are empty', () {
      final stats = StatsCalculator.compute(
        books: const [],
        sessions: const [],
        dailyPageGoal: 20,
        now: now,
      );
      expect(stats.totalPagesRead, 0);
      expect(stats.booksFinished, 0);
      expect(stats.booksCurrentlyReading, 0);
      expect(stats.averagePagesLast30Days, 0.0);
      expect(stats.averageDaysToFinish, isNull);
      expect(stats.mostReadAuthor, isNull);
      expect(stats.mostReadAuthorPages, 0);
      expect(stats.pagesToday, 0);
      expect(stats.goalReachedToday, isFalse);
      expect(stats.dailySeries7.length, 7);
      expect(stats.dailySeries30.length, 30);
    });

    test('aggregates daily series for 7 and 30 days and checks goal today', () {
      final sessions = [
        makeSession(bookId: 1, localDate: DateTime(2026, 12, 1, 9), pages: 12),
        makeSession(bookId: 1, localDate: DateTime(2026, 12, 1, 20), pages: 13),
        makeSession(bookId: 1, localDate: DateTime(2026, 11, 27, 12), pages: 15),
        makeSession(bookId: 1, localDate: DateTime(2026, 10, 15, 12), pages: 50),
      ];
      final map = StatsCalculator.groupPagesByLocalDay(sessions);
      final series7 = StatsCalculator.buildDailySeries(
        map,
        days: 7,
        dailyGoal: 20,
        now: now,
      );

      expect(series7.length, 7);
      expect(series7.last.date, DateTime(2026, 12, 1));
      expect(series7.last.pagesRead, 25);
      expect(series7.last.goalMet, isTrue);

      final nov27 = series7.firstWhere((e) => e.date == DateTime(2026, 11, 27));
      expect(nov27.pagesRead, 15);
      expect(nov27.goalMet, isFalse);

      // Last 30 days includes Nov 27 (15) + Dec 1 (25) = 40 -> 40 / 30
      expect(
        StatsCalculator.averagePagesLast30Days(map, now: now),
        closeTo(40 / 30, 0.0001),
      );
    });

    test('calculates averageDaysToFinish across finished books only', () {
      final books = [
        makeBook(
          id: 1,
          author: 'Author A',
          status: BookStatus.finished,
          startedAt: DateTime(2026, 11, 1, 10),
          finishedAt: DateTime(2026, 11, 11, 18), // 10 days
        ),
        makeBook(
          id: 2,
          author: 'Author B',
          status: BookStatus.finished,
          startedAt: null, // falls back to earliest session on Nov 20
          finishedAt: DateTime(2026, 11, 24, 9), // 4 days
        ),
        makeBook(
          id: 3,
          author: 'Author C',
          status: BookStatus.reading,
          startedAt: DateTime(2026, 11, 1),
        ),
      ];
      final sessions = [
        makeSession(bookId: 2, localDate: DateTime(2026, 11, 20, 12), pages: 30),
        makeSession(bookId: 2, localDate: DateTime(2026, 11, 24, 9), pages: 40),
      ];

      expect(
        StatsCalculator.averageDaysToFinish(books, sessions),
        closeTo(7.0, 0.0001),
      );
    });

    test('computes mostReadAuthor summing across multiple books and breaking ties', () {
      final books = [
        makeBook(id: 1, author: 'Ursula K. Le Guin'),
        makeBook(id: 2, author: 'Ursula K. Le Guin'),
        makeBook(id: 3, author: 'Brandon Sanderson'),
      ];
      final sessions = [
        makeSession(bookId: 1, localDate: DateTime(2026, 11, 28, 12), pages: 60),
        makeSession(bookId: 2, localDate: DateTime(2026, 11, 29, 12), pages: 80),
        makeSession(bookId: 3, localDate: DateTime(2026, 11, 30, 12), pages: 140),
      ];

      // Tie at 140 pages: 'Brandon Sanderson' comes before 'Ursula K. Le Guin'
      final tie = StatsCalculator.mostReadAuthor(books, sessions);
      expect(tie.author, 'Brandon Sanderson');
      expect(tie.pages, 140);

      // Add 10 more pages to Le Guin
      final moreSessions = [
        ...sessions,
        makeSession(bookId: 2, localDate: DateTime(2026, 12, 1, 12), pages: 10),
      ];
      final winner = StatsCalculator.mostReadAuthor(books, moreSessions);
      expect(winner.author, 'Ursula K. Le Guin');
      expect(winner.pages, 150);
    });

    test('compute combines counts, totals, averages, and goal status', () {
      final books = [
        makeBook(
          id: 1,
          author: 'Octavia Butler',
          status: BookStatus.finished,
          totalPages: 200,
          currentPage: 200,
          startedAt: DateTime(2026, 11, 20, 12),
          finishedAt: DateTime(2026, 11, 26, 12),
        ),
        makeBook(
          id: 2,
          author: 'Octavia Butler',
          status: BookStatus.reading,
          totalPages: 300,
          currentPage: 50,
        ),
        makeBook(
          id: 3,
          author: 'Ted Chiang',
          status: BookStatus.wantToRead,
        ),
      ];
      final sessions = [
        makeSession(bookId: 1, localDate: DateTime(2026, 11, 26, 12), pages: 200),
        makeSession(bookId: 2, localDate: DateTime(2026, 12, 1, 9), pages: 50),
      ];

      final stats = StatsCalculator.compute(
        books: books,
        sessions: sessions,
        dailyPageGoal: 30,
        now: now,
      );

      expect(stats.totalPagesRead, 250);
      expect(stats.booksFinished, 1);
      expect(stats.booksCurrentlyReading, 1);
      expect(stats.pagesToday, 50);
      expect(stats.goalReachedToday, isTrue);
      expect(stats.averageDaysToFinish, 6.0);
      expect(stats.mostReadAuthor, 'Octavia Butler');
      expect(stats.mostReadAuthorPages, 250);
    });
  });
}
