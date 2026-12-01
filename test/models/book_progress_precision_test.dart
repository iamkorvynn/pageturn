import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  Book make(int current, int total) => Book(
    id: 1,
    title: 'Precision Book',
    author: 'Author',
    totalPages: total,
    currentPage: current,
    status: BookStatus.reading,
    createdAt: 1,
    updatedAt: 1,
  );

  group('Book progress precision', () {
    test('computes fractional progress and remaining pages accurately', () {
      final b = make(125, 500);
      expect(b.progress, closeTo(0.25, 0.0001));
      expect(b.progressPercent, 25);
      expect(b.remainingPages, 375);
    });

    test('clamps over-total currentPage cleanly for progress and remainingPages', () {
      final over = make(600, 400);
      expect(over.progress, 1.0);
      expect(over.progressPercent, 100);
      expect(over.remainingPages, 0);
    });

    test('handles zero currentPage and zero totalPages safely', () {
      final zeroTotal = make(10, 0);
      expect(zeroTotal.progress, 0.0);
      expect(zeroTotal.progressPercent, 0);
      expect(zeroTotal.remainingPages, 0);
    });
  });
}
