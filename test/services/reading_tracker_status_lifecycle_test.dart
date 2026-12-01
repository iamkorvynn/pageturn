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

  group('ReadingTrackerService status lifecycle', () {
    late DatabaseHelper dbHelper;
    late ReadingTrackerService service;
    late DateTime fakeNow;

    setUp(() {
      fakeNow = DateTime(2026, 12, 1, 9, 0);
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

    tearDown(() async => dbHelper.close());

    test('addBook sets startedAt only for reading and finishedAt only for finished', () async {
      final want = await service.addBook(
        title: 'Want',
        author: 'A',
        totalPages: 100,
        status: BookStatus.wantToRead,
      );
      expect(want.startedAt, isNull);
      expect(want.finishedAt, isNull);

      final reading = await service.addBook(
        title: 'Reading',
        author: 'A',
        totalPages: 100,
        status: BookStatus.reading,
      );
      expect(reading.startedAt, isNotNull);
      expect(reading.finishedAt, isNull);

      final finished = await service.addBook(
        title: 'Done',
        author: 'A',
        totalPages: 100,
        status: BookStatus.finished,
      );
      expect(finished.finishedAt, isNotNull);
    });

    test('wantToRead -> reading -> finished -> didNotFinish updates timestamps properly', () async {
      final book = await service.addBook(
        title: 'Journey',
        author: 'Author',
        totalPages: 100,
      );
      final s1 = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 28),
        pagesRead: 25,
      );
      expect(s1.book.status, BookStatus.reading);
      expect(s1.book.startedAt, isNotNull);
      expect(s1.book.finishedAt, isNull);

      final s2 = await service.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 75,
      );
      expect(s2.book.status, BookStatus.finished);
      expect(s2.book.finishedAt, isNotNull);

      final dnf = await service.updateBook(
        s2.book.copyWith(status: BookStatus.didNotFinish),
      );
      expect(dnf.status, BookStatus.didNotFinish);
      expect(dnf.finishedAt, isNull);
    });
  });
}
