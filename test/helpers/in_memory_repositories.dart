import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/notification_service.dart';
import 'package:pageturn/services/reading_tracker_service.dart';
import 'package:pageturn/services/session_repository.dart';
import 'package:pageturn/services/settings_repository.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/utils/book_query.dart';

import 'fake_notification_backend.dart';

/// Fast in-memory [BookRepository] for widget tests running inside FakeAsync.
class InMemoryBookRepository implements BookRepository {
  final Map<int, Book> _books = <int, Book>{};
  int _nextId = 1;

  @override
  Future<Book> insertBook(Book book) async {
    final id = _nextId++;
    final stored = book.copyWith(id: id);
    _books[id] = stored;
    return stored;
  }

  @override
  Future<List<Book>> getAllBooks() async {
    final list = _books.values.toList()
      ..sort((a, b) {
        final cmp = b.updatedAt.compareTo(a.updatedAt);
        return cmp != 0 ? cmp : (b.id ?? 0).compareTo(a.id ?? 0);
      });
    return list;
  }

  @override
  Future<Book?> getBookById(int id) async => _books[id];

  @override
  Future<Book> updateBook(Book book) async {
    if (book.id == null) {
      throw ArgumentError('Cannot update a Book without an id.');
    }
    _books[book.id!] = book;
    return book;
  }

  @override
  Future<int> deleteBook(int id) async {
    return _books.remove(id) != null ? 1 : 0;
  }

  @override
  Future<List<Book>> queryBooks({
    String searchQuery = '',
    BookStatus? statusFilter,
    BookSortOption sortBy = BookSortOption.recentlyUpdated,
  }) async {
    return BookQuery.apply(
      await getAllBooks(),
      searchQuery: searchQuery,
      statusFilter: statusFilter,
      sortBy: sortBy,
    );
  }

  @override
  Future<void> deleteAllBooks() async {
    _books.clear();
  }
}

/// Fast in-memory [SessionRepository] for widget tests running inside FakeAsync.
class InMemorySessionRepository implements SessionRepository {
  final Map<int, ReadingSession> _sessions = <int, ReadingSession>{};
  int _nextId = 1;

  @override
  Future<ReadingSession> insertSession(ReadingSession session) async {
    final id = _nextId++;
    final stored = session.copyWith(id: id);
    _sessions[id] = stored;
    return stored;
  }

  @override
  Future<List<ReadingSession>> getSessionsForBook(int bookId) async {
    final list = _sessions.values.where((s) => s.bookId == bookId).toList()
      ..sort((a, b) {
        final cmp = b.sessionDate.compareTo(a.sessionDate);
        return cmp != 0 ? cmp : (b.id ?? 0).compareTo(a.id ?? 0);
      });
    return list;
  }

  @override
  Future<List<ReadingSession>> getAllSessions() async {
    final list = _sessions.values.toList()
      ..sort((a, b) {
        final cmp = b.sessionDate.compareTo(a.sessionDate);
        return cmp != 0 ? cmp : (b.id ?? 0).compareTo(a.id ?? 0);
      });
    return list;
  }

  @override
  Future<List<ReadingSession>> getSessionsInRange(
    int startUtcMillis,
    int endUtcMillis,
  ) async {
    final list = _sessions.values
        .where(
          (s) =>
              s.sessionDate >= startUtcMillis && s.sessionDate <= endUtcMillis,
        )
        .toList()
      ..sort((a, b) {
        final cmp = b.sessionDate.compareTo(a.sessionDate);
        return cmp != 0 ? cmp : (b.id ?? 0).compareTo(a.id ?? 0);
      });
    return list;
  }

  @override
  Future<ReadingSession?> getSessionById(int id) async => _sessions[id];

  @override
  Future<ReadingSession> updateSession(ReadingSession session) async {
    if (session.id == null) {
      throw ArgumentError('Cannot update a ReadingSession without an id.');
    }
    _sessions[session.id!] = session;
    return session;
  }

  @override
  Future<int> deleteSession(int id) async {
    return _sessions.remove(id) != null ? 1 : 0;
  }

  @override
  Future<void> deleteAllSessions() async {
    _sessions.clear();
  }
}

/// Fast in-memory [SettingsRepository] for widget tests.
class InMemorySettingsRepository implements SettingsRepository {
  AppSettings _settings = const AppSettings();

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<AppSettings> resetSettings() async {
    _settings = const AppSettings();
    return _settings;
  }
}

/// Builds an initialized-ready [AppState] backed by in-memory repositories and
/// a [FakeNotificationBackend] for widget tests.
Future<({AppState state, FakeNotificationBackend notifications})>
createWidgetTestAppState({DateTime Function()? nowProvider}) async {
  final notifBackend = FakeNotificationBackend();
  final nowFn = nowProvider ?? () => DateTime(2026, 12, 1, 12, 0);
  final state = AppState(
    trackerService: ReadingTrackerService(
      bookRepository: InMemoryBookRepository(),
      sessionRepository: InMemorySessionRepository(),
      settingsRepository: InMemorySettingsRepository(),
      nowProvider: nowFn,
    ),
    notificationService: NotificationService(
      backend: notifBackend,
      nowProvider: nowFn,
    ),
    nowProvider: nowFn,
  );
  await state.initialize();
  return (state: state, notifications: notifBackend);
}
