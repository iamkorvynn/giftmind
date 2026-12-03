import 'package:sqflite/sqflite.dart';

import '../models/person.dart';
import 'database_helper.dart';

/// Data access object for `people` records in SQLite.
class PersonDao {
  PersonDao(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<Person> insert(Person person, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    final id = await db.insert('people', person.toMap());
    return person.copyWith(id: id);
  }

  Future<Person?> getById(int id, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    final rows = await db.query(
      'people',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Person.fromMap(rows.first);
  }

  Future<List<Person>> getAll({
    String? searchQuery,
    String? relationshipFilter,
  }) async {
    final db = await _dbHelper.database;
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    final query = searchQuery?.trim() ?? '';
    if (query.isNotEmpty) {
      whereClauses.add('LOWER(name) LIKE ?');
      whereArgs.add('%${query.toLowerCase()}%');
    }

    final rel = relationshipFilter?.trim() ?? '';
    if (rel.isNotEmpty) {
      whereClauses.add('LOWER(relationship) = ?');
      whereArgs.add(rel.toLowerCase());
    }

    final rows = await db.query(
      'people',
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'LOWER(name) ASC',
    );
    return rows.map(Person.fromMap).toList();
  }

  Future<int> update(Person person, {DatabaseExecutor? executor}) async {
    if (person.id == null) {
      throw ArgumentError('Cannot update Person without an id');
    }
    final db = executor ?? await _dbHelper.database;
    return db.update(
      'people',
      person.toMap(),
      where: 'id = ?',
      whereArgs: [person.id],
    );
  }

  Future<int> delete(int id, {DatabaseExecutor? executor}) async {
    final db = executor ?? await _dbHelper.database;
    return db.delete(
      'people',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
