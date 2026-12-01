import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/utils/stats_calculator.dart';

void main() {
  int utc(DateTime dt) => dt.toUtc().millisecondsSinceEpoch;

  group('StatsCalculator.averageDaysToFinish edge cases', () {
    test('returns 0.0 when a book is started and finished on the same day', () {
      final books = [
        Book(
          id: 1,
          title: 'Novella',
          author: 'Author',
          totalPages: 90,
          currentPage: 90,
          status: BookStatus.finished,
          createdAt: utc(DateTime(2026, 12, 1, 8)),
          updatedAt: utc(DateTime(2026, 12, 1, 20)),
          startedAt: utc(DateTime(2026, 12, 1, 9)),
          finishedAt: utc(DateTime(2026, 12, 1, 20)),
        ),
      ];
      expect(StatsCalculator.averageDaysToFinish(books, const []), 0.0);
    });

    test('falls back to createdAt when startedAt and sessions are absent', () {
      final books = [
        Book(
          id: 1,
          title: 'Quick Read',
          author: 'Author',
          totalPages: 120,
          currentPage: 120,
          status: BookStatus.finished,
          createdAt: utc(DateTime(2026, 11, 20, 10)),
          updatedAt: utc(DateTime(2026, 11, 25, 10)),
          finishedAt: utc(DateTime(2026, 11, 25, 10)),
        ),
      ];
      expect(StatsCalculator.averageDaysToFinish(books, const []), 5.0);
    });

    test('clamps negative duration to 0 and ignores non-finished books', () {
      final books = [
        Book(
          id: 1,
          title: 'Backdated Finish',
          author: 'Author',
          totalPages: 100,
          currentPage: 100,
          status: BookStatus.finished,
          createdAt: utc(DateTime(2026, 12, 1, 10)),
          updatedAt: utc(DateTime(2026, 12, 1, 10)),
          startedAt: utc(DateTime(2026, 12, 5, 10)),
          finishedAt: utc(DateTime(2026, 12, 1, 10)),
        ),
        Book(
          id: 2,
          title: 'DNF Book',
          author: 'Author',
          totalPages: 400,
          currentPage: 80,
          status: BookStatus.didNotFinish,
          createdAt: utc(DateTime(2026, 11, 1)),
          updatedAt: utc(DateTime(2026, 11, 10)),
          finishedAt: utc(DateTime(2026, 11, 10)),
        ),
      ];
      expect(
        StatsCalculator.averageDaysToFinish(books, const <ReadingSession>[]),
        0.0,
      );
    });
  });
}
