import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_categories.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises.dart';
import 'package:ultimateworkouttracker/data/dao/category_dao.dart';
import 'package:ultimateworkouttracker/data/dao/exercise_dao.dart';
import 'package:ultimateworkouttracker/data/dao/routine_dao.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase appDatabase;
  late CategoryDao categoryDao;
  late ExerciseDao exerciseDao;
  late RoutineDao routineDao;
  late WorkoutDao workoutDao;

  setUp(() async {
    appDatabase = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    await appDatabase.database;
    categoryDao = CategoryDao(appDatabase);
    exerciseDao = ExerciseDao(appDatabase);
    routineDao = RoutineDao(appDatabase);
    workoutDao = WorkoutDao(appDatabase);
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test('seeds 12 categories, starter exercises, and 7 routine days', () async {
    final categories = await categoryDao.getAll();
    final exercises = await exerciseDao.getAll();
    final days = await routineDao.getAllDays();

    expect(categories.length, SeedCategories.items.length);
    expect(categories.length, 12);
    expect(exercises.length, SeedExercises.items.length);
    expect(days.length, 7);
    expect(days.last.isRestDay, isTrue);
  });

  test('CategoryDao supports insert, update, and delete', () async {
    final now = DateTime.now();
    final category = Category(
      id: 'cat_custom',
      name: 'Mobility',
      sortOrder: 99,
      createdAt: now,
    );
    await categoryDao.insert(category);

    final fetched = await categoryDao.getById('cat_custom');
    expect(fetched?.name, 'Mobility');

    await categoryDao.update(category.copyWith(name: 'Stretching'));
    final updated = await categoryDao.getById('cat_custom');
    expect(updated?.name, 'Stretching');

    await categoryDao.delete('cat_custom');
    expect(await categoryDao.getById('cat_custom'), isNull);
  });

  test('ExerciseDao supports CRUD and enforces category foreign key', () async {
    final now = DateTime.now();
    final custom = Exercise(
      id: 'ex_custom_1',
      name: 'Zercher Squat',
      categoryId: 'cat_legs',
      isCustom: true,
      createdAt: now,
      updatedAt: now,
    );
    await exerciseDao.insert(custom);

    final legExercises = await exerciseDao.getByCategory('cat_legs');
    expect(legExercises.any((e) => e.id == 'ex_custom_1'), isTrue);

    final badExercise = custom.copyWith(
      id: 'ex_bad',
      categoryId: 'cat_nonexistent',
    );
    expect(() => exerciseDao.insert(badExercise), throwsException);
  });

  test('RoutineDao manages routine days and routine exercises', () async {
    await routineDao.clearDay('day_1');
    final monday = await routineDao.getDayByWeekday(1);
    expect(monday, isNotNull);

    await routineDao.updateDay(monday!.copyWith(name: 'Push Day'));
    final updatedMonday = await routineDao.getDayByWeekday(1);
    expect(updatedMonday?.name, 'Push Day');

    const routineEx = RoutineExercise(
      id: 're_1',
      routineDayId: 'day_1',
      exerciseId: 'ex_bench_press',
      sortOrder: 1,
      targetSets: 4,
      targetReps: 8,
    );
    await routineDao.insertRoutineExercise(routineEx);

    final list = await routineDao.getExercisesForDay('day_1');
    expect(list.length, 1);
    expect(list.first.targetSets, 4);

    await routineDao.deleteRoutineExercise('re_1');
    expect(await routineDao.getExercisesForDay('day_1'), isEmpty);
  });

  test(
    'WorkoutDao logs sessions, exercises, sets and cascades delete',
    () async {
      final now = DateTime.now();
      final session = WorkoutSession(
        id: 'ws_1',
        routineDayId: 'day_1',
        name: 'Push Day',
        startedAt: now,
      );
      await workoutDao.insertSession(session);

      const exLog = ExerciseLog(
        id: 'el_1',
        sessionId: 'ws_1',
        exerciseId: 'ex_bench_press',
        sortOrder: 1,
      );
      await workoutDao.insertExerciseLog(exLog);

      final setLog = SetLog(
        id: 'sl_1',
        exerciseLogId: 'el_1',
        setNumber: 1,
        weightKg: 80.0,
        reps: 8,
        isCompleted: true,
        completedAt: now,
      );
      await workoutDao.insertSetLog(setLog);

      expect((await workoutDao.getExerciseLogsForSession('ws_1')).length, 1);
      expect((await workoutDao.getSetLogsForExerciseLog('el_1')).length, 1);

      await workoutDao.deleteSession('ws_1');
      expect(await workoutDao.getSessionById('ws_1'), isNull);
      expect(await workoutDao.getExerciseLogsForSession('ws_1'), isEmpty);
      expect(await workoutDao.getSetLogsForExerciseLog('el_1'), isEmpty);
    },
  );
}
