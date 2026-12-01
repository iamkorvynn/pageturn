import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_session.dart';

void main() {
  group('ReadingSession UTC and map edge cases', () {
    test('fromMap provides safe defaults when optional fields are null', () {
      final restored = ReadingSession.fromMap(<String, Object?>{
        'id': 3,
        'book_id': 8,
        'session_date': 5000,
        'pages_read': 15,
      });
      expect(restored.id, 3);
      expect(restored.bookId, 8);
      expect(restored.note, isNull);
      expect(restored.createdAt, 0);
    });

    test('localDate preserves exact UTC instant across day boundaries', () {
      final utcLate = DateTime.utc(2026, 12, 1, 23, 55);
      final session = ReadingSession(
        bookId: 1,
        sessionDate: utcLate.millisecondsSinceEpoch,
        pagesRead: 12,
        createdAt: utcLate.millisecondsSinceEpoch,
      );
      expect(session.localDate.toUtc(), utcLate);
    });

    test('toMap includes id only when non-null', () {
      const withId = ReadingSession(
        id: 10,
        bookId: 1,
        sessionDate: 100,
        pagesRead: 20,
        createdAt: 100,
      );
      expect(withId.toMap()['id'], 10);

      const withoutId = ReadingSession(
        bookId: 1,
        sessionDate: 100,
        pagesRead: 20,
        createdAt: 100,
      );
      expect(withoutId.toMap().containsKey('id'), isFalse);
    });
  });
}
