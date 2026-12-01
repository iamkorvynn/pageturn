import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/reading_session.dart';

void main() {
  ReadingSession base() => const ReadingSession(
    id: 1,
    bookId: 2,
    sessionDate: 1796083200000,
    pagesRead: 30,
    note: 'Morning read',
    createdAt: 1796083205000,
  );

  group('ReadingSession equality and copyWith', () {
    test('equal instances share hashCode', () {
      expect(base(), base());
      expect(base().hashCode, base().hashCode);
    });

    test('differs when any field changes', () {
      expect(base(), isNot(base().copyWith(id: 2)));
      expect(base(), isNot(base().copyWith(bookId: 3)));
      expect(base(), isNot(base().copyWith(sessionDate: 1796083300000)));
      expect(base(), isNot(base().copyWith(pagesRead: 45)));
      expect(base(), isNot(base().copyWith(note: 'Evening read')));
      expect(base(), isNot(base().copyWith(createdAt: 1796083209999)));
    });

    test('copyWith can clear id and note to null', () {
      final cleared = base().copyWith(id: null, note: null);
      expect(cleared.id, isNull);
      expect(cleared.note, isNull);
      expect(cleared.pagesRead, 30);
    });
  });
}
