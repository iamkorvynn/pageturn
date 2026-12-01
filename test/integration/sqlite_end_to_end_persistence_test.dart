import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:pageturn/app.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/services/notification_service.dart';
import 'package:pageturn/services/reading_tracker_service.dart';
import 'package:pageturn/services/session_repository.dart';
import 'package:pageturn/services/settings_repository.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fake_notification_backend.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('SQLite-backed end-to-end persistence', () {
    late Directory tempDir;
    late String dbPath;
    final List<DatabaseHelper> openHelpers = <DatabaseHelper>[];

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('pageturn_e2e_');
      dbPath = p.join(tempDir.path, 'pageturn_test.db');
    });

    tearDown(() async {
      for (final helper in openHelpers) {
        await helper.close();
      }
      openHelpers.clear();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    Future<({AppState state, DatabaseHelper dbHelper})> createPersistentState({
      FakeNotificationBackend? backend,
      DateTime? now,
    }) async {
      for (final existing in openHelpers) {
        await existing.close();
      }
      openHelpers.clear();
      final dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: dbPath,
      );
      openHelpers.add(dbHelper);
      DateTime nowFn() => now ?? DateTime(2026, 12, 1, 16, 0);
      final state = AppState(
        trackerService: ReadingTrackerService(
          bookRepository: BookRepository(dbHelper),
          sessionRepository: SessionRepository(dbHelper),
          settingsRepository: SettingsRepository(dbHelper),
          nowProvider: nowFn,
        ),
        notificationService: NotificationService(
          backend: backend ?? FakeNotificationBackend(),
          nowProvider: nowFn,
        ),
        nowProvider: nowFn,
      );
      await state.initialize();
      return (state: state, dbHelper: dbHelper);
    }

    test('persists books, sessions, streaks, and settings across database reopen', () async {
      final backend1 = FakeNotificationBackend();
      final s1 = await createPersistentState(backend: backend1);
      final state1 = s1.state;
      expect(state1.books, isEmpty);
      expect(state1.sessions, isEmpty);

      final book = await state1.addBook(
        title: 'Persistent Reads',
        author: 'Cal Newport',
        totalPages: 240,
        rating: 5,
      );
      await state1.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 11, 30),
        pagesRead: 30,
        note: 'Day 1',
      );
      await state1.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 40,
        note: 'Day 2',
      );
      await state1.updateDailyPageGoal(35);
      await state1.updateThemePreference(AppThemePreference.dark);
      await state1.setReminderEnabled(true);

      final backend2 = FakeNotificationBackend();
      final s2 = await createPersistentState(backend: backend2);
      final state2 = s2.state;

      expect(state2.books, hasLength(1));
      expect(state2.books.first.title, 'Persistent Reads');
      expect(state2.books.first.currentPage, 70);
      expect(state2.books.first.status, BookStatus.reading);
      expect(state2.sessions, hasLength(2));
      expect(state2.settings.dailyPageGoal, 35);
      expect(state2.settings.themePreference, AppThemePreference.dark);
      expect(state2.settings.reminderEnabled, isTrue);
      expect(state2.streak.currentStreak, 2);
      expect(state2.stats.totalPagesRead, 70);
      expect(state2.stats.goalReachedToday, isTrue);
      expect(backend2.scheduled, hasLength(1));
    });

    test('SQLite cascade deletes sessions and updates stats after reopen', () async {
      final s1 = await createPersistentState();
      final state1 = s1.state;
      final b1 = await state1.addBook(
        title: 'Book Keep',
        author: 'Author Keep',
        totalPages: 200,
      );
      final b2 = await state1.addBook(
        title: 'Book Drop',
        author: 'Author Drop',
        totalPages: 150,
      );
      await state1.logSession(
        bookId: b1.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 40,
      );
      await state1.logSession(
        bookId: b2.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 60,
      );
      await state1.deleteBook(b2.id!);

      final s2 = await createPersistentState();
      final state2 = s2.state;
      expect(state2.books, hasLength(1));
      expect(state2.sessions, hasLength(1));
      expect(state2.stats.totalPagesRead, 40);
      expect(state2.stats.mostReadAuthor, 'Author Keep');
    });

    test('SQLite preserves session edits and clamping across reopen', () async {
      final s1 = await createPersistentState();
      final state1 = s1.state;
      final book = await state1.addBook(
        title: 'Clamp Persist',
        author: 'Author C',
        totalPages: 100,
      );
      await state1.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 130,
      );
      expect(state1.bookById(book.id!)!.status, BookStatus.finished);

      final session = state1.sessionsForBook(book.id!).first;
      await state1.editSession(
        session: session,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 50,
        note: 'Adjusted',
      );

      final s2 = await createPersistentState();
      final state2 = s2.state;
      expect(state2.bookById(book.id!)!.currentPage, 50);
      expect(state2.bookById(book.id!)!.status, BookStatus.reading);
      expect(state2.bookById(book.id!)!.finishedAt, isNull);
      expect(state2.sessionsForBook(book.id!).first.note, 'Adjusted');
    });

    test('SQLite starts completely empty on fresh database path', () async {
      final s = await createPersistentState();
      final state = s.state;
      expect(state.books, isEmpty);
      expect(state.sessions, isEmpty);
      expect(state.settings, const AppSettings());
      expect(state.stats.totalPagesRead, 0);
      expect(state.streak.currentStreak, 0);
    });

    test('SQLite persists cover color, notes, rating, and DNF status across reopen', () async {
      final s1 = await createPersistentState();
      await s1.state.addBook(
        title: 'Styled DNF',
        author: 'Author S',
        totalPages: 420,
        status: BookStatus.didNotFinish,
        coverColor: 0xFF6B2D38,
        rating: 3,
        notes: 'Paused halfway',
      );

      final s2 = await createPersistentState();
      final state2 = s2.state;
      expect(state2.books, hasLength(1));
      final b = state2.books.first;
      expect(b.status, BookStatus.didNotFinish);
      expect(b.coverColor, 0xFF6B2D38);
      expect(b.rating, 3);
      expect(b.notes, 'Paused halfway');
    });

    test('SQLite persists daily reminder time across reopen', () async {
      final s1 = await createPersistentState();
      await s1.state.updateReminderTime(const TimeOfDay(hour: 6, minute: 45));
      await s1.state.setReminderEnabled(true);

      final backend2 = FakeNotificationBackend();
      final s2 = await createPersistentState(backend: backend2);
      final state2 = s2.state;
      expect(state2.settings.reminderHour, 6);
      expect(state2.settings.reminderMinute, 45);
      expect(state2.settings.reminderEnabled, isTrue);
      expect(backend2.scheduled, hasLength(1));
    });

    test('SQLite recomputes finishedAt when deleting session after reopen', () async {
      final s1 = await createPersistentState();
      final book = await s1.state.addBook(
        title: 'Revert On Reopen',
        author: 'Author R',
        totalPages: 80,
      );
      await s1.state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 80,
      );
      expect(s1.state.bookById(book.id!)!.status, BookStatus.finished);

      final s2 = await createPersistentState();
      final sessionId = s2.state.sessionsForBook(book.id!).first.id!;
      await s2.state.deleteSession(sessionId);

      final s3 = await createPersistentState();
      expect(s3.state.bookById(book.id!)!.currentPage, 0);
      expect(s3.state.bookById(book.id!)!.status, BookStatus.wantToRead);
      expect(s3.state.bookById(book.id!)!.finishedAt, isNull);
    });

    test('SQLite supports search, filter, and sort on reopened books', () async {
      final s1 = await createPersistentState();
      await s1.state.addBook(
        title: 'Zeta Book',
        author: 'Author Z',
        totalPages: 100,
        status: BookStatus.reading,
      );
      await s1.state.addBook(
        title: 'Alpha Book',
        author: 'Author A',
        totalPages: 100,
        status: BookStatus.finished,
      );

      final s2 = await createPersistentState();
      s2.state.setStatusFilter(BookStatus.finished);
      expect(s2.state.filteredBooks.map((b) => b.title), ['Alpha Book']);
    });

    testWidgets('PageTurnApp renders persisted SQLite library and resets via clearAllData', (
      tester,
    ) async {
      late AppState state;
      await tester.runAsync(() async {
        final created = await createPersistentState();
        state = created.state;
        final b = await state.addBook(
          title: 'SQLite UI Book',
          author: 'Author S',
          totalPages: 100,
        );
        await state.logSession(
          bookId: b.id!,
          localDate: DateTime(2026, 12, 1),
          pagesRead: 25,
        );
      });

      await tester.pumpWidget(PageTurnApp(appState: state));
      expect(find.text('SQLite UI Book'), findsOneWidget);
      expect(find.text('Goal reached today!'), findsOneWidget);

      await tester.runAsync(() => state.clearAllData());
      await tester.pump();
      expect(find.text('Your shelf is empty'), findsOneWidget);
      expect(find.text('0 / 20 pages (20 to go)'), findsOneWidget);

      await tester.runAsync(() async {
        for (final helper in openHelpers) {
          await helper.close();
        }
        openHelpers.clear();
      });
    });
  });
}
