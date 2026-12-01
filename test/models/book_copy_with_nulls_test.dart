import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  Book sampleBook() => const Book(
    id: 7,
    title: 'Piranesi',
    author: 'Susanna Clarke',
    totalPages: 245,
    currentPage: 120,
    status: BookStatus.reading,
    coverColor: 0xFF2D4A5E,
    rating: 5,
    notes: 'Labyrinthine house.',
    createdAt: 1000,
    updatedAt: 2000,
    startedAt: 1500,
    finishedAt: 1900,
  );

  group('Book.copyWith nullable fields', () {
    test('clears nullable metadata fields when explicitly set to null', () {
      final cleared = sampleBook().copyWith(
        id: null,
        coverColor: null,
        rating: null,
        notes: null,
        startedAt: null,
        finishedAt: null,
      );

      expect(cleared.id, isNull);
      expect(cleared.coverColor, isNull);
      expect(cleared.rating, isNull);
      expect(cleared.notes, isNull);
      expect(cleared.startedAt, isNull);
      expect(cleared.finishedAt, isNull);
      expect(cleared.title, 'Piranesi');
      expect(cleared.author, 'Susanna Clarke');
      expect(cleared.totalPages, 245);
      expect(cleared.currentPage, 120);
    });

    test('preserves nullable fields when omitted from copyWith', () {
      final updated = sampleBook().copyWith(title: 'Piranesi (HC)');
      expect(updated.id, 7);
      expect(updated.coverColor, 0xFF2D4A5E);
      expect(updated.rating, 5);
      expect(updated.notes, 'Labyrinthine house.');
      expect(updated.startedAt, 1500);
      expect(updated.finishedAt, 1900);
    });

    test('clamps currentPage when totalPages shrinks below currentPage', () {
      final shrunk = sampleBook().copyWith(totalPages: 80);
      expect(shrunk.totalPages, 80);
      expect(shrunk.currentPage, 80);
      expect(shrunk.remainingPages, 0);
    });

    test('guards negative totalPages in copyWith and toMap', () {
      final neg = sampleBook().copyWith(totalPages: -5);
      expect(neg.currentPage, 0);
      expect(neg.remainingPages, 0);
      expect(neg.toMap()['current_page'], 0);
    });
  });
}
