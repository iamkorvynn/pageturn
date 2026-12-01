import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book_status.dart';

void main() {
  group('BookStatus exhaustive checks', () {
    test('contains exactly 4 statuses in expected progression order', () {
      expect(BookStatus.values, [
        BookStatus.wantToRead,
        BookStatus.reading,
        BookStatus.finished,
        BookStatus.didNotFinish,
      ]);
    });

    test('every storageKey and label is unique and non-empty', () {
      final keys = BookStatus.values.map((s) => s.storageKey).toSet();
      final labels = BookStatus.values.map((s) => s.label).toSet();
      expect(keys.length, BookStatus.values.length);
      expect(labels.length, BookStatus.values.length);
      for (final s in BookStatus.values) {
        expect(s.storageKey.trim(), isNotEmpty);
        expect(s.label.trim(), isNotEmpty);
      }
    });
  });
}
