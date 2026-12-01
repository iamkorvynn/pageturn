import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  group('Book', () {
    Book makeBook({
      int? id = 1,
      int totalPages = 300,
      int currentPage = 150,
      BookStatus status = BookStatus.reading,
      int? coverColor = 0xFF8B4513,
      int? rating = 4,
      String? notes = 'Engaging prose',
      int? startedAt = 1000,
      int? finishedAt,
    }) {
      return Book(
        id: id,
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: totalPages,
        currentPage: currentPage,
        status: status,
        coverColor: coverColor,
        rating: rating,
        notes: notes,
        createdAt: 100,
        updatedAt: 200,
        startedAt: startedAt,
        finishedAt: finishedAt,
      );
    }

    test('computes progress, progressPercent, and remainingPages accurately', () {
      final half = makeBook(totalPages: 200, currentPage: 100);
      expect(half.progress, 0.5);
      expect(half.progressPercent, 50);
      expect(half.remainingPages, 100);
      expect(half.isFinished, isFalse);

      final zero = makeBook(totalPages: 250, currentPage: 0);
      expect(zero.progress, 0.0);
      expect(zero.progressPercent, 0);
      expect(zero.remainingPages, 250);

      final full = makeBook(
        totalPages: 250,
        currentPage: 250,
        status: BookStatus.finished,
      );
      expect(full.progress, 1.0);
      expect(full.progressPercent, 100);
      expect(full.remainingPages, 0);
      expect(full.isFinished, isTrue);
    });

    test('handles edge cases for zero totalPages and clamped currentPage', () {
      final zeroTotal = makeBook(totalPages: 0, currentPage: 0);
      expect(zeroTotal.progress, 0.0);
      expect(zeroTotal.progressPercent, 0);
      expect(zeroTotal.remainingPages, 0);

      final clamped = makeBook(totalPages: 120, currentPage: 150);
      expect(clamped.progress, 1.0);
      expect(clamped.remainingPages, 0);
    });

    test('toMap and fromMap round-trip all fields', () {
      final original = makeBook(finishedAt: 5000, status: BookStatus.finished);
      final map = original.toMap();
      final restored = Book.fromMap(map);
      expect(restored, original);
    });

    test('toMap omits null id for SQLite autoincrement insert', () {
      final book = makeBook(id: null);
      final map = book.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['title'], 'Dune');
    });

    test('fromMap clamps current_page above total_pages', () {
      final restored = Book.fromMap(<String, Object?>{
        'id': 3,
        'title': 'Short Book',
        'author': 'Author',
        'total_pages': 100,
        'current_page': 250,
        'status': 'reading',
        'created_at': 10,
        'updated_at': 20,
      });
      expect(restored.currentPage, 100);
    });

    test('copyWith allows clearing nullable fields and clamps currentPage', () {
      final book = makeBook(totalPages: 300, currentPage: 280);
      final updated = book.copyWith(
        totalPages: 200,
        coverColor: null,
        rating: null,
        notes: null,
        startedAt: null,
        finishedAt: null,
      );
      expect(updated.currentPage, 200);
      expect(updated.coverColor, isNull);
      expect(updated.rating, isNull);
      expect(updated.notes, isNull);
      expect(updated.startedAt, isNull);
      expect(updated.finishedAt, isNull);
    });
  });
}
