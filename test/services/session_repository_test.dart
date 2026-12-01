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

  group('SessionRepository', () {
    late DatabaseHelper dbHelper;
    late BookRepository bookRepo;
    late SessionRepository sessionRepo;
    late int bookId1;
    late int bookId2;

    setUp(() async {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      bookRepo = BookRepository(dbHelper);
      sessionRepo = SessionRepository(dbHelper);

      final b1 = await bookRepo.insertBook(
        const Book(
          title: 'Book 1',
          author: 'Author 1',
          totalPages: 200,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      final b2 = await bookRepo.insertBook(
        const Book(
          title: 'Book 2',
          author: 'Author 2',
          totalPages: 300,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      bookId1 = b1.id!;
      bookId2 = b2.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('insertSession and getSessionsForBook filter by bookId', () async {
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId1,
          sessionDate: 2000,
          pagesRead: 25,
          note: 'First',
          createdAt: 2000,
        ),
      );
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId2,
          sessionDate: 3000,
          pagesRead: 15,
          createdAt: 3000,
        ),
      );

      final b1Sessions = await sessionRepo.getSessionsForBook(bookId1);
      expect(b1Sessions, hasLength(1));
      expect(b1Sessions.first.pagesRead, 25);

      final all = await sessionRepo.getAllSessions();
      expect(all, hasLength(2));
      expect(all.first.bookId, bookId2);
    });

    test('getSessionsInRange returns inclusive UTC range matches', () async {
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId1,
          sessionDate: 1000,
          pagesRead: 10,
          createdAt: 1000,
        ),
      );
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId1,
          sessionDate: 2000,
          pagesRead: 20,
          createdAt: 2000,
        ),
      );
      await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId1,
          sessionDate: 3000,
          pagesRead: 30,
          createdAt: 3000,
        ),
      );

      final range = await sessionRepo.getSessionsInRange(1500, 3000);
      expect(range.map((s) => s.pagesRead), [30, 20]);
    });

    test('updateSession, getSessionById, and deleteSession work properly', () async {
      final inserted = await sessionRepo.insertSession(
        ReadingSession(
          bookId: bookId1,
          sessionDate: 1000,
          pagesRead: 10,
          createdAt: 1000,
        ),
      );
      final updated = inserted.copyWith(pagesRead: 42, note: 'Updated');
      await sessionRepo.updateSession(updated);

      final loaded = await sessionRepo.getSessionById(inserted.id!);
      expect(loaded, updated);

      expect(await sessionRepo.deleteSession(inserted.id!), 1);
      expect(await sessionRepo.getSessionById(inserted.id!), isNull);
    });

    test('updateSession throws ArgumentError when id is null', () async {
      expect(
        () => sessionRepo.updateSession(
          ReadingSession(
            bookId: bookId1,
            sessionDate: 1000,
            pagesRead: 10,
            createdAt: 1000,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
