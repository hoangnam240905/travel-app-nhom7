import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/destination_model.dart';

class LocalDatabaseService {
  LocalDatabaseService._();

  static final LocalDatabaseService instance = LocalDatabaseService._();

  static const _databaseName = 'vietnam_travel_guide.db';
  static const _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE search_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        keyword TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recent_destinations (
        destination_id TEXT PRIMARY KEY,
        name TEXT,
        province TEXT,
        image_url TEXT,
        viewed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cached_destinations (
        destination_id TEXT PRIMARY KEY,
        name TEXT,
        province TEXT,
        category TEXT,
        image_url TEXT,
        rating REAL,
        cached_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> insertSearchHistory(String keyword) async {
    final normalizedKeyword = keyword.trim();
    if (normalizedKeyword.isEmpty) return;

    final db = await database;
    await db.delete(
      'search_history',
      where: 'LOWER(keyword) = ?',
      whereArgs: [normalizedKeyword.toLowerCase()],
    );
    await db.insert('search_history', {
      'keyword': normalizedKeyword,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<String>> getSearchHistory() async {
    final db = await database;
    final rows = await db.query(
      'search_history',
      orderBy: 'created_at DESC',
      limit: 10,
    );
    return rows.map((row) => (row['keyword'] ?? '').toString()).toList();
  }

  Future<void> clearSearchHistory() async {
    final db = await database;
    await db.delete('search_history');
  }

  Future<void> deleteSearchHistory(String keyword) async {
    final db = await database;
    await db.delete(
      'search_history',
      where: 'LOWER(keyword) = ?',
      whereArgs: [keyword.trim().toLowerCase()],
    );
  }

  Future<void> saveRecentDestination(DestinationModel destination) async {
    if (destination.id.isEmpty) return;

    final db = await database;
    await db.insert('recent_destinations', {
      'destination_id': destination.id,
      'name': destination.name,
      'province': destination.province,
      'image_url': destination.imageUrl,
      'viewed_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getRecentDestinations() async {
    final db = await database;
    return db.query(
      'recent_destinations',
      orderBy: 'viewed_at DESC',
      limit: 10,
    );
  }

  Future<void> clearRecentDestinations() async {
    final db = await database;
    await db.delete('recent_destinations');
  }

  Future<void> cacheDestinations(List<DestinationModel> destinations) async {
    final db = await database;
    final batch = db.batch();
    final cachedAt = DateTime.now().toIso8601String();

    for (final destination in destinations) {
      if (destination.id.isEmpty) continue;
      batch.insert('cached_destinations', {
        'destination_id': destination.id,
        'name': destination.name,
        'province': destination.province,
        'category': destination.category,
        'image_url': destination.imageUrl,
        'rating': destination.rating,
        'cached_at': cachedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedDestinations() async {
    final db = await database;
    return db.query('cached_destinations', orderBy: 'cached_at DESC');
  }
}
