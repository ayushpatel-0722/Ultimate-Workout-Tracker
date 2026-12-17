import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';

/// Data access object for `workout_sessions`, `exercise_logs`, and `set_logs`.
class WorkoutDao {
  WorkoutDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<WorkoutSession>> getAllSessions() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'workout_sessions',
      orderBy: 'started_at DESC',
    );
    return rows.map(WorkoutSession.fromMap).toList();
  }

  Future<WorkoutSession?> getSessionById(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'workout_sessions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return WorkoutSession.fromMap(rows.first);
  }

  Future<void> insertSession(WorkoutSession session) async {
    final db = await _appDatabase.database;
    await db.insert(
      'workout_sessions',
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateSession(WorkoutSession session) async {
    final db = await _appDatabase.database;
    return db.update(
      'workout_sessions',
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<int> deleteSession(String id) async {
    final db = await _appDatabase.database;
    return db.delete(
      'workout_sessions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<ExerciseLog>> getExerciseLogsForSession(String sessionId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'exercise_logs',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'sort_order ASC',
    );
    return rows.map(ExerciseLog.fromMap).toList();
  }

  Future<void> insertExerciseLog(ExerciseLog log) async {
    final db = await _appDatabase.database;
    await db.insert(
      'exercise_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateExerciseLog(ExerciseLog log) async {
    final db = await _appDatabase.database;
    return db.update(
      'exercise_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<List<SetLog>> getSetLogsForExerciseLog(String exerciseLogId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'set_logs',
      where: 'exercise_log_id = ?',
      whereArgs: [exerciseLogId],
      orderBy: 'set_number ASC',
    );
    return rows.map(SetLog.fromMap).toList();
  }

  Future<void> insertSetLog(SetLog setLog) async {
    final db = await _appDatabase.database;
    await db.insert(
      'set_logs',
      setLog.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateSetLog(SetLog setLog) async {
    final db = await _appDatabase.database;
    return db.update(
      'set_logs',
      setLog.toMap(),
      where: 'id = ?',
      whereArgs: [setLog.id],
    );
  }

  Future<int> deleteSetLog(String id) async {
    final db = await _appDatabase.database;
    return db.delete(
      'set_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
