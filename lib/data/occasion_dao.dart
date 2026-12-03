import 'package:sqflite/sqflite.dart';

import '../models/occasion.dart';
import '../models/occasion_type.dart';
import 'database_helper.dart';

/// Data access object for `occasions` records in SQLite.
class OccasionDao {
  OccasionDao(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<Occasion> insert(Occasion occasion, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    final id = await db.insert('occasions', occasion.toMap());
    return occasion.copyWith(id: id);
  }

  Future<Occasion?> getById(int id, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    final rows = await db.query(
      'occasions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Occasion.fromMap(rows.first);
  }

  Future<Occasion?> getAutoBirthdayForPerson(
    int personId, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _dbHelper.database;
    final rows = await db.query(
      'occasions',
      where: 'person_id = ? AND is_auto_birthday = 1',
      whereArgs: [personId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Occasion.fromMap(rows.first);
  }

  Future<List<Occasion>> getAll({OccasionType? typeFilter}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'occasions',
      where: typeFilter != null ? 'type = ?' : null,
      whereArgs: typeFilter != null ? [typeFilter.key] : null,
      orderBy: 'date_millis ASC, LOWER(title) ASC',
    );
    return rows.map(Occasion.fromMap).toList();
  }

  Future<List<Occasion>> getForPerson(int personId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'occasions',
      where: 'person_id = ?',
      whereArgs: [personId],
      orderBy: 'is_auto_birthday DESC, LOWER(title) ASC',
    );
    return rows.map(Occasion.fromMap).toList();
  }

  Future<int> update(Occasion occasion, {DatabaseExecutor? executor}) async {
    if (occasion.id == null) {
      throw ArgumentError('Cannot update Occasion without an id');
    }
    final db = executor ?? await _dbHelper.database;
    return db.update(
      'occasions',
      occasion.toMap(),
      where: 'id = ?',
      whereArgs: [occasion.id],
    );
  }

  Future<int> delete(int id, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    return db.delete(
      'occasions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteForPerson(
    int personId, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _dbHelper.database;
    return db.delete(
      'occasions',
      where: 'person_id = ?',
      whereArgs: [personId],
    );
  }
}
