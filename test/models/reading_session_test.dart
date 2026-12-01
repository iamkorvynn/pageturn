import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_session.dart';

void main() {
  group('ReadingSession', () {
    test('toMap and fromMap round-trip all fields', () {
      const session = ReadingSession(
        id: 7,
        bookId: 2,
        sessionDate: 1796083200000,
        pagesRead: 35,
        note: 'Chapter 4-6',
        createdAt: 1796083205000,
      );
      final map = session.toMap();
      expect(ReadingSession.fromMap(map), session);
    });

    test('toMap omits null id for SQLite autoincrement insert', () {
      const session = ReadingSession(
        bookId: 1,
        sessionDate: 1796083200000,
        pagesRead: 20,
        createdAt: 1796083200000,
      );
      final map = session.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['book_id'], 1);
      expect(map['pages_read'], 20);
    });

    test('localDate returns local DateTime matching UTC epoch millis', () {
      final utc = DateTime.utc(2026, 12, 1, 14, 30);
      final session = ReadingSession(
        bookId: 1,
        sessionDate: utc.millisecondsSinceEpoch,
        pagesRead: 15,
        createdAt: utc.millisecondsSinceEpoch,
      );
      expect(session.localDate.isUtc, isFalse);
      expect(session.localDate.toUtc(), utc);
    });

    test('copyWith updates values and supports clearing note', () {
      const session = ReadingSession(
        id: 1,
        bookId: 2,
        sessionDate: 1000,
        pagesRead: 12,
        note: 'Great chapter',
        createdAt: 1000,
      );
      final updated = session.copyWith(pagesRead: 25, note: null);
      expect(updated.pagesRead, 25);
      expect(updated.note, isNull);
      expect(updated.bookId, 2);
    });
  });
}
