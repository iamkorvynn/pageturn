import 'package:pageturn/models/app_settings.dart';
import 'package:pageturn/models/book.dart';
import 'package:pageturn/models/book_status.dart';
import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/services/book_repository.dart';
import 'package:pageturn/services/session_repository.dart';
import 'package:pageturn/services/settings_repository.dart';
import 'package:pageturn/utils/date_utils_helper.dart';

/// Domain service coordinating books, reading sessions, progress clamping,
/// finish-date tracking, and local settings.
class ReadingTrackerService {
  ReadingTrackerService({
    required BookRepository bookRepository,
    required SessionRepository sessionRepository,
    required SettingsRepository settingsRepository,
    DateTime Function()? nowProvider,
  }) : _bookRepo = bookRepository,
       _sessionRepo = sessionRepository,
       _settingsRepo = settingsRepository,
       _now = nowProvider ?? DateTime.now;

  final BookRepository _bookRepo;
  final SessionRepository _sessionRepo;
  final SettingsRepository _settingsRepo;
  final DateTime Function() _now;

  /// Loads all books from SQLite.
  Future<List<Book>> getBooks() => _bookRepo.getAllBooks();

  /// Loads a single book by [bookId].
  Future<Book?> getBook(int bookId) => _bookRepo.getBookById(bookId);

  /// Loads all sessions across all books.
  Future<List<ReadingSession>> getAllSessions() =>
      _sessionRepo.getAllSessions();

  /// Loads sessions for a specific [bookId].
  Future<List<ReadingSession>> getSessionsForBook(int bookId) =>
      _sessionRepo.getSessionsForBook(bookId);

  /// Loads persisted settings.
  Future<AppSettings> loadSettings() => _settingsRepo.loadSettings();

  /// Persists updated settings.
  Future<void> saveSettings(AppSettings settings) =>
      _settingsRepo.saveSettings(settings);

  /// Creates and stores a new book.
  Future<Book> addBook({
    required String title,
    required String author,
    required int totalPages,
    BookStatus status = BookStatus.wantToRead,
    int? coverColor,
    int? rating,
    String? notes,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedAuthor = author.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError('Title cannot be empty.');
    }
    if (trimmedAuthor.isEmpty) {
      throw ArgumentError('Author cannot be empty.');
    }
    if (totalPages <= 0) {
      throw ArgumentError('Total pages must be greater than zero.');
    }

    final nowMillis = DateUtilsHelper.toUtcMillis(_now());
    final normalizedNotes = notes?.trim();
    final book = Book(
      title: trimmedTitle,
      author: trimmedAuthor,
      totalPages: totalPages,
      currentPage: 0,
      status: status,
      coverColor: coverColor,
      rating: rating?.clamp(1, 5),
      notes: (normalizedNotes == null || normalizedNotes.isEmpty)
          ? null
          : normalizedNotes,
      createdAt: nowMillis,
      updatedAt: nowMillis,
      startedAt: status == BookStatus.reading ? nowMillis : null,
      finishedAt: status == BookStatus.finished ? nowMillis : null,
    );
    return _bookRepo.insertBook(book);
  }

  /// Updates book metadata, clamping `currentPage` to `totalPages` and
  /// updating status/finish timestamps consistently.
  Future<Book> updateBook(Book book) async {
    if (book.id == null) {
      throw ArgumentError('Cannot update a book without an id.');
    }
    final trimmedTitle = book.title.trim();
    final trimmedAuthor = book.author.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError('Title cannot be empty.');
    }
    if (trimmedAuthor.isEmpty) {
      throw ArgumentError('Author cannot be empty.');
    }
    if (book.totalPages <= 0) {
      throw ArgumentError('Total pages must be greater than zero.');
    }

    final nowMillis = DateUtilsHelper.toUtcMillis(_now());
    final clampedPage = book.currentPage.clamp(0, book.totalPages);
    var nextStatus = book.status;
    var nextStartedAt = book.startedAt;
    var nextFinishedAt = book.finishedAt;

    if (clampedPage >= book.totalPages &&
        nextStatus != BookStatus.didNotFinish) {
      nextStatus = BookStatus.finished;
      nextFinishedAt ??= nowMillis;
    } else if (nextStatus == BookStatus.finished) {
      nextFinishedAt ??= nowMillis;
    } else {
      nextFinishedAt = null;
    }

    if (nextStatus == BookStatus.reading) {
      nextStartedAt ??= nowMillis;
    }

    final normalizedNotes = book.notes?.trim();
    final updated = book.copyWith(
      title: trimmedTitle,
      author: trimmedAuthor,
      currentPage: clampedPage,
      status: nextStatus,
      rating: book.rating?.clamp(1, 5),
      notes: (normalizedNotes == null || normalizedNotes.isEmpty)
          ? null
          : normalizedNotes,
      updatedAt: nowMillis,
      startedAt: nextStartedAt,
      finishedAt: nextFinishedAt,
    );
    return _bookRepo.updateBook(updated);
  }

  /// Deletes a book and all its associated sessions.
  Future<void> deleteBook(int bookId) async {
    await _bookRepo.deleteBook(bookId);
  }

  /// Logs a new reading session for [bookId], advances current page (clamped
  /// to `totalPages`), and marks the book Finished if total pages are reached.
  Future<({ReadingSession session, Book book})> logSession({
    required int bookId,
    required DateTime localDate,
    required int pagesRead,
    String? note,
  }) async {
    if (pagesRead <= 0) {
      throw ArgumentError('Pages read must be greater than zero.');
    }
    final book = await _bookRepo.getBookById(bookId);
    if (book == null) {
      throw StateError('Book $bookId not found.');
    }

    final nowMillis = DateUtilsHelper.toUtcMillis(_now());
    final sessionMillis = DateUtilsHelper.toUtcMillisForLocalDate(localDate);
    final normalizedNote = note?.trim();

    final session = await _sessionRepo.insertSession(
      ReadingSession(
        bookId: bookId,
        sessionDate: sessionMillis,
        pagesRead: pagesRead,
        note: (normalizedNote == null || normalizedNote.isEmpty)
            ? null
            : normalizedNote,
        createdAt: nowMillis,
      ),
    );

    final updatedBook = await _recomputeBookProgress(
      bookId,
      nowMillis: nowMillis,
    );
    return (session: session, book: updatedBook);
  }

  /// Updates an existing session and recomputes its book's current page and status.
  Future<({ReadingSession session, Book book})> editSession({
    required ReadingSession session,
    required DateTime localDate,
    required int pagesRead,
    String? note,
  }) async {
    if (session.id == null) {
      throw ArgumentError('Cannot edit a session without an id.');
    }
    if (pagesRead <= 0) {
      throw ArgumentError('Pages read must be greater than zero.');
    }

    final nowMillis = DateUtilsHelper.toUtcMillis(_now());
    final sessionMillis = DateUtilsHelper.toUtcMillisForLocalDate(localDate);
    final normalizedNote = note?.trim();

    final updatedSession = await _sessionRepo.updateSession(
      session.copyWith(
        sessionDate: sessionMillis,
        pagesRead: pagesRead,
        note: (normalizedNote == null || normalizedNote.isEmpty)
            ? null
            : normalizedNote,
      ),
    );

    final updatedBook = await _recomputeBookProgress(
      updatedSession.bookId,
      nowMillis: nowMillis,
    );
    return (session: updatedSession, book: updatedBook);
  }

  /// Deletes a session by [sessionId] and recomputes the book's current page
  /// from the remaining sessions.
  Future<Book?> deleteSession(int sessionId) async {
    final existing = await _sessionRepo.getSessionById(sessionId);
    if (existing == null) return null;

    await _sessionRepo.deleteSession(sessionId);
    final nowMillis = DateUtilsHelper.toUtcMillis(_now());
    return _recomputeBookProgress(existing.bookId, nowMillis: nowMillis);
  }

  Future<Book> _recomputeBookProgress(
    int bookId, {
    required int nowMillis,
  }) async {
    final book = await _bookRepo.getBookById(bookId);
    if (book == null) {
      throw StateError('Book $bookId not found during recomputation.');
    }

    final remaining = await _sessionRepo.getSessionsForBook(bookId);
    var totalLogged = 0;
    int? earliestSessionDate;
    int? latestSessionDate;

    for (final s in remaining) {
      if (s.pagesRead > 0) {
        totalLogged += s.pagesRead;
      }
      if (earliestSessionDate == null || s.sessionDate < earliestSessionDate) {
        earliestSessionDate = s.sessionDate;
      }
      if (latestSessionDate == null || s.sessionDate > latestSessionDate) {
        latestSessionDate = s.sessionDate;
      }
    }

    final clampedCurrent = totalLogged.clamp(0, book.totalPages);
    var nextStatus = book.status;
    var nextStartedAt = book.startedAt ?? earliestSessionDate;
    var nextFinishedAt = book.finishedAt;

    if (clampedCurrent >= book.totalPages && book.totalPages > 0) {
      nextStatus = BookStatus.finished;
      nextStartedAt ??= nowMillis;
      nextFinishedAt ??= latestSessionDate ?? nowMillis;
    } else {
      if (book.status == BookStatus.finished) {
        nextStatus = clampedCurrent > 0
            ? BookStatus.reading
            : BookStatus.wantToRead;
        nextFinishedAt = null;
      } else if (book.status == BookStatus.wantToRead && clampedCurrent > 0) {
        nextStatus = BookStatus.reading;
        nextStartedAt ??= earliestSessionDate ?? nowMillis;
      }
    }

    final updated = book.copyWith(
      currentPage: clampedCurrent,
      status: nextStatus,
      startedAt: nextStartedAt,
      finishedAt: nextFinishedAt,
      updatedAt: nowMillis,
    );
    return _bookRepo.updateBook(updated);
  }

  /// Clears all books, reading sessions, and resets settings to defaults.
  Future<AppSettings> clearAllData() async {
    await _sessionRepo.deleteAllSessions();
    await _bookRepo.deleteAllBooks();
    return _settingsRepo.resetSettings();
  }
}
