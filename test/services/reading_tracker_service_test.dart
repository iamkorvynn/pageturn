import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/services/reading_tracker_service.dart';
import 'package:pageturn/services/session_repository.dart';
import 'package:pageturn/services/settings_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('ReadingTrackerService', () {
    late DatabaseHelper dbHelper;
    late ReadingTrackerService service;
    late DateTime fakeNow;

    setUp(() {
      fakeNow = DateTime(2026, 12, 1, 10, 0);
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      service = ReadingTrackerService(
        bookRepository: BookRepository(dbHelper),
        sessionRepository: SessionRepository(dbHelper),
        settingsRepository: SettingsRepository(dbHelper),
        nowProvider: () => fakeNow,
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('starts with completely empty library and sessions', () async {
      expect(await service.getBooks(), isEmpty);
      expect(await service.getAllSessions(), isEmpty);
      expect(await service.loadSettings(), const AppSettings());
    });

    test('addBook validates input and stores trimmed fields', () async {
      await expectLater(
        service.addBook(title: '  ', author: 'Author', totalPages: 100),
        throwsArgumentError,
      );
      await expectLater(
        service.addBook(title: 'Title', author: ' ', totalPages: 100),
        throwsArgumentError,
      );
      await expectLater(
        service.addBook(title: 'Title', author: 'Author', totalPages: 0),
        throwsArgumentError,
      );

      final added = await service.addBook(
        title: '  The Hobbit  ',
        author: '  J.R.R. Tolkien ',
        totalPages: 310,
        coverColor: 0xFF3E5C46,
        rating: 5,
        notes: '  Classic adventure  ',
      );
      expect(added.title, 'The Hobbit');
      expect(added.author, 'J.R.R. Tolkien');
      expect(added.notes, 'Classic adventure');
      expect(added.currentPage, 0);
      expect(added.status, BookStatus.wantToRead);
    });

    test('logSession advances progress, clamps at totalPages, and marks Finished', () async {
      final book = await service.addBook(
        title: 'Short Novel',
        author: 'Author',
        totalPages: 100,
      );

      final first = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 30),
        pagesRead: 40,
        note: 'Good start',
      );
      expect(first.book.currentPage, 40);
      expect(first.book.status, BookStatus.reading);
      expect(first.book.finishedAt, isNull);

      fakeNow = DateTime(2026, 12, 1, 12, 0);
      final second = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 90,
      );
      expect(second.book.currentPage, 100);
      expect(second.book.status, BookStatus.finished);
      expect(second.book.finishedAt, isNotNull);
    });

    test('editSession and deleteSession recompute currentPage and revert Finished', () async {
      final book = await service.addBook(
        title: 'Recompute Book',
        author: 'Author',
        totalPages: 100,
      );

      final s1 = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 29),
        pagesRead: 45,
      );
      final s2 = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 55,
      );
      expect(s2.book.currentPage, 100);
      expect(s2.book.status, BookStatus.finished);

      // Edit s2 down to 30 -> total 75, reverts to Reading and clears finishedAt
      final edited = await service.editSession(
        session: s2.session,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 30,
        note: 'Trimmed',
      );
      expect(edited.book.currentPage, 75);
      expect(edited.book.status, BookStatus.reading);
      expect(edited.book.finishedAt, isNull);

      // Delete s1 -> remaining is 30
      final afterDelete1 = await service.deleteSession(s1.session.id!);
      expect(afterDelete1!.currentPage, 30);
      expect(afterDelete1.status, BookStatus.reading);

      // Delete s2 -> remaining is 0
      final afterDelete2 = await service.deleteSession(s2.session.id!);
      expect(afterDelete2!.currentPage, 0);
    });

    test('updateBook clamps currentPage when totalPages shrinks', () async {
      final book = await service.addBook(
        title: 'Editable',
        author: 'Author',
        totalPages: 200,
      );
      final logged = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 120,
      );
      final shrunk = await service.updateBook(
        logged.book.copyWith(totalPages: 100),
      );
      expect(shrunk.currentPage, 100);
      expect(shrunk.status, BookStatus.finished);
      expect(shrunk.finishedAt, isNotNull);
    });

    test('clearAllData removes all books, sessions, and resets settings', () async {
      final book = await service.addBook(
        title: 'Temp',
        author: 'Author',
        totalPages: 150,
      );
      await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 25,
      );
      await service.saveSettings(
        const AppSettings(dailyPageGoal: 40, reminderEnabled: true),
      );

      final resetSettings = await service.clearAllData();
      expect(resetSettings, const AppSettings());
      expect(await service.getBooks(), isEmpty);
      expect(await service.getAllSessions(), isEmpty);
      expect(await service.loadSettings(), const AppSettings());
    });
  });
}
