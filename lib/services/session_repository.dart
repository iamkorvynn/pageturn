import 'package:pageturn/models/reading_session.dart';
import 'package:pageturn/services/database_helper.dart';

/// Persistence repository for [ReadingSession] records in local SQLite.
class SessionRepository {
  SessionRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Inserts a [session] and returns it with its generated SQLite `id`.
  Future<ReadingSession> insertSession(ReadingSession session) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseHelper.tableSessions,
      session.copyWith(id: null).toMap(),
    );
    return session.copyWith(id: id);
  }

  /// Fetches all sessions for [bookId], newest first.
  Future<List<ReadingSession>> getSessionsForBook(int bookId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSessions,
      where: 'book_id = ?',
      whereArgs: [bookId],
      orderBy: 'session_date DESC, id DESC',
    );
    return rows.map(ReadingSession.fromMap).toList();
  }

  /// Fetches all sessions across all books, newest first.
  Future<List<ReadingSession>> getAllSessions() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSessions,
      orderBy: 'session_date DESC, id DESC',
    );
    return rows.map(ReadingSession.fromMap).toList();
  }

  /// Fetches sessions whose UTC `session_date` lies within
  /// `[startUtcMillis, endUtcMillis]` inclusive.
  Future<List<ReadingSession>> getSessionsInRange(
    int startUtcMillis,
    int endUtcMillis,
  ) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSessions,
      where: 'session_date >= ? AND session_date <= ?',
      whereArgs: [startUtcMillis, endUtcMillis],
      orderBy: 'session_date DESC, id DESC',
    );
    return rows.map(ReadingSession.fromMap).toList();
  }

  /// Fetches a single session by [id], or `null` if not found.
  Future<ReadingSession?> getSessionById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseHelper.tableSessions,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ReadingSession.fromMap(rows.first);
  }

  /// Updates an existing [session].
  Future<ReadingSession> updateSession(ReadingSession session) async {
    if (session.id == null) {
      throw ArgumentError('Cannot update a ReadingSession without an id.');
    }
    final db = await _dbHelper.database;
    await db.update(
      DatabaseHelper.tableSessions,
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
    return session;
  }

  /// Deletes a session by [id].
  Future<int> deleteSession(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseHelper.tableSessions,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Deletes all reading sessions.
  Future<void> deleteAllSessions() async {
    final db = await _dbHelper.database;
    await db.delete(DatabaseHelper.tableSessions);
  }
}
