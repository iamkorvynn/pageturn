import 'package:flutter_test/flutter_test.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AppState lookup helpers', () {
    test('bookById returns matching book or null when missing', () async {
      final setup = await createWidgetTestAppState();
      final state = setup.state;
      final created = await state.addBook(
        title: 'Found',
        author: 'Author',
        totalPages: 120,
      );
      expect(state.bookById(created.id!), isNotNull);
      expect(state.bookById(created.id!)!.title, 'Found');
      expect(state.bookById(9999), isNull);
    });

    test('sessionsForBook filters to requested bookId newest first', () async {
      final setup = await createWidgetTestAppState();
      final state = setup.state;
      final b1 = await state.addBook(title: 'B1', author: 'A', totalPages: 100);
      final b2 = await state.addBook(title: 'B2', author: 'A', totalPages: 100);

      await state.logSession(
        bookId: b1.id!,
        localDate: DateTime(2026, 11, 29),
        pagesRead: 10,
      );
      await state.logSession(
        bookId: b2.id!,
        localDate: DateTime(2026, 11, 30),
        pagesRead: 20,
      );
      await state.logSession(
        bookId: b1.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 15,
      );

      final b1Sessions = state.sessionsForBook(b1.id!);
      expect(b1Sessions, hasLength(2));
      expect(b1Sessions.first.pagesRead, 15);
      expect(b1Sessions.last.pagesRead, 10);
      expect(state.sessionsForBook(9999), isEmpty);
    });
  });
}
