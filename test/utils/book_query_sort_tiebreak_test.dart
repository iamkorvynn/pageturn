import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/utils/book_query.dart';

void main() {
  Book make({
    required int id,
    required String title,
    required int updatedAt,
    int currentPage = 0,
    int totalPages = 100,
  }) => Book(
    id: id,
    title: title,
    author: 'Author',
    totalPages: totalPages,
    currentPage: currentPage,
    status: BookStatus.reading,
    createdAt: 1,
    updatedAt: updatedAt,
  );

  group('BookQuery sort tie-breakers', () {
    test('recentlyUpdated breaks ties alphabetically by title', () {
      final list = [
        make(id: 1, title: 'Zebra', updatedAt: 500),
        make(id: 2, title: 'Alpha', updatedAt: 500),
      ];
      expect(
        BookQuery.apply(list, sortBy: BookSortOption.recentlyUpdated)
            .map((b) => b.title),
        ['Alpha', 'Zebra'],
      );
    });

    test('title breaks case-insensitive ties by updatedAt descending', () {
      final list = [
        make(id: 1, title: 'dune', updatedAt: 100),
        make(id: 2, title: 'Dune', updatedAt: 300),
      ];
      expect(
        BookQuery.apply(list, sortBy: BookSortOption.title).map((b) => b.id),
        [2, 1],
      );
    });

    test('progress breaks ties by updatedAt descending and handles 0-page books', () {
      final list = [
        make(id: 1, title: 'A', updatedAt: 100, currentPage: 50, totalPages: 100),
        make(id: 2, title: 'B', updatedAt: 300, currentPage: 100, totalPages: 200),
        make(id: 3, title: 'C', updatedAt: 400, currentPage: 0, totalPages: 0),
      ];
      expect(
        BookQuery.apply(list, sortBy: BookSortOption.progress).map((b) => b.id),
        [2, 1, 3],
      );
    });
  });
}
