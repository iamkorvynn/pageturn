import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  Book bookWithStatus(BookStatus status) => Book(
    id: 1,
    title: 'Book',
    author: 'Author',
    totalPages: 100,
    currentPage: 50,
    status: status,
    createdAt: 1,
    updatedAt: 1,
  );

  group('BookStatus transitions and parsing', () {
    test('Book.isFinished is true only for BookStatus.finished', () {
      expect(bookWithStatus(BookStatus.wantToRead).isFinished, isFalse);
      expect(bookWithStatus(BookStatus.reading).isFinished, isFalse);
      expect(bookWithStatus(BookStatus.didNotFinish).isFinished, isFalse);
      expect(bookWithStatus(BookStatus.finished).isFinished, isTrue);
    });

    test('fromStorageKey is exact-match and falls back to wantToRead', () {
      expect(BookStatus.fromStorageKey('want_to_read'), BookStatus.wantToRead);
      expect(BookStatus.fromStorageKey('reading'), BookStatus.reading);
      expect(BookStatus.fromStorageKey('finished'), BookStatus.finished);
      expect(
        BookStatus.fromStorageKey('did_not_finish'),
        BookStatus.didNotFinish,
      );
      expect(BookStatus.fromStorageKey(''), BookStatus.wantToRead);
      expect(BookStatus.fromStorageKey('READING'), BookStatus.wantToRead);
      expect(BookStatus.fromStorageKey('reading '), BookStatus.wantToRead);
    });

    test('display labels match expected UI strings', () {
      expect(
        BookStatus.values.map((s) => s.label).toList(),
        <String>['Want to Read', 'Reading', 'Finished', 'Did Not Finish'],
      );
    });
  });
}
