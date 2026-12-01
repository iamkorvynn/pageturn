import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_session.dart';

void main() {
  group('ReadingSession UTC ordering and epoch behavior', () {
    test('epoch 0 maps cleanly without throwing', () {
      const epoch = ReadingSession(
        bookId: 1,
        sessionDate: 0,
        pagesRead: 10,
        createdAt: 0,
      );
      expect(epoch.localDate.millisecondsSinceEpoch, 0);
    });

    test('sessions sort chronologically by sessionDate UTC millis', () {
      const s1 = ReadingSession(
        id: 1,
        bookId: 1,
        sessionDate: 1796083200000,
        pagesRead: 12,
        createdAt: 100,
      );
      const s2 = ReadingSession(
        id: 2,
        bookId: 1,
        sessionDate: 1796169600000,
        pagesRead: 18,
        createdAt: 200,
      );
      final list = [s2, s1]..sort((a, b) => a.sessionDate.compareTo(b.sessionDate));
      expect(list.first.id, 1);
      expect(list.last.id, 2);
    });
  });
}
