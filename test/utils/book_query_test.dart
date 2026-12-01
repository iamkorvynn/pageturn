import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/utils/book_query.dart';

void main() {
  Book book({
    required int id,
    required String title,
    required String author,
    required int updatedAt,
    BookStatus status = BookStatus.reading,
    int totalPages = 100,
    int currentPage = 0,
  }) {
    return Book(
      id: id,
      title: title,
      author: author,
      totalPages: totalPages,
      currentPage: currentPage,
      status: status,
      createdAt: 100,
      updatedAt: updatedAt,
    );
  }

  final sample = [
    book(
      id: 1,
      title: 'Dune',
      author: 'Frank Herbert',
      updatedAt: 300,
      status: BookStatus.reading,
      currentPage: 50,
    ),
    book(
      id: 2,
      title: 'A Wizard of Earthsea',
      author: 'Ursula K. Le Guin',
      updatedAt: 500,
      status: BookStatus.finished,
      currentPage: 100,
    ),
    book(
      id: 3,
      title: 'Children of Time',
      author: 'Adrian Tchaikovsky',
      updatedAt: 200,
      status: BookStatus.wantToRead,
      currentPage: 0,
    ),
    book(
      id: 4,
      title: 'Hyperion',
      author: 'Dan Simmons',
      updatedAt: 400,
      status: BookStatus.didNotFinish,
      currentPage: 20,
    ),
  ];

  group('BookQuery', () {
    test('filters by title and author case-insensitively with trimming', () {
      expect(
        BookQuery.apply(sample, searchQuery: '  dune ').map((b) => b.id),
        [1],
      );
      expect(
        BookQuery.apply(sample, searchQuery: 'le guin').map((b) => b.id),
        [2],
      );
      expect(
        BookQuery.apply(sample, searchQuery: 'nonexistent'),
        isEmpty,
      );
    });

    test('filters by BookStatus', () {
      expect(
        BookQuery.apply(sample, statusFilter: BookStatus.finished)
            .map((b) => b.id),
        [2],
      );
      expect(
        BookQuery.apply(sample, statusFilter: BookStatus.didNotFinish)
            .map((b) => b.id),
        [4],
      );
    });

    test('sorts by recentlyUpdated, title, and progress', () {
      expect(
        BookQuery.apply(sample, sortBy: BookSortOption.recentlyUpdated)
            .map((b) => b.id),
        [2, 4, 1, 3],
      );
      expect(
        BookQuery.apply(sample, sortBy: BookSortOption.title).map((b) => b.id),
        [2, 3, 1, 4],
      );
      expect(
        BookQuery.apply(sample, sortBy: BookSortOption.progress)
            .map((b) => b.id),
        [2, 1, 4, 3],
      );
    });
  });
}
