import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/dao/routine_dao.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase appDatabase;
  late RoutineDao routineDao;

  setUp(() async {
    appDatabase = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final db = await appDatabase.database;
    await db.delete('routine_exercises');
    routineDao = RoutineDao(appDatabase);
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test(
    'addExercises appends at max(sort_order)+1 and prevents duplicates',
    () async {
      final added = await routineDao.addExercises('day_1', [
        (exerciseId: 'ex_bench_press', sets: 4),
        (exerciseId: 'ex_cable_fly', sets: 3),
        (exerciseId: 'ex_bench_press', sets: 5), // duplicate in same call
      ]);

      expect(added, 2);

      // Adding an already-present exercise is skipped
      final addedAgain = await routineDao.addExercises('day_1', [
        (exerciseId: 'ex_bench_press', sets: 4),
        (exerciseId: 'ex_push_up', sets: 3),
      ]);
      expect(addedAgain, 1);

      final items = await routineDao.getDayExercises('day_1');
      expect(items.length, 3);
      expect(items[0].exerciseId, 'ex_bench_press');
      expect(items[0].sortOrder, 0);
      expect(items[1].exerciseId, 'ex_cable_fly');
      expect(items[1].sortOrder, 1);
      expect(items[2].exerciseId, 'ex_push_up');
      expect(items[2].sortOrder, 2);
    },
  );

  test('reorder updates sort_order for all items in one transaction', () async {
    await routineDao.addExercises('day_1', [
      (exerciseId: 'ex_bench_press', sets: 4),
      (exerciseId: 'ex_cable_fly', sets: 3),
      (exerciseId: 'ex_push_up', sets: 3),
    ]);
    final before = await routineDao.getDayExercises('day_1');
    final reversedIds = [before[2].id, before[0].id, before[1].id];

    await routineDao.reorder('day_1', reversedIds);

    final after = await routineDao.getDayExercises('day_1');
    expect(after.map((e) => e.id).toList(), reversedIds);
    expect(after.map((e) => e.sortOrder).toList(), [0, 1, 2]);
  });

  test(
    'copyDay copies subtitle, rest flag, and exercises to target days',
    () async {
      await routineDao.updateSubtitle('day_1', 'Chest & Triceps');
      await routineDao.addExercises('day_1', [
        (exerciseId: 'ex_bench_press', sets: 4),
        (exerciseId: 'ex_cable_fly', sets: 3),
      ]);
      await routineDao.addExercises('day_4', [
        (exerciseId: 'ex_back_squat', sets: 4),
      ]);

      await routineDao.copyDay('day_1', ['day_4']);

      final day4 = await routineDao.getDay(4);
      expect(day4?.name, 'Chest & Triceps');
      expect(day4?.isRestDay, isFalse);

      final day4Exercises = await routineDao.getDayExercises('day_4');
      expect(day4Exercises.length, 2);
      expect(day4Exercises[0].exerciseId, 'ex_bench_press');
      expect(day4Exercises[1].exerciseId, 'ex_cable_fly');
    },
  );

  test(
    'clearDay removes exercises and turns rest flag off while keeping subtitle',
    () async {
      await routineDao.updateSubtitle('day_2', 'Back & Biceps');
      await routineDao.setRestDay('day_2', true);
      await routineDao.addExercises('day_2', [
        (exerciseId: 'ex_barbell_row', sets: 4),
      ]);

      await routineDao.clearDay('day_2');

      final day2 = await routineDao.getDay(2);
      expect(day2?.name, 'Back & Biceps');
      expect(day2?.isRestDay, isFalse);
      final items = await routineDao.getDayExercises('day_2');
      expect(items, isEmpty);
    },
  );
}
