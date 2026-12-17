import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_default_routine.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';

/// Database migration to version 4:
/// Populates the default 6-day weekly routine only when an existing install
/// still has completely unconfigured / empty routines.
Future<void> migrateToV4(DatabaseExecutor db) async {
  final exerciseCountRows = await db.rawQuery(
    'SELECT COUNT(*) AS cnt FROM routine_exercises',
  );
  final existingExerciseCount =
      (exerciseCountRows.first['cnt'] as int?) ?? 0;
  if (existingExerciseCount > 0) return;

  final dayRows = await db.query('routine_days');
  for (final row in dayRows) {
    final weekday = row['day_of_week'] as int? ?? 1;
    final name = (row['name'] as String? ?? '').trim();
    final isRestDay = (row['is_rest_day'] as int? ?? 0) == 1;
    final defaultName = AppDateUtils.weekdayName(weekday);

    final hasCustomSubtitle =
        name.isNotEmpty && name.toLowerCase() != defaultName.toLowerCase();
    final hasCustomRestFlag =
        (weekday == 7 && !isRestDay) || (weekday != 7 && isRestDay);

    if (hasCustomSubtitle || hasCustomRestFlag) {
      // Respect user-edited day configuration even if empty of exercises.
      return;
    }
  }

  await SeedDefaultRoutine.seed(
    db,
    DateTime.now(),
    updateExistingDays: true,
  );
}
