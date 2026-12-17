import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/dao/category_dao.dart';
import 'package:ultimateworkouttracker/data/dao/exercise_dao.dart';
import 'package:ultimateworkouttracker/data/dao/routine_dao.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/workout_repository.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_bloc.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_event.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase db;
  late RoutineRepository routineRepo;
  late ExerciseRepository exerciseRepo;
  late CategoryRepository categoryRepo;
  late WorkoutRepository workoutRepo;
  late HistoryRepository historyRepo;
  late SettingsRepository settingsRepo;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    settingsRepo = SettingsRepository(prefs);

    db = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    await db.database;

    final workoutDao = WorkoutDao(db);
    routineRepo = RoutineRepository(RoutineDao(db));
    exerciseRepo = ExerciseRepository(ExerciseDao(db));
    categoryRepo = CategoryRepository(CategoryDao(db));
    workoutRepo = WorkoutRepository(workoutDao);
    historyRepo = HistoryRepository(workoutDao, prefs);
  });

  tearDown(() async {
    await db.close();
  });

  HomeBloc makeBloc(DateTime Function() clock) => HomeBloc(
        routineRepository: routineRepo,
        exerciseRepository: exerciseRepo,
        categoryRepository: categoryRepo,
        workoutRepository: workoutRepo,
        settingsRepository: settingsRepo,
        historyRepository: historyRepo,
        clock: clock,
      );

  test(
    'HomeBloc persists workout session, set inputs, timers, extra exercises, and restores identically from SQLite',
    () async {
      var now = DateTime(2026, 12, 25, 9, 0); // Friday (seeded Chest/Tri/Shoulders)
      final bloc = makeBloc(() => now);

      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(bloc.state.status, HomeStatus.notStarted);
      expect(bloc.state.exercises, isNotEmpty);

      final firstEx = bloc.state.exercises.first;

      // Attempt edit before starting timer -> ignored, nothing saved to SQLite
      bloc.add(
        UpdateSetValues(
          exerciseId: firstEx.id,
          setNumber: 1,
          reps: 10,
          weightKg: 60,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(await workoutRepo.getAllSessions(), isEmpty);

      // Start workout timer -> persists active session + exercise logs + set logs
      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(bloc.state.status, HomeStatus.running);
      expect((await workoutRepo.getAllSessions()).length, 1);

      // Log Set 1, mark complete, add extra set, then remove extra set
      bloc.add(
        UpdateSetValues(
          exerciseId: firstEx.id,
          setNumber: 1,
          reps: 12,
          weightKg: 50,
        ),
      );
      bloc.add(ToggleSetDone(exerciseId: firstEx.id, setNumber: 1));
      bloc.add(AddSetToExercise(firstEx.id));
      await Future<void>.delayed(const Duration(milliseconds: 60));

      var updatedFirst =
          bloc.state.exercises.firstWhere((e) => e.id == firstEx.id);
      final countAfterAdd = updatedFirst.sets.length;
      bloc.add(
        RemoveSetFromExercise(
          exerciseId: firstEx.id,
          setNumber: countAfterAdd,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 60));

      updatedFirst = bloc.state.exercises.firstWhere((e) => e.id == firstEx.id);
      expect(updatedFirst.sets.length, countAfterAdd - 1);

      // Add Plank extra exercise, run timer 10s, then mark Done directly while running
      final allExercises = await exerciseRepo.getAllExercises();
      final plank = allExercises.firstWhere((e) => e.name == 'Plank');
      bloc.add(AddExtraExercise(exerciseId: plank.id));
      await Future<void>.delayed(const Duration(milliseconds: 60));

      bloc.add(ToggleSetTimer(exerciseId: plank.id, setNumber: 1));
      for (var i = 0; i < 10; i++) {
        bloc.add(const TickWorkoutTimer());
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
      for (var s = 1; s <= plank.defaultSets; s++) {
        bloc.add(ToggleSetDone(exerciseId: plank.id, setNumber: s));
      }
      bloc.add(MarkExerciseDone(plank.id));
      await Future<void>.delayed(const Duration(milliseconds: 60));

      // Recreate HomeBloc from scratch (simulates app restart while session is running)
      await bloc.close();
      now = now.add(const Duration(minutes: 25));
      final reloaded = makeBloc(() => now);
      reloaded.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(reloaded.state.status, HomeStatus.running);
      expect(reloaded.state.elapsedSeconds, 1500);

      final restoredFirst =
          reloaded.state.exercises.firstWhere((e) => e.id == firstEx.id);
      expect(restoredFirst.sets.first.isCompleted, isTrue);
      expect(restoredFirst.sets.first.reps, 12);
      expect(restoredFirst.sets.first.weightKg, 50);

      final restoredPlank =
          reloaded.state.exercises.firstWhere((e) => e.id == plank.id);
      expect(restoredPlank.isDone, isTrue);
      expect(restoredPlank.isExtra, isTrue);
      expect(restoredPlank.sets.first.durationSec, 10);

      // Stop workout and verify finished session in SQLite
      reloaded.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(reloaded.state.status, HomeStatus.finished);
      expect(reloaded.state.currentStreak, 1);
      expect(reloaded.state.longestStreak, 1);
      expect(reloaded.state.streakCelebration, isNotNull);
      expect(reloaded.state.streakCelebration!.previousStreak, 0);
      expect(reloaded.state.streakCelebration!.currentStreak, 1);
      expect(prefs.getInt(AppConstants.prefStreakDays), 1);

      final sessions = await workoutRepo.getAllSessions();
      expect(sessions.length, 1);
      expect(sessions.first.isCompleted, isTrue);
      expect(sessions.first.durationSeconds, 1500);

      await reloaded.close();
    },
  );
}
