import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/reading_session.dart';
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

  group('ReadingTrackerService input validation', () {
    late DatabaseHelper dbHelper;
    late ReadingTrackerService service;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      service = ReadingTrackerService(
        bookRepository: BookRepository(dbHelper),
        sessionRepository: SessionRepository(dbHelper),
        settingsRepository: SettingsRepository(dbHelper),
      );
    });

    tearDown(() async => dbHelper.close());

    test('updateBook throws ArgumentError for missing id, blank title/author, or <=0 pages', () async {
      await expectLater(
        service.updateBook(
          const Book(
            title: 'No Id',
            author: 'Author',
            totalPages: 100,
            createdAt: 1,
            updatedAt: 1,
          ),
        ),
        throwsArgumentError,
      );
      final valid = await service.addBook(
        title: 'Valid',
        author: 'Author',
        totalPages: 100,
      );
      await expectLater(
        service.updateBook(valid.copyWith(title: '   ')),
        throwsArgumentError,
      );
      await expectLater(
        service.updateBook(valid.copyWith(author: '')),
        throwsArgumentError,
      );
      await expectLater(
        service.updateBook(valid.copyWith(totalPages: 0)),
        throwsArgumentError,
      );
    });

    test('logSession throws for non-positive pages or missing book', () async {
      final book = await service.addBook(
        title: 'Valid',
        author: 'Author',
        totalPages: 100,
      );
      await expectLater(
        service.logSession(
          bookId: book.id!,
          localDate: DateTime(2026, 12, 1),
          pagesRead: 0,
        ),
        throwsArgumentError,
      );
      await expectLater(
        service.logSession(
          bookId: 9999,
          localDate: DateTime(2026, 12, 1),
          pagesRead: 10,
        ),
        throwsStateError,
      );
    });

    test('editSession throws ArgumentError for missing id or <=0 pagesRead', () async {
      const unsaved = ReadingSession(
        bookId: 1,
        sessionDate: 1000,
        pagesRead: 10,
        createdAt: 1000,
      );
      await expectLater(
        service.editSession(
          session: unsaved,
          localDate: DateTime(2026, 12, 1),
          pagesRead: 10,
        ),
        throwsArgumentError,
      );
      await expectLater(
        service.editSession(
          session: unsaved.copyWith(id: 1),
          localDate: DateTime(2026, 12, 1),
          pagesRead: -5,
        ),
        throwsArgumentError,
      );
    });
  });
}
