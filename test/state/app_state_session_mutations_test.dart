import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book_status.dart';

import '../helpers/in_memory_repositories.dart';

void main() {
  group('AppState session and book mutations', () {
    test('logSession, editSession, and deleteSession keep stats and streak synchronized', () async {
      final setup = await createWidgetTestAppState(
        nowProvider: () => DateTime(2026, 12, 1, 14, 0),
      );
      final state = setup.state;

      final book = await state.addBook(
        title: 'Solaris',
        author: 'Stanislaw Lem',
        totalPages: 204,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 30),
        pagesRead: 30,
      );
      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 40,
      );
      expect(state.stats.totalPagesRead, 70);
      expect(state.stats.pagesToday, 40);
      expect(state.stats.goalReachedToday, isTrue);
      expect(state.streak.currentStreak, 2);

      final todaySession = state.sessionsForBook(book.id!).first;
      await state.editSession(
        session: todaySession,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 10,
      );
      expect(state.stats.pagesToday, 10);
      expect(state.stats.goalReachedToday, isFalse);
      expect(state.bookById(book.id!)!.currentPage, 40);

      await state.deleteSession(todaySession.id!);
      expect(state.streak.currentStreak, 1);
      expect(state.stats.pagesToday, 0);
      expect(state.bookById(book.id!)!.currentPage, 30);
    });

    test('updateBook and deleteBook update filteredBooks and stats counts', () async {
      final setup = await createWidgetTestAppState();
      final state = setup.state;
      final b = await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 412,
        status: BookStatus.reading,
      );
      expect(state.stats.booksCurrentlyReading, 1);

      await state.updateBook(b.copyWith(status: BookStatus.finished));
      expect(state.stats.booksCurrentlyReading, 0);
      expect(state.stats.booksFinished, 1);

      await state.deleteBook(b.id!);
      expect(state.books, isEmpty);
      expect(state.stats.booksFinished, 0);
    });
  });
}
