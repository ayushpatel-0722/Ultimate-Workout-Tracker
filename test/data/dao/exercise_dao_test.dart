import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/dao/exercise_dao.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase appDatabase;
  late ExerciseDao exerciseDao;
  late WorkoutDao workoutDao;

  setUp(() async {
    appDatabase = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    await appDatabase.database;
    exerciseDao = ExerciseDao(appDatabase);
    workoutDao = WorkoutDao(appDatabase);
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test(
    'getAllItems filters by category and query case-insensitively',
    () async {
      final chestPress = await exerciseDao.getAllItems(
        categoryId: 'cat_chest',
        query: 'bench',
      );
      expect(chestPress.length, 4);
      expect(
        chestPress.any((e) => e.exercise.name == 'Barbell Bench Press'),
        isTrue,
      );

      final wrongCategory = await exerciseDao.getAllItems(
        categoryId: 'cat_legs',
        query: 'bench',
      );
      expect(wrongCategory, isEmpty);
    },
  );

  test(
    'existsByName is case-insensitive, trimmed, and scoped per category',
    () async {
      expect(
        await exerciseDao.existsByName('  barbell bench press  ', 'cat_chest'),
        isTrue,
      );
      expect(
        await exerciseDao.existsByName('Barbell Bench Press', 'cat_legs'),
        isFalse,
      );
      expect(
        await exerciseDao.existsByName(
          'Barbell Bench Press',
          'cat_chest',
          excludeId: 'ex_bench_press',
        ),
        isFalse,
      );
    },
  );

  test(
    'archive hides exercise from getAllItems unless includeArchived is true',
    () async {
      await exerciseDao.archive('ex_cable_fly');

      final active = await exerciseDao.getAllItems(categoryId: 'cat_chest');
      expect(active.any((e) => e.exercise.id == 'ex_cable_fly'), isFalse);

      final withArchived = await exerciseDao.getAllItems(
        categoryId: 'cat_chest',
        includeArchived: true,
      );
      final archivedItem = withArchived.firstWhere(
        (e) => e.exercise.id == 'ex_cable_fly',
      );
      expect(archivedItem.exercise.isArchived, isTrue);
    },
  );

  test(
    'deleteIfUnused refuses when history exists, deletes unused custom',
    () async {
      final now = DateTime.now();
      final customUnused = Exercise(
        id: 'ex_custom_unused',
        name: 'Smith Machine Squat',
        categoryId: 'cat_legs',
        equipment: 'Machine',
        trackingType: TrackingType.weightReps,
        isCustom: true,
        createdAt: now,
        updatedAt: now,
      );
      await exerciseDao.insert(customUnused);
      expect(await exerciseDao.deleteIfUnused('ex_custom_unused'), isTrue);

      final customWithHistory = Exercise(
        id: 'ex_custom_hist',
        name: 'Hack Squat',
        categoryId: 'cat_legs',
        equipment: 'Machine',
        trackingType: TrackingType.weightReps,
        isCustom: true,
        createdAt: now,
        updatedAt: now,
      );
      await exerciseDao.insert(customWithHistory);
      await workoutDao.insertSession(
        WorkoutSession(id: 'sess_1', name: 'Legs', startedAt: now),
      );
      await workoutDao.insertExerciseLog(
        const ExerciseLog(
          id: 'el_1',
          sessionId: 'sess_1',
          exerciseId: 'ex_custom_hist',
          sortOrder: 0,
        ),
      );

      expect(await exerciseDao.deleteIfUnused('ex_custom_hist'), isFalse);
    },
  );
}
