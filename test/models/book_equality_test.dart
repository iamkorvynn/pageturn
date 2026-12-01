import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  Book base() => const Book(
    id: 1,
    title: 'Dune',
    author: 'Frank Herbert',
    totalPages: 412,
    currentPage: 100,
    status: BookStatus.reading,
    coverColor: 0xFF8C3B2B,
    rating: 5,
    notes: 'Great',
    createdAt: 1000,
    updatedAt: 2000,
    startedAt: 1500,
    finishedAt: null,
  );

  group('Book equality and hashCode', () {
    test('equal instances have equal hashCode', () {
      expect(base(), base());
      expect(base().hashCode, base().hashCode);
    });

    test('differs when title, author, pages, or status differ', () {
      expect(base(), isNot(base().copyWith(title: 'Dune Messiah')));
      expect(base(), isNot(base().copyWith(author: 'Other')));
      expect(base(), isNot(base().copyWith(totalPages: 500)));
      expect(base(), isNot(base().copyWith(currentPage: 50)));
      expect(base(), isNot(base().copyWith(status: BookStatus.finished)));
    });

    test('differs when optional metadata or timestamps differ', () {
      expect(base(), isNot(base().copyWith(id: 2)));
      expect(base(), isNot(base().copyWith(coverColor: null)));
      expect(base(), isNot(base().copyWith(rating: 3)));
      expect(base(), isNot(base().copyWith(notes: 'Changed')));
      expect(base(), isNot(base().copyWith(updatedAt: 3000)));
      expect(base(), isNot(base().copyWith(startedAt: 1600)));
      expect(base(), isNot(base().copyWith(finishedAt: 4000)));
    });
  });
}
