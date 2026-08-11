import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import 'seed_data.dart';

class AppDatabase {
  AppDatabase({DatabaseFactory? databaseFactory, String? databasePath})
    : _factory = databaseFactory ?? sqflite.databaseFactory,
      _databasePath = databasePath;

  final DatabaseFactory _factory;
  final String? _databasePath;
  Database? _database;

  Future<Database> get database async {
    final current = _database;
    if (current != null) return current;
    return initialize();
  }

  Future<Database> initialize() async {
    if (_database != null) return _database!;

    final path =
        _databasePath ??
        p.join(await _factory.getDatabasesPath(), 'zikirmatik.db');
    _database = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createSchema,
        onOpen: _seedIfEmpty,
      ),
    );
    return _database!;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      )
    ''');
    await db.execute('''
      CREATE TABLE dhikrs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        target_count INTEGER NOT NULL CHECK(target_count > 0),
        current_count INTEGER NOT NULL DEFAULT 0 CHECK(current_count >= 0),
        category_id INTEGER NOT NULL,
        arabic_text TEXT NOT NULL DEFAULT '',
        transliteration TEXT NOT NULL DEFAULT '',
        meaning TEXT NOT NULL DEFAULT '',
        FOREIGN KEY(category_id) REFERENCES categories(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY CHECK(id = 1),
        is_premium INTEGER NOT NULL DEFAULT 0 CHECK(is_premium IN (0, 1)),
        theme_id INTEGER NOT NULL DEFAULT 0,
        night_mode INTEGER NOT NULL DEFAULT 0 CHECK(night_mode IN (0, 1))
      )
    ''');
  }

  Future<void> _seedIfEmpty(Database db) async {
    final categoryCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM categories'),
        ) ??
        0;
    final dhikrCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM dhikrs'),
        ) ??
        0;

    await db.transaction((txn) async {
      if (categoryCount == 0) {
        for (final category in seedCategories) {
          await txn.insert('categories', category);
        }
      }
      if (dhikrCount == 0) {
        for (final dhikr in seedDhikrs) {
          await txn.insert('dhikrs', dhikr);
        }
      }
      await txn.insert('settings', const {
        'id': 1,
        'is_premium': 0,
        'theme_id': 0,
        'night_mode': 0,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
