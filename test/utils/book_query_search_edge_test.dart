import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/utils/book_query.dart';

void main() {
  final books = [
    const Book(
      id: 1,
      title: 'The Left Hand of Darkness',
      author: 'Ursula K. Le Guin',
      totalPages: 304,
      currentPage: 152,
      status: BookStatus.reading,
      createdAt: 10,
      updatedAt: 30,
    ),
    const Book(
      id: 2,
      title: 'Project Hail Mary',
      author: 'Andy Weir',
      totalPages: 496,
      currentPage: 496,
      status: BookStatus.finished,
      createdAt: 10,
      updatedAt: 20,
    ),
  ];

  group('BookQuery search edge cases', () {
    test('returns all books for empty or whitespace-only search query', () {
      expect(BookQuery.apply(books, searchQuery: ''), hasLength(2));
      expect(BookQuery.apply(books, searchQuery: '   \t  '), hasLength(2));
    });

    test('matches partial substrings in both title and author regardless of case', () {
      expect(
        BookQuery.apply(books, searchQuery: 'DARKNESS').map((b) => b.id),
        [1],
      );
      expect(
        BookQuery.apply(books, searchQuery: 'weir').map((b) => b.id),
        [2],
      );
    });

    test('does not mutate the input list when sorting', () {
      final originalOrder = books.map((b) => b.id).toList();
      BookQuery.apply(books, sortBy: BookSortOption.title);
      expect(books.map((b) => b.id).toList(), originalOrder);
    });
  });
}
