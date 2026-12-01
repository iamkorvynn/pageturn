import 'package:material_ui/material_ui.dart';
import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/models/reading_stats.dart';
import 'package:pageturn/models/streak_info.dart';
import 'package:pageturn/services/notification_service.dart';
import 'package:pageturn/services/reading_tracker_service.dart';
import 'package:pageturn/utils/book_query.dart';
import 'package:pageturn/utils/stats_calculator.dart';
import 'package:pageturn/utils/streak_calculator.dart';

/// Application state controller coordinating SQLite persistence, computed
/// stats/streaks, library search/filter/sort, and daily reminder scheduling.
class AppState extends ChangeNotifier {
  AppState({
    required ReadingTrackerService trackerService,
    required NotificationService notificationService,
    DateTime Function()? nowProvider,
  }) : _tracker = trackerService,
       _notifications = notificationService,
       _now = nowProvider ?? DateTime.now;

  final ReadingTrackerService _tracker;
  final NotificationService _notifications;
  final DateTime Function() _now;

  bool _isLoading = true;
  List<Book> _books = const <Book>[];
  List<ReadingSession> _sessions = const <ReadingSession>[];
  AppSettings _settings = const AppSettings();
  ReadingStats _stats = ReadingStats.empty;
  StreakInfo _streak = StreakInfo.empty;

  String _searchQuery = '';
  BookStatus? _statusFilter;
  BookSortOption _sortBy = BookSortOption.recentlyUpdated;

  bool get isLoading => _isLoading;
  List<Book> get books => _books;
  List<ReadingSession> get sessions => _sessions;
  AppSettings get settings => _settings;
  ReadingStats get stats => _stats;
  StreakInfo get streak => _streak;

  String get searchQuery => _searchQuery;
  BookStatus? get statusFilter => _statusFilter;
  BookSortOption get sortBy => _sortBy;

  /// Books filtered and sorted according to the Library controls.
  List<Book> get filteredBooks => BookQuery.apply(
    _books,
    searchQuery: _searchQuery,
    statusFilter: _statusFilter,
    sortBy: _sortBy,
  );

  /// Finds a book in memory by [bookId], or returns null.
  Book? bookById(int bookId) {
    for (final book in _books) {
      if (book.id == bookId) return book;
    }
    return null;
  }

  /// Returns all sessions for [bookId], newest first.
  List<ReadingSession> sessionsForBook(int bookId) =>
      _sessions.where((s) => s.bookId == bookId).toList();

  /// Loads initial data from SQLite and schedules daily reminder if enabled.
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    await _reloadAll();
    if (_settings.reminderEnabled) {
      await _notifications.scheduleDailyReminder(
        hour: _settings.reminderHour,
        minute: _settings.reminderMinute,
        dailyGoal: _settings.dailyPageGoal,
      );
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _reloadAll() async {
    final results = await Future.wait<dynamic>([
      _tracker.getBooks(),
      _tracker.getAllSessions(),
      _tracker.loadSettings(),
    ]);
    _books = results[0] as List<Book>;
    _sessions = results[1] as List<ReadingSession>;
    _settings = results[2] as AppSettings;
    _recomputeDerived();
  }

  void _recomputeDerived() {
    final now = _now();
    _stats = StatsCalculator.compute(
      books: _books,
      sessions: _sessions,
      dailyPageGoal: _settings.dailyPageGoal,
      now: now,
    );
    _streak = StreakCalculator.compute(
      _sessions,
      dailyGoal: _settings.dailyPageGoal,
      now: now,
    );
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(BookStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  void setSortBy(BookSortOption sort) {
    if (_sortBy == sort) return;
    _sortBy = sort;
    notifyListeners();
  }

  /// Adds a new book and refreshes state.
  Future<Book> addBook({
    required String title,
    required String author,
    required int totalPages,
    BookStatus status = BookStatus.wantToRead,
    int? coverColor,
    int? rating,
    String? notes,
  }) async {
    final created = await _tracker.addBook(
      title: title,
      author: author,
      totalPages: totalPages,
      status: status,
      coverColor: coverColor,
      rating: rating,
      notes: notes,
    );
    await _reloadAll();
    notifyListeners();
    return created;
  }

  /// Updates an existing book and refreshes state.
  Future<Book> updateBook(Book book) async {
    final updated = await _tracker.updateBook(book);
    await _reloadAll();
    notifyListeners();
    return updated;
  }

  /// Deletes a book and its sessions, then refreshes state.
  Future<void> deleteBook(int bookId) async {
    await _tracker.deleteBook(bookId);
    await _reloadAll();
    notifyListeners();
  }

  /// Logs a reading session and refreshes books, stats, and streaks.
  Future<Book> logSession({
    required int bookId,
    required DateTime localDate,
    required int pagesRead,
    String? note,
  }) async {
    final result = await _tracker.logSession(
      bookId: bookId,
      localDate: localDate,
      pagesRead: pagesRead,
      note: note,
    );
    await _reloadAll();
    notifyListeners();
    return result.book;
  }

  /// Edits an existing session and refreshes state.
  Future<Book> editSession({
    required ReadingSession session,
    required DateTime localDate,
    required int pagesRead,
    String? note,
  }) async {
    final result = await _tracker.editSession(
      session: session,
      localDate: localDate,
      pagesRead: pagesRead,
      note: note,
    );
    await _reloadAll();
    notifyListeners();
    return result.book;
  }

  /// Deletes a session, recomputing book progress and stats.
  Future<void> deleteSession(int sessionId) async {
    await _tracker.deleteSession(sessionId);
    await _reloadAll();
    notifyListeners();
  }

  /// Updates the daily page goal and reschedules reminder if enabled.
  Future<void> updateDailyPageGoal(int goal) async {
    final next = _settings.copyWith(dailyPageGoal: goal);
    await _tracker.saveSettings(next);
    _settings = next;
    _recomputeDerived();
    if (_settings.reminderEnabled) {
      await _notifications.scheduleDailyReminder(
        hour: _settings.reminderHour,
        minute: _settings.reminderMinute,
        dailyGoal: _settings.dailyPageGoal,
      );
    }
    notifyListeners();
  }

  /// Updates theme preference.
  Future<void> updateThemePreference(AppThemePreference preference) async {
    final next = _settings.copyWith(themePreference: preference);
    await _tracker.saveSettings(next);
    _settings = next;
    notifyListeners();
  }

  /// Toggles daily reminder on/off and returns whether permission/scheduling succeeded.
  Future<bool> setReminderEnabled(bool enabled) async {
    if (enabled) {
      final scheduled = await _notifications.scheduleDailyReminder(
        hour: _settings.reminderHour,
        minute: _settings.reminderMinute,
        dailyGoal: _settings.dailyPageGoal,
      );
      final next = _settings.copyWith(reminderEnabled: scheduled);
      await _tracker.saveSettings(next);
      _settings = next;
      notifyListeners();
      return scheduled;
    } else {
      await _notifications.cancelDailyReminder();
      final next = _settings.copyWith(reminderEnabled: false);
      await _tracker.saveSettings(next);
      _settings = next;
      notifyListeners();
      return true;
    }
  }

  /// Updates the daily reminder time and reschedules if enabled.
  Future<void> updateReminderTime(TimeOfDay time) async {
    final next = _settings.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    await _tracker.saveSettings(next);
    _settings = next;
    if (_settings.reminderEnabled) {
      await _notifications.scheduleDailyReminder(
        hour: _settings.reminderHour,
        minute: _settings.reminderMinute,
        dailyGoal: _settings.dailyPageGoal,
      );
    }
    notifyListeners();
  }

  /// Clears all books, sessions, settings, and cancels scheduled reminders.
  Future<void> clearAllData() async {
    await _notifications.cancelDailyReminder();
    _settings = await _tracker.clearAllData();
    _searchQuery = '';
    _statusFilter = null;
    _sortBy = BookSortOption.recentlyUpdated;
    await _reloadAll();
    notifyListeners();
  }
}
