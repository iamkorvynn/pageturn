import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/utils/stats_calculator.dart';

void main() {
  Book book(int id, String author) => Book(
    id: id,
    title: 'Book $id',
    author: author,
    totalPages: 200,
    status: BookStatus.reading,
    createdAt: 100,
    updatedAt: 100,
  );

  ReadingSession session(int bookId, int pages) => ReadingSession(
    bookId: bookId,
    sessionDate: 1000,
    pagesRead: pages,
    createdAt: 1000,
  );

  group('StatsCalculator.mostReadAuthor edge cases', () {
    test('ignores orphaned sessions whose book is no longer present', () {
      final result = StatsCalculator.mostReadAuthor(
        [book(1, 'Author A')],
        [session(99, 500), session(1, 30)],
      );
      expect(result.author, 'Author A');
      expect(result.pages, 30);
    });

    test('skips blank authors and zero/negative-page sessions', () {
      final result = StatsCalculator.mostReadAuthor(
        [book(1, '   '), book(2, 'Author B')],
        [session(1, 100), session(2, 0), session(2, -5)],
      );
      expect(result.author, isNull);
      expect(result.pages, 0);
    });

    test('breaks ties case-insensitively alphabetically', () {
      final result = StatsCalculator.mostReadAuthor(
        [book(1, 'zeta Author'), book(2, 'Alpha Author')],
        [session(1, 50), session(2, 50)],
      );
      expect(result.author, 'Alpha Author');
      expect(result.pages, 50);
    });
  });
}
