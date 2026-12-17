import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/seed/routine_templates.dart';

/// Seeds the default 7-day routine (`routine_days` + `routine_exercises`)
/// using [RoutineTemplates.defaultWeeklySplit].
abstract final class SeedDefaultRoutine {
  static Future<void> seed(
    DatabaseExecutor db,
    DateTime now, {
    bool updateExistingDays = false,
  }) async {
    final timestamp = now.millisecondsSinceEpoch;
    final exerciseRows = await db.query('exercises', columns: ['id', 'name']);
    final idByLowerName = <String, String>{
      for (final row in exerciseRows)
        (row['name']! as String).trim().toLowerCase(): row['id']! as String,
    };

    for (final templateDay in RoutineTemplates.defaultWeeklySplit.days) {
      final dayId = 'day_${templateDay.weekday}';
      if (updateExistingDays) {
        final existing = await db.query(
          'routine_days',
          where: 'id = ?',
          whereArgs: [dayId],
          limit: 1,
        );
        if (existing.isEmpty) {
          await db.insert('routine_days', {
            'id': dayId,
            'day_of_week': templateDay.weekday,
            'name': templateDay.subtitle,
            'is_rest_day': templateDay.isRestDay ? 1 : 0,
            'updated_at': timestamp,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        } else {
          await db.update(
            'routine_days',
            {
              'name': templateDay.subtitle,
              'is_rest_day': templateDay.isRestDay ? 1 : 0,
              'updated_at': timestamp,
            },
            where: 'id = ?',
            whereArgs: [dayId],
          );
        }
      } else {
        await db.insert('routine_days', {
          'id': dayId,
          'day_of_week': templateDay.weekday,
          'name': templateDay.subtitle,
          'is_rest_day': templateDay.isRestDay ? 1 : 0,
          'updated_at': timestamp,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }

      var pos = 0;
      for (final item in templateDay.exercises) {
        final exerciseId =
            idByLowerName[item.exerciseName.trim().toLowerCase()];
        if (exerciseId == null) continue;

        await db.insert('routine_exercises', {
          'id': 're_default_${templateDay.weekday}_$pos',
          'routine_day_id': dayId,
          'exercise_id': exerciseId,
          'sort_order': pos,
          'target_sets': item.sets,
          'target_reps': item.reps,
          'rest_seconds': null,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        pos++;
      }
    }
  }
}
