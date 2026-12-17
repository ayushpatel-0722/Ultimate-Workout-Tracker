import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise.dart';

/// Data access object for `routine_days` and `routine_exercises`.
class RoutineDao {
  RoutineDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<RoutineDay>> getAllDays() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'routine_days',
      orderBy: 'day_of_week ASC',
    );
    return rows.map(RoutineDay.fromMap).toList();
  }

  Future<RoutineDay?> getDayByWeekday(int dayOfWeek) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'routine_days',
      where: 'day_of_week = ?',
      whereArgs: [dayOfWeek],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return RoutineDay.fromMap(rows.first);
  }

  Future<int> updateDay(RoutineDay day) async {
    final db = await _appDatabase.database;
    return db.update(
      'routine_days',
      day.toMap(),
      where: 'id = ?',
      whereArgs: [day.id],
    );
  }

  Future<List<RoutineExercise>> getExercisesForDay(String routineDayId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'routine_exercises',
      where: 'routine_day_id = ?',
      whereArgs: [routineDayId],
      orderBy: 'sort_order ASC',
    );
    return rows.map(RoutineExercise.fromMap).toList();
  }

  Future<void> insertRoutineExercise(RoutineExercise item) async {
    final db = await _appDatabase.database;
    await db.insert(
      'routine_exercises',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateRoutineExercise(RoutineExercise item) async {
    final db = await _appDatabase.database;
    return db.update(
      'routine_exercises',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteRoutineExercise(String id) async {
    final db = await _appDatabase.database;
    return db.delete(
      'routine_exercises',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
