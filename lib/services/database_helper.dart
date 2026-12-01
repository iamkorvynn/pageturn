import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// SQLite schema and connection manager for PageTurn.
class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? databaseFactory,
    String? customPath,
  }) : _databaseFactory = databaseFactory,
       _customPath = customPath;

  static const String databaseName = 'pageturn.db';
  static const int databaseVersion = 1;

  static const String tableBooks = 'books';
  static const String tableSessions = 'reading_sessions';
  static const String tableSettings = 'app_settings';

  final DatabaseFactory? _databaseFactory;
  final String? _customPath;

  Database? _database;

  /// Returns an open SQLite [Database], creating tables on first launch.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final factory = _databaseFactory ?? databaseFactory;
    final dbPath =
        _customPath ?? p.join(await factory.getDatabasesPath(), databaseName);

    return factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createSchema(db);
        },
      ),
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $tableBooks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        total_pages INTEGER NOT NULL,
        current_page INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL,
        cover_color INTEGER,
        rating INTEGER,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        started_at INTEGER,
        finished_at INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id INTEGER NOT NULL,
        session_date INTEGER NOT NULL,
        pages_read INTEGER NOT NULL,
        note TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (book_id) REFERENCES $tableBooks (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSettings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_sessions_book_id ON $tableSessions (book_id)',
    );
    await db.execute(
      'CREATE INDEX idx_sessions_date ON $tableSessions (session_date)',
    );
    await db.execute(
      'CREATE INDEX idx_books_updated_at ON $tableBooks (updated_at)',
    );
  }

  /// Closes the open SQLite database connection if any.
  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
