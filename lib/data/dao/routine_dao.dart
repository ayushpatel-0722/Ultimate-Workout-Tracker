import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/seed/routine_templates.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:uuid/uuid.dart';

/// Data access object for `routine_days` and `routine_exercises`.
class RoutineDao {
  RoutineDao(this._appDatabase);

  final AppDatabase _appDatabase;
  static const Uuid _uuid = Uuid();

  Future<List<RoutineDay>> getAllDays() async {
    final db = await _appDatabase.database;
    final rows = await db.query('routine_days', orderBy: 'day_of_week ASC');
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

  /// Alias matching Screen 2 specification.
  Future<RoutineDay?> getDay(int weekday) => getDayByWeekday(weekday);

  Future<int> updateDay(RoutineDay day) async {
    final db = await _appDatabase.database;
    return db.update(
      'routine_days',
      day.toMap(),
      where: 'id = ?',
      whereArgs: [day.id],
    );
  }

  Future<void> updateSubtitle(String dayId, String subtitle) async {
    final db = await _appDatabase.database;
    await db.update(
      'routine_days',
      {
        'name': subtitle.trim(),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [dayId],
    );
  }

  Future<void> setRestDay(String dayId, bool isRestDay) async {
    final db = await _appDatabase.database;
    await db.update(
      'routine_days',
      {
        'is_rest_day': isRestDay ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [dayId],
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

  /// Joins `routine_exercises` with `exercises` and `categories`,
  /// including archived exercises so they remain visible with an Archived pill.
  Future<List<RoutineExerciseItem>> getDayExercises(String dayId) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        re.id,
        re.routine_day_id,
        re.exercise_id,
        re.sort_order,
        re.target_sets,
        re.target_reps,
        re.rest_seconds,
        e.name AS exercise_name,
        e.category_id,
        e.notes AS exercise_notes,
        c.name AS category_name,
        c.icon_name AS category_icon_name
      FROM routine_exercises re
      INNER JOIN exercises e ON e.id = re.exercise_id
      INNER JOIN categories c ON c.id = e.category_id
      WHERE re.routine_day_id = ?
      ORDER BY re.sort_order ASC
      ''',
      [dayId],
    );
    return rows.map(RoutineExerciseItem.fromMap).toList();
  }

  Future<void> insertRoutineExercise(RoutineExercise item) async {
    final db = await _appDatabase.database;
    await db.insert(
      'routine_exercises',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Appends exercises to [dayId] starting at max(sort_order)+1.
  /// Enforces uniqueness per day: exercises already in [dayId] are skipped.
  Future<int> addExercises(
    String dayId,
    List<({String exerciseId, int sets})> items,
  ) async {
    if (items.isEmpty) return 0;
    final db = await _appDatabase.database;
    var added = 0;

    await db.transaction((txn) async {
      final existingRows = await txn.query(
        'routine_exercises',
        columns: ['exercise_id', 'sort_order'],
        where: 'routine_day_id = ?',
        whereArgs: [dayId],
      );

      final existingIds = <String>{};
      var maxSortOrder = -1;
      for (final row in existingRows) {
        existingIds.add(row['exercise_id']! as String);
        final pos = row['sort_order']! as int;
        if (pos > maxSortOrder) maxSortOrder = pos;
      }

      var nextPos = maxSortOrder + 1;
      for (final item in items) {
        if (existingIds.contains(item.exerciseId)) continue;
        existingIds.add(item.exerciseId);

        await txn.insert('routine_exercises', {
          'id': _uuid.v4(),
          'routine_day_id': dayId,
          'exercise_id': item.exerciseId,
          'sort_order': nextPos++,
          'target_sets': item.sets.clamp(1, 10),
          'target_reps': 10,
          'rest_seconds': null,
        }, conflictAlgorithm: ConflictAlgorithm.abort);
        added++;
      }
    });

    return added;
  }

  /// Restores a previously removed [RoutineExercise] at its original [sortOrder].
  Future<void> restoreExercise(RoutineExercise item) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      final existing = await txn.query(
        'routine_exercises',
        columns: ['id'],
        where: 'routine_day_id = ? AND exercise_id = ?',
        whereArgs: [item.routineDayId, item.exerciseId],
        limit: 1,
      );
      if (existing.isNotEmpty) return;

      await txn.insert(
        'routine_exercises',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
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

  Future<int> updateTargetSets(String id, int sets) async {
    final db = await _appDatabase.database;
    return db.update(
      'routine_exercises',
      {'target_sets': sets.clamp(1, 10)},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteRoutineExercise(String id) async {
    final db = await _appDatabase.database;
    return db.delete('routine_exercises', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> removeExercise(String id) => deleteRoutineExercise(id);

  /// Recomputes `sort_order` for [orderedIds] inside [dayId] in ONE transaction.
  Future<void> reorder(String dayId, List<String> orderedIds) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      for (var i = 0; i < orderedIds.length; i++) {
        await txn.update(
          'routine_exercises',
          {'sort_order': i},
          where: 'id = ? AND routine_day_id = ?',
          whereArgs: [orderedIds[i], dayId],
        );
      }
    });
  }

  /// Removes all exercises from [dayId] and turns rest flag off, keeping subtitle.
  Future<void> clearDay(String dayId) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete(
        'routine_exercises',
        where: 'routine_day_id = ?',
        whereArgs: [dayId],
      );
      await txn.update(
        'routine_days',
        {'is_rest_day': 0, 'updated_at': DateTime.now().millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [dayId],
      );
    });
  }

  /// Copies subtitle, rest flag, and exercises from [fromDayId] to [toDayIds]
  /// in ONE transaction.
  Future<void> copyDay(
    String fromDayId,
    List<String> toDayIds, {
    bool replace = true,
  }) async {
    if (toDayIds.isEmpty) return;
    final db = await _appDatabase.database;

    await db.transaction((txn) async {
      final sourceDayRows = await txn.query(
        'routine_days',
        where: 'id = ?',
        whereArgs: [fromDayId],
        limit: 1,
      );
      if (sourceDayRows.isEmpty) return;
      final sourceDay = RoutineDay.fromMap(sourceDayRows.first);

      final sourceExercises = await txn.query(
        'routine_exercises',
        where: 'routine_day_id = ?',
        whereArgs: [fromDayId],
        orderBy: 'sort_order ASC',
      );

      final nowMs = DateTime.now().millisecondsSinceEpoch;
      for (final targetDayId in toDayIds) {
        if (targetDayId == fromDayId) continue;

        final targetDayRows = await txn.query(
          'routine_days',
          where: 'id = ?',
          whereArgs: [targetDayId],
          limit: 1,
        );
        if (targetDayRows.isEmpty) continue;
        final targetDay = RoutineDay.fromMap(targetDayRows.first);

        // If source subtitle was just its own weekday name (e.g. "Monday"),
        // adapt it to target weekday name; otherwise copy the custom subtitle.
        final sourceDefault = AppDateUtils.weekdayName(sourceDay.dayOfWeek);
        final copiedName = sourceDay.name == sourceDefault
            ? AppDateUtils.weekdayName(targetDay.dayOfWeek)
            : sourceDay.name;

        await txn.update(
          'routine_days',
          {
            'name': copiedName,
            'is_rest_day': sourceDay.isRestDay ? 1 : 0,
            'updated_at': nowMs,
          },
          where: 'id = ?',
          whereArgs: [targetDayId],
        );

        if (replace) {
          await txn.delete(
            'routine_exercises',
            where: 'routine_day_id = ?',
            whereArgs: [targetDayId],
          );
        }

        for (final row in sourceExercises) {
          await txn.insert('routine_exercises', {
            'id': _uuid.v4(),
            'routine_day_id': targetDayId,
            'exercise_id': row['exercise_id'],
            'sort_order': row['sort_order'],
            'target_sets': row['target_sets'],
            'target_reps': row['target_reps'],
            'rest_seconds': row['rest_seconds'],
          }, conflictAlgorithm: ConflictAlgorithm.abort);
        }
      }
    });
  }

  /// Applies a full-week [RoutineTemplate] in ONE transaction.
  /// Skips any exercise names not found in the `exercises` table.
  Future<void> applyTemplate(RoutineTemplate template) async {
    final db = await _appDatabase.database;

    await db.transaction((txn) async {
      final exerciseRows = await txn.query(
        'exercises',
        columns: ['id', 'name'],
      );
      final idByLowerName = <String, String>{};
      for (final row in exerciseRows) {
        final name = (row['name']! as String).toLowerCase();
        idByLowerName[name] = row['id']! as String;
      }

      final dayRows = await txn.query('routine_days');
      final dayIdByWeekday = <int, String>{};
      for (final row in dayRows) {
        dayIdByWeekday[row['day_of_week']! as int] = row['id']! as String;
      }

      final nowMs = DateTime.now().millisecondsSinceEpoch;
      for (final templateDay in template.days) {
        final dayId = dayIdByWeekday[templateDay.weekday];
        if (dayId == null) continue;

        await txn.update(
          'routine_days',
          {
            'name': templateDay.subtitle,
            'is_rest_day': templateDay.isRestDay ? 1 : 0,
            'updated_at': nowMs,
          },
          where: 'id = ?',
          whereArgs: [dayId],
        );

        await txn.delete(
          'routine_exercises',
          where: 'routine_day_id = ?',
          whereArgs: [dayId],
        );

        var pos = 0;
        final seenExerciseIds = <String>{};
        for (final ex in templateDay.exercises) {
          final exId = idByLowerName[ex.exerciseName.toLowerCase()];
          if (exId == null || seenExerciseIds.contains(exId)) continue;
          seenExerciseIds.add(exId);

          await txn.insert('routine_exercises', {
            'id': _uuid.v4(),
            'routine_day_id': dayId,
            'exercise_id': exId,
            'sort_order': pos++,
            'target_sets': ex.sets.clamp(1, 10),
            'target_reps': ex.reps,
            'rest_seconds': null,
          }, conflictAlgorithm: ConflictAlgorithm.abort);
        }
      }
    });
  }

  /// Counts non-archived exercises per category_id via SQL query.
  Future<Map<String, int>> getCategoryExerciseCounts() async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery('''
      SELECT category_id, COUNT(*) AS cnt
      FROM exercises
      WHERE notes IS NULL OR LOWER(notes) NOT LIKE '%[archived]%'
      GROUP BY category_id
    ''');
    return {
      for (final row in rows) row['category_id']! as String: row['cnt']! as int,
    };
  }

  /// Counts exercises per routine_day_id via SQL query.
  Future<Map<String, int>> getDayExerciseCounts() async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery('''
      SELECT routine_day_id, COUNT(*) AS cnt
      FROM routine_exercises
      GROUP BY routine_day_id
    ''');
    return {
      for (final row in rows)
        row['routine_day_id']! as String: row['cnt']! as int,
    };
  }
}
