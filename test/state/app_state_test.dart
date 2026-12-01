import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:pageturn/services/notification_service.dart';
import 'package:pageturn/services/reading_tracker_service.dart';
import 'package:pageturn/services/session_repository.dart';
import 'package:pageturn/services/settings_repository.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/utils/book_query.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fake_notification_backend.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('AppState', () {
    late DatabaseHelper dbHelper;
    late FakeNotificationBackend notifBackend;
    late AppState state;
    late DateTime fakeNow;

    setUp(() async {
      fakeNow = DateTime(2026, 12, 1, 12, 0);
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      notifBackend = FakeNotificationBackend();
      state = AppState(
        trackerService: ReadingTrackerService(
          bookRepository: BookRepository(dbHelper),
          sessionRepository: SessionRepository(dbHelper),
          settingsRepository: SettingsRepository(dbHelper),
          nowProvider: () => fakeNow,
        ),
        notificationService: NotificationService(
          backend: notifBackend,
          nowProvider: () => fakeNow,
        ),
        nowProvider: () => fakeNow,
      );
      await state.initialize();
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('initializes empty with default settings and zero stats', () {
      expect(state.isLoading, isFalse);
      expect(state.books, isEmpty);
      expect(state.sessions, isEmpty);
      expect(state.settings, const AppSettings());
      expect(state.stats.totalPagesRead, 0);
      expect(state.streak.currentStreak, 0);
    });

    test('CRUD books and sessions updates stats and streak live', () async {
      final book = await state.addBook(
        title: 'Piranesi',
        author: 'Susanna Clarke',
        totalPages: 245,
      );
      expect(state.books, hasLength(1));

      await state.logSession(
        bookId: book.id!,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 30,
        note: 'First hall',
      );
      expect(state.bookById(book.id!)!.currentPage, 30);
      expect(state.bookById(book.id!)!.status, BookStatus.reading);
      expect(state.stats.pagesToday, 30);
      expect(state.stats.goalReachedToday, isTrue);
      expect(state.streak.currentStreak, 1);

      final session = state.sessionsForBook(book.id!).first;
      await state.editSession(
        session: session,
        localDate: DateTime(2026, 12, 1),
        pagesRead: 250,
      );
      expect(state.bookById(book.id!)!.currentPage, 245);
      expect(state.bookById(book.id!)!.status, BookStatus.finished);
      expect(state.stats.booksFinished, 1);

      await state.deleteSession(session.id!);
      expect(state.bookById(book.id!)!.currentPage, 0);
      expect(state.stats.totalPagesRead, 0);
    });

    test('search, filter, and sort narrow filteredBooks', () async {
      await state.addBook(
        title: 'Dune',
        author: 'Frank Herbert',
        totalPages: 400,
        status: BookStatus.reading,
      );
      await state.addBook(
        title: 'Clean Code',
        author: 'Robert Martin',
        totalPages: 450,
        status: BookStatus.wantToRead,
      );

      state.setSearchQuery('herbert');
      expect(state.filteredBooks.map((b) => b.title), ['Dune']);

      state.setSearchQuery('');
      state.setStatusFilter(BookStatus.wantToRead);
      expect(state.filteredBooks.map((b) => b.title), ['Clean Code']);

      state.setStatusFilter(null);
      state.setSortBy(BookSortOption.title);
      expect(state.filteredBooks.map((b) => b.title), ['Clean Code', 'Dune']);
    });

    test('settings, reminder scheduling, and clearAllData work end-to-end', () async {
      expect(await state.setReminderEnabled(true), isTrue);
      expect(notifBackend.scheduled, hasLength(1));

      await state.updateDailyPageGoal(50);
      expect(state.settings.dailyPageGoal, 50);
      expect(notifBackend.scheduled, hasLength(2));

      await state.updateReminderTime(const TimeOfDay(hour: 21, minute: 30));
      expect(state.settings.reminderHour, 21);
      expect(state.settings.reminderMinute, 30);
      expect(notifBackend.scheduled, hasLength(3));

      await state.updateThemePreference(AppThemePreference.dark);
      expect(state.settings.themePreference, AppThemePreference.dark);

      await state.addBook(title: 'A', author: 'B', totalPages: 100);
      await state.clearAllData();
      expect(state.books, isEmpty);
      expect(state.settings, const AppSettings());
      expect(notifBackend.cancelledIds, isNotEmpty);
    });
  });
}
