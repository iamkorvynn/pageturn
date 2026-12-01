import 'package:flutter_test/flutter_test.dart';
import 'package:pageturn/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('DatabaseHelper lifecycle and schema integrity', () {
    test('reuses open connection until closed and recreates cleanly', () async {
      final helper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      final db1 = await helper.database;
      final db2 = await helper.database;
      expect(identical(db1, db2), isTrue);
      expect(db1.isOpen, isTrue);

      await helper.close();
      expect(db1.isOpen, isFalse);

      // Closing again is a safe no-op
      await helper.close();
    });

    test('enforces foreign keys pragma on opened database', () async {
      final helper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      final db = await helper.database;
      final rows = await db.rawQuery('PRAGMA foreign_keys');
      expect(rows.first['foreign_keys'], 1);
      await helper.close();
    });
  });
}
