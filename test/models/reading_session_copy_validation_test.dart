import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_session.dart';

void main() {
  group('ReadingSession edge cases', () {
    test('handles zero and large page counts without throwing', () {
      const zero = ReadingSession(
        id: 1,
        bookId: 2,
        sessionDate: 0,
        pagesRead: 0,
        createdAt: 0,
      );
      const large = ReadingSession(
        id: 2,
        bookId: 2,
        sessionDate: 1796100000000,
        pagesRead: 50000,
        note: 'Marathon read',
        createdAt: 1796100000000,
      );
      expect(zero.pagesRead, 0);
      expect(zero.toMap()['pages_read'], 0);
      expect(large.pagesRead, 50000);
      expect(ReadingSession.fromMap(large.toMap()), large);
    });

    test('fromMap converts partial/empty maps safely', () {
      final restored = ReadingSession.fromMap(const <String, Object?>{});
      expect(restored.id, isNull);
      expect(restored.bookId, 0);
      expect(restored.sessionDate, 0);
      expect(restored.pagesRead, 0);
      expect(restored.note, isNull);
      expect(restored.createdAt, 0);
    });

    test('copyWith preserves existing values when arguments are omitted', () {
      const original = ReadingSession(
        id: 10,
        bookId: 3,
        sessionDate: 5000,
        pagesRead: 32,
        note: 'Chapter 4',
        createdAt: 6000,
      );
      final copied = original.copyWith();
      expect(copied, original);
      expect(copied.hashCode, original.hashCode);
    });
  });
}
