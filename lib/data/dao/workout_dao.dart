import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/dao/workout_history_dao.dart';
import 'package:ultimateworkouttracker/data/dao/workout_timeline_dao.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';

/// Data access object for `workout_sessions`, `exercise_logs`, and `set_logs`.
class WorkoutDao {
  WorkoutDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<WorkoutSession>> getAllSessions() async {
    final db = await _appDatabase.database;
    final rows = await db.query('workout_sessions', orderBy: 'started_at DESC');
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
    return db.transaction((txn) async {
      await txn.rawDelete(
        'DELETE FROM set_logs WHERE exercise_log_id IN (SELECT id FROM exercise_logs WHERE session_id = ?)',
        [id],
      );
      await txn.delete(
        'exercise_logs',
        where: 'session_id = ?',
        whereArgs: [id],
      );
      return txn.delete('workout_sessions', where: 'id = ?', whereArgs: [id]);
    });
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

  Future<void> deleteExerciseLog(String id) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete('set_logs', where: 'exercise_log_id = ?', whereArgs: [id]);
      await txn.delete('exercise_logs', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<List<SetLog>> getSetLogsForExerciseLog(String exerciseLogId) async {
    final db = await _appDatabase.database;
    final exRows = await db.query(
      'exercise_logs',
      columns: ['notes'],
      where: 'id = ?',
      whereArgs: [exerciseLogId],
      limit: 1,
    );
    final metaBySet = exRows.isNotEmpty
        ? _timelineDao.parseSetMeta(exRows.first['notes'] as String?)
        : const <int, Map<String, dynamic>>{};
    final rows = await db.query(
      'set_logs',
      where: 'exercise_log_id = ?',
      whereArgs: [exerciseLogId],
      orderBy: 'set_number ASC',
    );
    return rows.map((r) {
      final raw = SetLog.fromMap(r);
      return raw.withExtraMeta(metaBySet[raw.setNumber]);
    }).toList();
  }

  Future<void> insertSetLog(SetLog setLog) async {
    final db = await _appDatabase.database;
    await db.insert(
      'set_logs',
      setLog.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    if (setLog.toExtraMeta().isNotEmpty) {
      await _upsertSetExtraMeta(db, setLog);
    }
  }

  Future<int> updateSetLog(SetLog setLog) async {
    final db = await _appDatabase.database;
    final count = await db.update(
      'set_logs',
      setLog.toMap(),
      where: 'id = ?',
      whereArgs: [setLog.id],
    );
    await _upsertSetExtraMeta(db, setLog);
    return count;
  }

  Future<void> _upsertSetExtraMeta(DatabaseExecutor db, SetLog setLog) async {
    final exRows = await db.query(
      'exercise_logs',
      columns: ['notes'],
      where: 'id = ?',
      whereArgs: [setLog.exerciseLogId],
      limit: 1,
    );
    if (exRows.isEmpty) return;

    final existingMeta = _timelineDao.parseSetMeta(
      exRows.first['notes'] as String?,
    );
    final merged = <String, dynamic>{
      for (final entry in existingMeta.entries) '${entry.key}': entry.value,
    };
    final extra = setLog.toExtraMeta();
    if (extra.isEmpty) {
      merged.remove('${setLog.setNumber}');
    } else {
      merged['${setLog.setNumber}'] = extra;
    }
    await db.update(
      'exercise_logs',
      {'notes': merged.isEmpty ? null : jsonEncode(merged)},
      where: 'id = ?',
      whereArgs: [setLog.exerciseLogId],
    );
  }

  Future<int> deleteSetLog(String id) async {
    final db = await _appDatabase.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        'set_logs',
        columns: ['exercise_log_id', 'set_number'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      final deleted = await txn.delete(
        'set_logs',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isNotEmpty) {
        final exLogId = rows.first['exercise_log_id'] as String;
        final setNumber = rows.first['set_number'] as int;
        final exRows = await txn.query(
          'exercise_logs',
          columns: ['notes'],
          where: 'id = ?',
          whereArgs: [exLogId],
          limit: 1,
        );
        if (exRows.isNotEmpty) {
          final existingMeta = _timelineDao.parseSetMeta(
            exRows.first['notes'] as String?,
          );
          if (existingMeta.containsKey(setNumber)) {
            final merged = <String, dynamic>{
              for (final e in existingMeta.entries)
                if (e.key != setNumber) '${e.key}': e.value,
            };
            await txn.update(
              'exercise_logs',
              {'notes': merged.isEmpty ? null : jsonEncode(merged)},
              where: 'id = ?',
              whereArgs: [exLogId],
            );
          }
        }
      }
      return deleted;
    });
  }

  /// Read-only query returning working (non-warmup, non-empty) sets for
  /// [exerciseId] joined with `exercise_logs` and `workout_sessions`.
  Future<List<Map<String, Object?>>> getWorkingSetsForExercise(
    String exerciseId,
  ) async {
    final db = await _appDatabase.database;
    return db.rawQuery(
      '''
      SELECT
        sl.id AS set_id,
        sl.set_number,
        sl.weight_kg,
        sl.reps,
        sl.is_warmup,
        sl.is_completed,
        ws.id AS session_id,
        ws.started_at
      FROM set_logs sl
      INNER JOIN exercise_logs el ON el.id = sl.exercise_log_id
      INNER JOIN workout_sessions ws ON ws.id = el.session_id
      WHERE el.exercise_id = ?
        AND ws.completed_at IS NOT NULL
        AND sl.is_warmup = 0
        AND (sl.weight_kg > 0 OR sl.reps > 0)
      ORDER BY ws.started_at ASC, sl.set_number ASC
      ''',
      [exerciseId],
    );
  }

  // ==================== HISTORY QUERIES (SCREEN 5) ====================

  late final WorkoutTimelineDao _timelineDao = WorkoutTimelineDao(_appDatabase);
  late final WorkoutHistoryDao _historyDao = WorkoutHistoryDao(
    _appDatabase,
    _timelineDao,
  );

  Future<List<SessionSummary>> getSessions(
    HistoryFilter filter, {
    int limit = 30,
    int offset = 0,
  }) => _historyDao.getSessions(filter, limit: limit, offset: offset);

  Future<int> countSessions(HistoryFilter filter) =>
      _historyDao.countSessions(filter);

  Future<Set<DateTime>> getSessionDates(DateTime month) =>
      _historyDao.getSessionDates(month);

  Future<List<SessionSummary>> getSessionsForDate(DateTime date) =>
      _historyDao.getSessionsForDate(date);

  Future<StreakInfo> getStreak({DateTime? todayOverride}) =>
      _historyDao.getStreak(todayOverride: todayOverride);

  Future<List<StreakWeekDay>> getStreakWeekDays({DateTime? todayOverride}) =>
      _historyDao.getStreakWeekDays(todayOverride: todayOverride);

  Future<SessionDetail?> getSessionDetail(String sessionId) =>
      _historyDao.getSessionDetail(sessionId);

  Future<void> saveSessionEdits({
    required String sessionId,
    required DateTime startedAt,
    required DateTime completedAt,
    required String? notes,
    required List<LoggedExercise> exercises,
    required Set<String> deletedSetIds,
  }) => _historyDao.saveSessionEdits(
    sessionId: sessionId,
    startedAt: startedAt,
    completedAt: completedAt,
    notes: notes,
    exercises: exercises,
    deletedSetIds: deletedSetIds,
  );

  Future<({List<TimelinePoint> points, Set<TimelineMetric> availableMetrics})>
  getExerciseTimeline(
    Exercise exercise,
    TimelineMetric metric,
    ProgressRange range, {
    WeightUnit unit = WeightUnit.kg,
  }) => _timelineDao.getExerciseTimeline(exercise, metric, range, unit: unit);

  Future<List<TimelineSession>> getExerciseSessions(
    Exercise exercise, {
    WeightUnit unit = WeightUnit.kg,
  }) => _timelineDao.getExerciseSessions(exercise, unit: unit);

  Future<List<({String id, String name, String categoryName})>>
  searchExerciseNames(String query) => _timelineDao.searchExerciseNames(query);

  /// Returns the working sets from the most recent finished session strictly
  /// before [before] that logged [exerciseId]. Empty list if none exists.
  Future<List<SetLog>> getLastExerciseSets(
    String exerciseId, {
    required DateTime before,
  }) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery('''
      SELECT el.id AS exercise_log_id, el.notes AS ex_notes
      FROM exercise_logs el
      JOIN workout_sessions ws ON ws.id = el.session_id
      WHERE el.exercise_id = ?
        AND ws.completed_at IS NOT NULL
        AND ws.started_at < ?
      ORDER BY ws.started_at DESC
      LIMIT 1
    ''', [exerciseId, before.millisecondsSinceEpoch]);
    if (rows.isEmpty) return const [];
    final exLogId = rows.first['exercise_log_id']! as String;
    final metaBySet = _timelineDao.parseSetMeta(
      rows.first['ex_notes'] as String?,
    );
    final setRows = await db.query(
      'set_logs',
      where: 'exercise_log_id = ? AND is_warmup = 0',
      whereArgs: [exLogId],
      orderBy: 'set_number ASC',
    );
    return setRows.map((r) {
      final raw = SetLog.fromMap(r);
      return raw.withExtraMeta(metaBySet[raw.setNumber]);
    }).toList();
  }
}
