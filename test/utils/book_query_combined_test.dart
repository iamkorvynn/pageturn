import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/utils/book_query.dart';

void main() {
  Book make(int id, String title, String author, BookStatus status, int cur, int upd) =>
      Book(
        id: id,
        title: title,
        author: author,
        totalPages: 100,
        currentPage: cur,
        status: status,
        createdAt: 1,
        updatedAt: upd,
      );

  final library = [
    make(1, 'Dune', 'Frank Herbert', BookStatus.reading, 60, 100),
    make(2, 'Dune Messiah', 'Frank Herbert', BookStatus.reading, 20, 300),
    make(3, 'Children of Dune', 'Frank Herbert', BookStatus.wantToRead, 0, 400),
    make(4, 'God Emperor of Dune', 'Frank Herbert', BookStatus.finished, 100, 200),
  ];

  group('BookQuery combined filter and sort', () {
    test('combines searchQuery + statusFilter + progress sort', () {
      final result = BookQuery.apply(
        library,
        searchQuery: 'dune',
        statusFilter: BookStatus.reading,
        sortBy: BookSortOption.progress,
      );
      expect(result.map((b) => b.id), [1, 2]);
    });

    test('combines searchQuery + statusFilter + title sort', () {
      final result = BookQuery.apply(
        library,
        searchQuery: 'frank',
        statusFilter: BookStatus.reading,
        sortBy: BookSortOption.title,
      );
      expect(result.map((b) => b.id), [1, 2]);
    });

    test('BookSortOption exposes non-empty display labels', () {
      for (final option in BookSortOption.values) {
        expect(option.label.trim(), isNotEmpty);
      }
    });
  });
}
