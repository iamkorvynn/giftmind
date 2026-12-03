import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../utils/app_constants.dart';

/// Manages the local SQLite database lifecycle, schema, and foreign keys.
class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? factory,
    String? customPath,
    this.singleInstance = true,
  })  : _factory = factory ?? databaseFactory,
        _customPath = customPath;

  /// Creates an isolated in-memory database helper for automated tests.
  factory DatabaseHelper.inMemory(DatabaseFactory ffiFactory) {
    return DatabaseHelper(
      factory: ffiFactory,
      customPath: inMemoryDatabasePath,
      singleInstance: false,
    );
  }

  final DatabaseFactory _factory;
  final String? _customPath;
  final bool singleInstance;

  Database? _db;

  /// Returns the opened database instance, creating tables if needed.
  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    final dbPath = _customPath ??
        p.join(await _factory.getDatabasesPath(), AppConstants.databaseName);
    _db = await _factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: AppConstants.databaseVersion,
        singleInstance: singleInstance,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE people (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        birthday_millis INTEGER NOT NULL,
        relationship TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        planned_budget REAL NOT NULL DEFAULT 0.0,
        created_at_millis INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE occasions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        person_id INTEGER REFERENCES people(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        date_millis INTEGER NOT NULL,
        planned_budget REAL NOT NULL DEFAULT 0.0,
        is_auto_birthday INTEGER NOT NULL DEFAULT 0,
        notes TEXT NOT NULL DEFAULT '',
        created_at_millis INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE gift_ideas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        person_id INTEGER NOT NULL REFERENCES people(id) ON DELETE CASCADE,
        occasion_id INTEGER REFERENCES occasions(id) ON DELETE SET NULL,
        title TEXT NOT NULL,
        estimated_price REAL NOT NULL DEFAULT 0.0,
        store_or_link TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'idea',
        given_at_millis INTEGER,
        notes TEXT NOT NULL DEFAULT '',
        created_at_millis INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_occasions_person_id ON occasions(person_id)',
    );
    await db.execute(
      'CREATE INDEX idx_gift_ideas_person_id ON gift_ideas(person_id)',
    );
    await db.execute(
      'CREATE INDEX idx_gift_ideas_occasion_id ON gift_ideas(occasion_id)',
    );
  }

  /// Removes all user records (people, occasions, gift ideas) transactionally.
  Future<void> clearAllUserData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('gift_ideas');
      await txn.delete('occasions');
      await txn.delete('people');
    });
  }

  /// Closes the database handle if open.
  Future<void> close() async {
    final existing = _db;
    if (existing != null && existing.isOpen) {
      await existing.close();
    }
    _db = null;
  }
}
