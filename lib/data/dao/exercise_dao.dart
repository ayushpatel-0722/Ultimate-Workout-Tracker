import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';

/// Data access object for the `exercises` table.
class ExerciseDao {
  ExerciseDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<Exercise>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query('exercises', orderBy: 'name ASC');
    return rows.map(Exercise.fromMap).toList();
  }

  Future<List<Exercise>> getByCategory(String categoryId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'exercises',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'name ASC',
    );
    return rows.map(Exercise.fromMap).toList();
  }

  Future<Exercise?> getById(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Exercise.fromMap(rows.first);
  }

  Future<void> insert(Exercise exercise) async {
    final db = await _appDatabase.database;
    await db.insert(
      'exercises',
      exercise.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> update(Exercise exercise) async {
    final db = await _appDatabase.database;
    return db.update(
      'exercises',
      exercise.toMap(),
      where: 'id = ?',
      whereArgs: [exercise.id],
    );
  }

  Future<int> delete(String id) async {
    final db = await _appDatabase.database;
    return db.delete(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
