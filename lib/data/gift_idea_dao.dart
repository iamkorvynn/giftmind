import 'package:sqflite/sqflite.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import 'database_helper.dart';

/// Data access object for `gift_ideas` records in SQLite.
class GiftIdeaDao {
  GiftIdeaDao(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<GiftIdea> insert(GiftIdea gift, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    final id = await db.insert('gift_ideas', gift.toMap());
    return gift.copyWith(id: id);
  }

  Future<GiftIdea?> getById(int id, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    final rows = await db.query(
      'gift_ideas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GiftIdea.fromMap(rows.first);
  }

  Future<List<GiftIdea>> getAll({
    int? personId,
    int? occasionId,
    GiftStatus? statusFilter,
    String? searchQuery,
  }) async {
    final db = await _dbHelper.database;
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    if (personId != null) {
      whereClauses.add('person_id = ?');
      whereArgs.add(personId);
    }
    if (occasionId != null) {
      whereClauses.add('occasion_id = ?');
      whereArgs.add(occasionId);
    }
    if (statusFilter != null) {
      whereClauses.add('status = ?');
      whereArgs.add(statusFilter.key);
    }
    final query = searchQuery?.trim() ?? '';
    if (query.isNotEmpty) {
      final like = '%${query.toLowerCase()}%';
      whereClauses.add(
        '(LOWER(title) LIKE ? OR LOWER(store_or_link) LIKE ? OR LOWER(notes) LIKE ?)',
      );
      whereArgs.addAll([like, like, like]);
    }

    final rows = await db.query(
      'gift_ideas',
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'created_at_millis DESC, id DESC',
    );
    return rows.map(GiftIdea.fromMap).toList();
  }

  Future<int> update(GiftIdea gift, {DatabaseExecutor? executor}) async {
    if (gift.id == null) {
      throw ArgumentError('Cannot update GiftIdea without an id');
    }
    final db = executor ?? await _dbHelper.database;
    return db.update(
      'gift_ideas',
      gift.toMap(),
      where: 'id = ?',
      whereArgs: [gift.id],
    );
  }

  Future<int> delete(int id, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    return db.delete(
      'gift_ideas',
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
      'gift_ideas',
      where: 'person_id = ?',
      whereArgs: [personId],
    );
  }
}
