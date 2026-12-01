import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  group('BookStatus', () {
    test('has expected display labels', () {
      expect(BookStatus.wantToRead.label, 'Want to Read');
      expect(BookStatus.reading.label, 'Reading');
      expect(BookStatus.finished.label, 'Finished');
      expect(BookStatus.didNotFinish.label, 'Did Not Finish');
    });

    test('has expected storage keys', () {
      expect(BookStatus.wantToRead.storageKey, 'want_to_read');
      expect(BookStatus.reading.storageKey, 'reading');
      expect(BookStatus.finished.storageKey, 'finished');
      expect(BookStatus.didNotFinish.storageKey, 'did_not_finish');
    });

    test('fromStorageKey round-trips every status', () {
      for (final status in BookStatus.values) {
        expect(BookStatus.fromStorageKey(status.storageKey), status);
      }
    });

    test('fromStorageKey defaults to wantToRead for null or unknown values', () {
      expect(BookStatus.fromStorageKey(null), BookStatus.wantToRead);
      expect(BookStatus.fromStorageKey(''), BookStatus.wantToRead);
      expect(BookStatus.fromStorageKey('archived'), BookStatus.wantToRead);
    });
  });
}
