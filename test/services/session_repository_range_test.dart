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

  group('SessionRepository range queries and validation', () {
    late DatabaseHelper dbHelper;
    late BookRepository bookRepo;
    late SessionRepository sessionRepo;
    late int bookId;

    setUp(() async {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      bookRepo = BookRepository(dbHelper);
      sessionRepo = SessionRepository(dbHelper);
      final book = await bookRepo.insertBook(
        const Book(
          title: 'Test Book',
          author: 'Author',
          totalPages: 300,
          createdAt: 1,
          updatedAt: 1,
        ),
      );
      bookId = book.id!;
    });

    tearDown(() async => dbHelper.close());

    test('getSessionsInRange includes exact boundary timestamps and orders DESC', () async {
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId,
          sessionDate: 1000,
          pagesRead: 10,
          createdAt: 1,
        ),
      );
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId,
          sessionDate: 2000,
          pagesRead: 20,
          createdAt: 2,
        ),
      );
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId,
          sessionDate: 3000,
          pagesRead: 30,
          createdAt: 3,
        ),
      );

      final inRange = await sessionRepo.getSessionsInRange(1000, 2000);
      expect(inRange.map((s) => s.pagesRead), [20, 10]);
      expect(await sessionRepo.getSessionsInRange(5000, 6000), isEmpty);
    });

    test('updateSession throws ArgumentError when session.id is null', () async {
      final unsaved = ReadingSession(
        bookId: bookId,
        sessionDate: 1000,
        pagesRead: 15,
        createdAt: 1,
      );
      await expectLater(
        sessionRepo.updateSession(unsaved),
        throwsArgumentError,
      );
    });
  });
}
