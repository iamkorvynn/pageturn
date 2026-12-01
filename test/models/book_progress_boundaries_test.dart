import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  Book make(int current, int total, {BookStatus status = BookStatus.reading}) =>
      Book(
        id: 1,
        title: 'Test',
        author: 'Author',
        totalPages: total,
        currentPage: current,
        status: status,
        createdAt: 1,
        updatedAt: 1,
      );

  group('Book progress boundaries', () {
    test('single-page book transitions cleanly from 0% to 100%', () {
      final unread = make(0, 1);
      expect(unread.progress, 0.0);
      expect(unread.progressPercent, 0);
      expect(unread.remainingPages, 1);

      final done = make(1, 1, status: BookStatus.finished);
      expect(done.progress, 1.0);
      expect(done.progressPercent, 100);
      expect(done.remainingPages, 0);
      expect(done.isFinished, isTrue);
    });

    test('rounds progressPercent to nearest integer', () {
      expect(make(1, 3).progressPercent, 33);
      expect(make(2, 3).progressPercent, 67);
      expect(make(1, 8).progressPercent, 13);
    });

    test('negative currentPage and negative totalPages clamp safely', () {
      final restored = Book.fromMap(<String, Object?>{
        'title': 'Bad Row',
        'author': 'Author',
        'total_pages': -10,
        'current_page': -5,
        'status': 'want_to_read',
        'created_at': 1,
        'updated_at': 1,
      });
      expect(restored.currentPage, 0);
      expect(restored.progress, 0.0);
      expect(restored.remainingPages, 0);
    });
  });
}
