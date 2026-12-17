import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v1.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v2.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v3.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v4.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_categories.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/dao/routine_dao.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'Fresh v4 install seeds default Mon-Sat weekly split and Sunday rest day',
    () async {
      final appDb = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      await appDb.database;
      final routineDao = RoutineDao(appDb);

      final days = await routineDao.getAllDays();
      expect(days.length, 7);
      expect(days[0].name, 'Legs + Abs');
      expect(days[1].name, 'Chest, Triceps & Shoulders');
      expect(days[2].name, 'Back & Biceps');
      expect(days[3].name, 'Legs + Abs');
      expect(days[4].name, 'Chest, Triceps & Shoulders');
      expect(days[5].name, 'Cardio, Back & Biceps');
      expect(days[6].name, 'Rest');
      expect(days[6].isRestDay, isTrue);

      for (var d = 1; d <= 6; d++) {
        expect(days[d - 1].isRestDay, isFalse);
        final items = await routineDao.getDayExercises('day_$d');
        expect(items, isNotEmpty, reason: 'day_$d should have exercises');
      }
      expect(await routineDao.getDayExercises('day_7'), isEmpty);

      final monCats = (await routineDao.getDayExercises('day_1'))
          .map((e) => e.categoryName)
          .toSet();
      expect(monCats, {'Legs', 'Abs / Core'});

      final tueCats = (await routineDao.getDayExercises('day_2'))
          .map((e) => e.categoryName)
          .toSet();
      expect(tueCats, {'Chest', 'Shoulders', 'Triceps'});

      final wedCats = (await routineDao.getDayExercises('day_3'))
          .map((e) => e.categoryName)
          .toSet();
      expect(wedCats, {'Back', 'Biceps'});

      final satCats = (await routineDao.getDayExercises('day_6'))
          .map((e) => e.categoryName)
          .toSet();
      expect(satCats, {'Cardio', 'Back', 'Biceps'});

      await appDb.close();
    },
  );

  test(
    'Upgrade v3 -> v4 populates default split when routines are empty',
    () async {
      final db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (db, v) async {
            final now = DateTime(2026, 12, 23);
            await migrateToV1(db);
            await migrateToV2(db);
            await SeedCategories.seed(db, now);
            await SeedExercises.seed(db, now);
            for (var day = 1; day <= 7; day++) {
              await db.insert('routine_days', {
                'id': 'day_$day',
                'day_of_week': day,
                'name': AppDateUtils.weekdayName(day),
                'is_rest_day': day == 7 ? 1 : 0,
                'updated_at': now.millisecondsSinceEpoch,
              });
            }
            await migrateToV3(db);
          },
        ),
      );

      await migrateToV4(db);

      final days = await db.query('routine_days', orderBy: 'day_of_week ASC');
      expect(days[0]['name'], 'Legs + Abs');
      expect(days[5]['name'], 'Cardio, Back & Biceps');
      final exercises = await db.query('routine_exercises');
      expect(exercises.length, 39);

      await db.close();
    },
  );

  test(
    'Upgrade v3 -> v4 preserves existing user routines without overwriting',
    () async {
      final db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (db, v) async {
            final now = DateTime(2026, 12, 23);
            await migrateToV1(db);
            await migrateToV2(db);
            await SeedCategories.seed(db, now);
            await SeedExercises.seed(db, now);
            for (var day = 1; day <= 7; day++) {
              await db.insert('routine_days', {
                'id': 'day_$day',
                'day_of_week': day,
                'name': day == 1
                    ? 'My Custom Push'
                    : AppDateUtils.weekdayName(day),
                'is_rest_day': day == 7 ? 1 : 0,
                'updated_at': now.millisecondsSinceEpoch,
              });
            }
            await db.insert('routine_exercises', {
              'id': 'custom_re_1',
              'routine_day_id': 'day_1',
              'exercise_id': 'ex_bench_press',
              'sort_order': 0,
              'target_sets': 4,
              'target_reps': 8,
            });
          },
        ),
      );

      await migrateToV4(db);

      final day1 = (await db.query(
        'routine_days',
        where: 'id = ?',
        whereArgs: ['day_1'],
      )).first;
      expect(day1['name'], 'My Custom Push');

      final exercises = await db.query('routine_exercises');
      expect(exercises.length, 1);
      expect(exercises.first['id'], 'custom_re_1');

      await db.close();
    },
  );
}
