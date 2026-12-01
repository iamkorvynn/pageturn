import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  group('Book serialization edge cases', () {
    test('preserves unicode titles, authors, and multiline notes', () {
      const book = Book(
        id: 42,
        title: 'Café au Lait — 珈琲',
        author: 'José Saramago',
        totalPages: 320,
        notes: 'Line 1\nLine 2\n— Quote',
        createdAt: 100,
        updatedAt: 200,
      );
      final roundTrip = Book.fromMap(book.toMap());
      expect(roundTrip, book);
    });

    test('fromMap handles missing optional columns gracefully', () {
      final restored = Book.fromMap(<String, Object?>{
        'id': 9,
        'title': 'Minimal',
        'author': 'Writer',
        'total_pages': 120,
        'status': 'did_not_finish',
      });
      expect(restored.id, 9);
      expect(restored.currentPage, 0);
      expect(restored.status, BookStatus.didNotFinish);
      expect(restored.coverColor, isNull);
      expect(restored.rating, isNull);
      expect(restored.notes, isNull);
      expect(restored.startedAt, isNull);
      expect(restored.finishedAt, isNull);
    });

    test('copyWith preserves unmodified fields when arguments omitted', () {
      const book = Book(
        id: 5,
        title: 'Original',
        author: 'Author',
        totalPages: 250,
        currentPage: 75,
        status: BookStatus.reading,
        coverColor: 0xFF3E5C46,
        rating: 4,
        notes: 'Notes',
        createdAt: 10,
        updatedAt: 20,
        startedAt: 15,
      );
      final updated = book.copyWith(updatedAt: 99);
      expect(updated.title, 'Original');
      expect(updated.coverColor, 0xFF3E5C46);
      expect(updated.rating, 4);
      expect(updated.notes, 'Notes');
      expect(updated.startedAt, 15);
      expect(updated.updatedAt, 99);
    });
  });
}
