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

  group('ReadingTrackerService Did Not Finish behavior', () {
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
        nowProvider: () => DateTime(2026, 12, 1, 12, 0),
      );
    });

    tearDown(() async => dbHelper.close());

    test('preserves didNotFinish when logging partial pages under totalPages', () async {
      final book = await service.addBook(
        title: 'Dense Tome',
        author: 'Author',
        totalPages: 500,
        status: BookStatus.didNotFinish,
      );
      final res = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 80,
      );
      expect(res.book.currentPage, 80);
      expect(res.book.status, BookStatus.didNotFinish);
      expect(res.book.finishedAt, isNull);
    });

    test('transitions didNotFinish to finished when logged pages reach totalPages', () async {
      final book = await service.addBook(
        title: 'Reclaimed',
        author: 'Author',
        totalPages: 120,
        status: BookStatus.didNotFinish,
      );
      final res = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 120,
      );
      expect(res.book.currentPage, 120);
      expect(res.book.status, BookStatus.finished);
      expect(res.book.finishedAt, isNotNull);
    });
  });
}
