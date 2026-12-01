import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/services/session_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('SessionRepository cascade and bulk delete', () {
    late DatabaseHelper dbHelper;
    late BookRepository bookRepo;
    late SessionRepository sessionRepo;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      bookRepo = BookRepository(dbHelper);
      sessionRepo = SessionRepository(dbHelper);
    });

    tearDown(() async => dbHelper.close());

    test('deleting a book cascades deletion to its sessions', () async {
      final b1 = await bookRepo.insertBook(
        const Book(
          title: 'Book 1',
          author: 'A',
          totalPages: 100,
          createdAt: 1,
          updatedAt: 1,
        ),
      );
      final b2 = await bookRepo.insertBook(
        const Book(
          title: 'Book 2',
          author: 'B',
          totalPages: 100,
          createdAt: 1,
          updatedAt: 1,
        ),
      );
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: b1.id!,
          sessionDate: 1000,
          pagesRead: 20,
          createdAt: 1,
        ),
      );
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: b2.id!,
          sessionDate: 2000,
          pagesRead: 30,
          createdAt: 2,
        ),
      );

      await bookRepo.deleteBook(b1.id!);
      expect(await sessionRepo.getSessionsForBook(b1.id!), isEmpty);
      expect(await sessionRepo.getSessionsForBook(b2.id!), hasLength(1));
    });

    test('deleteAllSessions clears sessions while keeping books intact', () async {
      final b = await bookRepo.insertBook(
        const Book(
          title: 'Kept',
          author: 'Author',
          totalPages: 200,
          createdAt: 1,
          updatedAt: 1,
        ),
      );
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: b.id!,
          sessionDate: 1000,
          pagesRead: 15,
          createdAt: 1,
        ),
      );

      await sessionRepo.deleteAllSessions();
      expect(await sessionRepo.getAllSessions(), isEmpty);
      expect(await bookRepo.getAllBooks(), hasLength(1));
      expect(await sessionRepo.getSessionById(1), isNull);
    });
  });
}
