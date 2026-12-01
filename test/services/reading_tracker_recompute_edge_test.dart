import 'package:flutter_test/flutter_test.dart';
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

  group('ReadingTrackerService recomputation edge cases', () {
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
        nowProvider: () => DateTime(2026, 12, 1, 10, 0),
      );
    });

    tearDown(() async => dbHelper.close());

    test('deleteSession returns null when session id does not exist', () async {
      expect(await service.deleteSession(404), isNull);
    });

    test('deleting one of two over-total sessions keeps book clamped and Finished if still >= total', () async {
      final book = await service.addBook(
        title: 'Clamped',
        author: 'Author',
        totalPages: 100,
      );
      final s1 = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 29),
        pagesRead: 70,
      );
      await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 110,
      );

      final afterDelete = await service.deleteSession(s1.session.id!);
      expect(afterDelete!.currentPage, 100);
      expect(afterDelete.status, BookStatus.finished);
    });

    test('deleteBook removes both the book and all its sessions', () async {
      final book = await service.addBook(
        title: 'To Remove',
        author: 'Author',
        totalPages: 150,
      );
      await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 35,
      );
      await service.deleteBook(book.id!);
      expect(await service.getBook(book.id!), isNull);
      expect(await service.getAllSessions(), isEmpty);
    });
  });
}
