import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/workout_repository.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_bloc.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_event.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';

class _MockRoutineRepo extends Mock implements RoutineRepository {}

class _MockExerciseRepo extends Mock implements ExerciseRepository {}

class _MockCategoryRepo extends Mock implements CategoryRepository {}

class _MockWorkoutRepo extends Mock implements WorkoutRepository {}

class _FakeWorkoutSession extends Fake implements WorkoutSession {}

class _FakeExerciseLog extends Fake implements ExerciseLog {}

class _FakeSetLog extends Fake implements SetLog {}

void main() {
  late _MockRoutineRepo routineRepo;
  late _MockExerciseRepo exerciseRepo;
  late _MockCategoryRepo categoryRepo;
  late _MockWorkoutRepo workoutRepo;
  late SettingsRepository settingsRepo;

  // Friday, 18 Dec 2026 at 10:00 AM
  final friday = DateTime(2026, 12, 18, 10, 0);
  final now = DateTime(2026, 12, 18, 10, 0);

  final chestCat = Category(
    id: 'cat_chest',
    name: 'Chest',
    sortOrder: 0,
    createdAt: now,
  );
  final bench = Exercise(
    id: 'ex_bench',
    name: 'Barbell Bench Press',
    categoryId: 'cat_chest',
    equipment: 'Barbell',
    defaultSets: 3,
    defaultReps: 10,
    createdAt: now,
    updatedAt: now,
  );

  setUpAll(() {
    registerFallbackValue(_FakeWorkoutSession());
    registerFallbackValue(_FakeExerciseLog());
    registerFallbackValue(_FakeSetLog());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsRepo = SettingsRepository(prefs);

    routineRepo = _MockRoutineRepo();
    exerciseRepo = _MockExerciseRepo();
    categoryRepo = _MockCategoryRepo();
    workoutRepo = _MockWorkoutRepo();

    when(() => categoryRepo.getAllCategories())
        .thenAnswer((_) async => [chestCat]);
    when(() => exerciseRepo.getAllExercises()).thenAnswer((_) async => [bench]);
    when(() => workoutRepo.getAllSessions()).thenAnswer((_) async => const []);
    when(
      () => workoutRepo.getLastExerciseSets(
        any(),
        before: any(named: 'before'),
      ),
    ).thenAnswer((_) async => const []);
    when(() => workoutRepo.createSession(any())).thenAnswer((_) async {});
    when(() => workoutRepo.updateSession(any())).thenAnswer((_) async => 1);
    when(() => workoutRepo.addExerciseLog(any())).thenAnswer((_) async {});
    when(() => workoutRepo.updateExerciseLog(any())).thenAnswer((_) async => 1);
    when(() => workoutRepo.deleteExerciseLog(any())).thenAnswer((_) async {});
    when(() => workoutRepo.addSetLog(any())).thenAnswer((_) async {});
    when(() => workoutRepo.updateSetLog(any())).thenAnswer((_) async => 1);
    when(() => workoutRepo.deleteSetLog(any())).thenAnswer((_) async => 1);
  });

  HomeBloc buildBloc(DateTime Function() clock) => HomeBloc(
        routineRepository: routineRepo,
        exerciseRepository: exerciseRepo,
        categoryRepository: categoryRepo,
        workoutRepository: workoutRepo,
        settingsRepository: settingsRepo,
        clock: clock,
      );

  test('Fresh install (empty routine, Friday) -> noRoutine state', () async {
    when(() => routineRepo.getDay(5)).thenAnswer(
      (_) async => RoutineDay(
        id: 'day_5',
        dayOfWeek: 5,
        name: 'Friday',
        updatedAt: now,
      ),
    );
    when(() => routineRepo.getDayExercises('day_5'))
        .thenAnswer((_) async => const []);

    final bloc = buildBloc(() => friday);
    bloc.add(const LoadHomeWorkout());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.status, HomeStatus.noRoutine);
    expect(bloc.state.dayTitle, 'Friday');
    expect(bloc.state.routineName, '');
    expect(bloc.state.exercises, isEmpty);
    await bloc.close();
  });

  test('Planned routine, no session -> notStarted, all collapsed, Last: —', () async {
    when(() => routineRepo.getDay(5)).thenAnswer(
      (_) async => RoutineDay(
        id: 'day_5',
        dayOfWeek: 5,
        name: 'Push Day',
        updatedAt: now,
      ),
    );
    when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
      (_) async => const [
        RoutineExerciseItem(
          id: 're_1',
          routineDayId: 'day_5',
          exerciseId: 'ex_bench',
          sortOrder: 0,
          targetSets: 3,
          targetReps: 10,
          exerciseName: 'Barbell Bench Press',
          categoryId: 'cat_chest',
          categoryName: 'Chest',
        ),
      ],
    );

    final bloc = buildBloc(() => friday);
    bloc.add(const LoadHomeWorkout());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.status, HomeStatus.notStarted);
    expect(bloc.state.dayTitle, 'Friday');
    expect(bloc.state.routineName, 'Push Day');
    expect(bloc.state.expandedExerciseId, isNull);
    expect(bloc.state.exercises.length, 1);
    expect(bloc.state.exercises.first.lastSummary, 'Last: —');
    expect(bloc.state.exercises.first.hintPill, isNull);
    expect(bloc.state.exercises.first.sets.every((s) => !s.isCompleted), isTrue);
    await bloc.close();
  });

  test('Rest day -> restDay state', () async {
    when(() => routineRepo.getDay(5)).thenAnswer(
      (_) async => RoutineDay(
        id: 'day_5',
        dayOfWeek: 5,
        name: 'Friday',
        isRestDay: true,
        updatedAt: now,
      ),
    );
    when(() => routineRepo.getDayExercises('day_5'))
        .thenAnswer((_) async => const []);

    final bloc = buildBloc(() => friday);
    bloc.add(const LoadHomeWorkout());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.status, HomeStatus.restDay);
    await bloc.close();
  });

  test('Start Workout -> running -> restart 15m later preserves elapsed; Stop -> finished', () async {
    var currentClock = friday;
    when(() => routineRepo.getDay(5)).thenAnswer(
      (_) async => RoutineDay(
        id: 'day_5',
        dayOfWeek: 5,
        name: 'Push Day',
        updatedAt: now,
      ),
    );
    when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
      (_) async => const [
        RoutineExerciseItem(
          id: 're_1',
          routineDayId: 'day_5',
          exerciseId: 'ex_bench',
          sortOrder: 0,
          targetSets: 3,
          targetReps: 10,
          exerciseName: 'Barbell Bench Press',
          categoryId: 'cat_chest',
          categoryName: 'Chest',
        ),
      ],
    );

    final bloc = buildBloc(() => currentClock);
    bloc.add(const LoadHomeWorkout());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    bloc.add(const ToggleWorkoutTimer());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.status, HomeStatus.running);
    final sessionId = bloc.state.activeSessionId!;

    // Simulate restart 15 minutes later
    currentClock = friday.add(const Duration(minutes: 15));
    final savedSession = WorkoutSession(
      id: sessionId,
      routineDayId: 'day_5',
      name: 'Push Day',
      startedAt: friday,
    );
    when(() => workoutRepo.getAllSessions())
        .thenAnswer((_) async => [savedSession]);
    when(() => workoutRepo.getExerciseLogs(sessionId))
        .thenAnswer((_) async => const []);
    when(() => workoutRepo.getSessionById(sessionId))
        .thenAnswer((_) async => savedSession);

    final restarted = buildBloc(() => currentClock);
    restarted.add(const LoadHomeWorkout());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(restarted.state.status, HomeStatus.running);
    expect(restarted.state.elapsedSeconds, 900);

    // Stop Workout -> finished
    restarted.add(const ToggleWorkoutTimer());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(restarted.state.status, HomeStatus.finished);
    expect(restarted.state.finishedSummaryLabel, contains('15 min'));

    await bloc.close();
    await restarted.close();
  });

  test('History from previous session populates Last summary & overload pill', () async {
    when(() => routineRepo.getDay(5)).thenAnswer(
      (_) async => RoutineDay(
        id: 'day_5',
        dayOfWeek: 5,
        name: 'Push Day',
        updatedAt: now,
      ),
    );
    when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
      (_) async => const [
        RoutineExerciseItem(
          id: 're_1',
          routineDayId: 'day_5',
          exerciseId: 'ex_bench',
          sortOrder: 0,
          targetSets: 3,
          targetReps: 10,
          exerciseName: 'Barbell Bench Press',
          categoryId: 'cat_chest',
          categoryName: 'Chest',
        ),
      ],
    );
    when(
      () => workoutRepo.getLastExerciseSets(
        'ex_bench',
        before: any(named: 'before'),
      ),
    ).thenAnswer(
      (_) async => const [
        SetLog(
          id: 's1',
          exerciseLogId: 'el1',
          setNumber: 1,
          weightKg: 60,
          reps: 10,
        ),
        SetLog(
          id: 's2',
          exerciseLogId: 'el1',
          setNumber: 2,
          weightKg: 60,
          reps: 10,
        ),
        SetLog(
          id: 's3',
          exerciseLogId: 'el1',
          setNumber: 3,
          weightKg: 60,
          reps: 10,
        ),
      ],
    );

    final bloc = buildBloc(() => friday);
    bloc.add(const LoadHomeWorkout());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final ex = bloc.state.exercises.first;
    expect(ex.lastSummary, 'Last: 3 × 10 @ 60 kg');
    expect(ex.hintPill, '+2.5 kg today');
    expect(ex.sets.first.lastReps, 10);
    expect(ex.sets.first.lastWeightKg, 60);
    await bloc.close();
  });

  test('Clock crossing midnight updates Home to Saturday', () async {
    var currentClock = friday;
    when(() => routineRepo.getDay(any())).thenAnswer(
      (inv) async => RoutineDay(
        id: 'day_${inv.positionalArguments.first}',
        dayOfWeek: inv.positionalArguments.first as int,
        name: '',
        updatedAt: now,
      ),
    );
    when(() => routineRepo.getDayExercises(any()))
        .thenAnswer((_) async => const []);

    final bloc = buildBloc(() => currentClock);
    bloc.add(const LoadHomeWorkout());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.dayTitle, 'Friday');

    currentClock = DateTime(2026, 12, 19, 0, 1); // Saturday
    bloc.add(const LoadHomeWorkout());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.dayTitle, 'Saturday');
    await bloc.close();
  });

  test(
    'Sequential set locking: set 2 is ignored until set 1 is marked done',
    () async {
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Chest Day',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_1',
            routineDayId: 'day_5',
            exerciseId: 'ex_bench',
            sortOrder: 0,
            targetSets: 3,
            targetReps: 10,
            exerciseName: 'Barbell Bench Press',
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        ],
      );

      final bloc = buildBloc(() => friday);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Attempt to edit and toggle Set 2 while Set 1 is incomplete -> ignored
      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_bench',
          setNumber: 2,
          reps: 10,
          weightKg: 50,
        ),
      );
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 2));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets[1].reps, isNull);
      expect(bloc.state.exercises.first.sets[1].isCompleted, isFalse);

      // Complete Set 1 -> Set 2 unlocks for editing & completion
      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_bench',
          setNumber: 1,
          reps: 12,
          weightKg: 40,
        ),
      );
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 1));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets[0].isCompleted, isTrue);

      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_bench',
          setNumber: 2,
          reps: 10,
          weightKg: 45,
        ),
      );
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 2));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets[1].reps, 10);
      expect(bloc.state.exercises.first.sets[1].weightKg, 45);
      expect(bloc.state.exercises.first.sets[1].isCompleted, isTrue);
      // Set 3 stays incomplete until explicitly done
      expect(bloc.state.exercises.first.sets[2].isCompleted, isFalse);

      await bloc.close();
    },
  );

  test(
    'AddExtraExercise adds existing exercise by id without creating duplicates',
    () async {
      final squat = Exercise(
        id: 'ex_squat',
        name: 'Barbell Back Squat',
        categoryId: 'cat_legs',
        equipment: 'Barbell',
        defaultSets: 3,
        defaultReps: 12,
        createdAt: now,
        updatedAt: now,
      );
      final legsCat = Category(
        id: 'cat_legs',
        name: 'Legs',
        sortOrder: 7,
        createdAt: now,
      );

      when(() => categoryRepo.getAllCategories())
          .thenAnswer((_) async => [chestCat, legsCat]);
      when(() => exerciseRepo.getAllExercises())
          .thenAnswer((_) async => [bench, squat]);
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Push Day',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_1',
            routineDayId: 'day_5',
            exerciseId: 'ex_bench',
            sortOrder: 0,
            targetSets: 3,
            targetReps: 10,
            exerciseName: 'Barbell Bench Press',
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        ],
      );

      final bloc = buildBloc(() => friday);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.availableCategories.length, 2);
      expect(bloc.state.availableExercises.length, 2);

      bloc.add(const AddExtraExercise(exerciseId: 'ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.exercises.length, 2);
      expect(bloc.state.exercises.last.id, 'ex_squat');
      expect(bloc.state.exercises.last.category, 'Legs');
      expect(bloc.state.exercises.last.isExtra, isTrue);
      expect(bloc.state.exercises.first.isExtra, isFalse);
      expect(bloc.state.expandedExerciseId, 'ex_squat');

      // Re-adding existing exercise does not duplicate it
      bloc.add(const AddExtraExercise(exerciseId: 'ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.length, 2);

      // Removing planned exercise is ignored; removing extra exercise works
      bloc.add(const RemoveExtraExercise('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.length, 2);

      bloc.add(const RemoveExtraExercise('ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.length, 1);
      expect(bloc.state.exercises.first.id, 'ex_bench');

      await bloc.close();
    },
  );

  test(
    'AddSetToExercise marks extra set and RemoveSetFromExercise removes it',
    () async {
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Push Day',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_1',
            routineDayId: 'day_5',
            exerciseId: 'ex_bench',
            sortOrder: 0,
            targetSets: 3,
            targetReps: 10,
            exerciseName: 'Barbell Bench Press',
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        ],
      );

      final bloc = buildBloc(() => friday);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.exercises.first.sets.length, 3);
      expect(
        bloc.state.exercises.first.sets.every((s) => !s.isExtra),
        isTrue,
      );

      bloc.add(const AddSetToExercise('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets.length, 4);
      expect(bloc.state.exercises.first.sets[3].isExtra, isTrue);

      // Removing a planned set (set 1) is ignored; removing extra set 4 succeeds
      bloc.add(
        const RemoveSetFromExercise(exerciseId: 'ex_bench', setNumber: 1),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets.length, 4);

      bloc.add(
        const RemoveSetFromExercise(exerciseId: 'ex_bench', setNumber: 4),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets.length, 3);

      await bloc.close();
    },
  );

  test(
    'Completing all exercises while running triggers showAllDonePrompt after 10s',
    () async {
      var currentClock = friday;
      final squat = Exercise(
        id: 'ex_squat',
        name: 'Barbell Back Squat',
        categoryId: 'cat_legs',
        equipment: 'Barbell',
        defaultSets: 3,
        defaultReps: 12,
        createdAt: now,
        updatedAt: now,
      );
      final legsCat = Category(
        id: 'cat_legs',
        name: 'Legs',
        sortOrder: 7,
        createdAt: now,
      );

      when(() => categoryRepo.getAllCategories())
          .thenAnswer((_) async => [chestCat, legsCat]);
      when(() => exerciseRepo.getAllExercises())
          .thenAnswer((_) async => [bench, squat]);
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Push Day',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_1',
            routineDayId: 'day_5',
            exerciseId: 'ex_bench',
            sortOrder: 0,
            targetSets: 3,
            targetReps: 10,
            exerciseName: 'Barbell Bench Press',
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        ],
      );

      final bloc = buildBloc(() => currentClock);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.status, HomeStatus.running);

      // Complete all sets then mark exercise done -> countdown starts
      for (var s = 1; s <= 3; s++) {
        bloc.add(ToggleSetDone(exerciseId: 'ex_bench', setNumber: s));
      }
      bloc.add(const MarkExerciseDone('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.showAllDonePrompt, isFalse);

      // After 9s -> still false
      currentClock = friday.add(const Duration(seconds: 9));
      bloc.add(const TickWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.showAllDonePrompt, isFalse);

      // After 10s while timer still running -> prompts user
      currentClock = friday.add(const Duration(seconds: 10));
      bloc.add(const TickWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.showAllDonePrompt, isTrue);

      // Dismiss and add an extra exercise -> tracker resets cleanly
      bloc.add(const DismissAllDonePrompt());
      bloc.add(const AddExtraExercise(exerciseId: 'ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.showAllDonePrompt, isFalse);

      // Complete all sets of extra exercise then mark done -> another 10s triggers prompt again
      for (var s = 1; s <= 3; s++) {
        bloc.add(ToggleSetDone(exerciseId: 'ex_squat', setNumber: s));
      }
      bloc.add(const MarkExerciseDone('ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      currentClock = friday.add(const Duration(seconds: 21));
      bloc.add(const TickWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.showAllDonePrompt, isTrue);

      await bloc.close();
    },
  );

  test(
    'Same-day second session shows earlier log time in header, keeps morning exercises done, and starts with new exercise',
    () async {
      final morningStart = DateTime(2026, 12, 18, 7, 0);
      final morningEnd = DateTime(2026, 12, 18, 9, 0);
      final afternoonStart = DateTime(2026, 12, 18, 16, 0);
      var currentClock = morningStart;

      final treadmill = Exercise(
        id: 'ex_treadmill_run',
        name: 'Treadmill Run / Walk',
        categoryId: 'cat_cardio',
        equipment: 'Machine',
        defaultSets: 1,
        createdAt: now,
        updatedAt: now,
      );
      final cardioCat = Category(
        id: 'cat_cardio',
        name: 'Cardio',
        sortOrder: 10,
        createdAt: now,
      );

      when(() => categoryRepo.getAllCategories())
          .thenAnswer((_) async => [chestCat, cardioCat]);
      when(() => exerciseRepo.getAllExercises())
          .thenAnswer((_) async => [bench, treadmill]);
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Push Day',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_1',
            routineDayId: 'day_5',
            exerciseId: 'ex_bench',
            sortOrder: 0,
            targetSets: 3,
            targetReps: 10,
            exerciseName: 'Barbell Bench Press',
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        ],
      );

      final bloc = buildBloc(() => currentClock);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Morning workout: start -> finish 2h later
      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final morningSessionId = bloc.state.activeSessionId!;

      for (var s = 1; s <= 3; s++) {
        bloc.add(ToggleSetDone(exerciseId: 'ex_bench', setNumber: s));
      }
      bloc.add(const MarkExerciseDone('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      currentClock = morningEnd;
      when(() => workoutRepo.getSessionById(morningSessionId)).thenAnswer(
        (_) async => WorkoutSession(
          id: morningSessionId,
          routineDayId: 'day_5',
          name: 'Push Day',
          startedAt: morningStart,
        ),
      );
      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.status, HomeStatus.finished);
      expect(bloc.state.finishedSummaryLabel, contains('2 h'));

      // Afternoon workout on same day: add Treadmill and start new session
      currentClock = afternoonStart;
      bloc.add(const StartNewWorkout(newExerciseId: 'ex_treadmill_run'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.status, HomeStatus.running);
      expect(bloc.state.earlierSessionsLabels.length, 1);
      expect(bloc.state.earlierSessionsLabels.first, contains('7:00 AM'));
      expect(bloc.state.startedAtLabel, 'Started 4:00 PM');
      expect(bloc.state.exercises.length, 2);
      expect(bloc.state.exercises[0].isDone, isTrue);
      expect(bloc.state.exercises[0].fromEarlierSession, isTrue);
      expect(bloc.state.exercises[1].id, 'ex_treadmill_run');
      expect(bloc.state.exercises[1].isDone, isFalse);
      expect(bloc.state.exercises[1].isExtra, isTrue);
      expect(bloc.state.expandedExerciseId, 'ex_treadmill_run');

      await bloc.close();
    },
  );

  test(
    'Plank timer ticks duration, and completed exercise ignores accordion/edits while ToggleDoneExerciseView toggles read-only view',
    () async {
      final plank = Exercise(
        id: 'ex_plank',
        name: 'Plank',
        categoryId: 'cat_core',
        equipment: 'Bodyweight',
        trackingType: TrackingType.setsTime,
        defaultSets: 3,
        defaultDurationSec: 45,
        targetText: '45 s',
        createdAt: now,
        updatedAt: now,
      );
      final coreCat = Category(
        id: 'cat_core',
        name: 'Abs / Core',
        sortOrder: 9,
        createdAt: now,
      );

      when(() => categoryRepo.getAllCategories())
          .thenAnswer((_) async => [coreCat]);
      when(() => exerciseRepo.getAllExercises())
          .thenAnswer((_) async => [plank]);
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Legs + Abs',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_plank',
            routineDayId: 'day_5',
            exerciseId: 'ex_plank',
            sortOrder: 0,
            targetSets: 3,
            targetReps: 45,
            exerciseName: 'Plank',
            categoryId: 'cat_core',
            categoryName: 'Abs / Core',
          ),
        ],
      );

      final bloc = buildBloc(() => friday);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.exercises.first.trackingType, TrackingType.setsTime);
      expect(bloc.state.exercises.first.defaultDurationSec, 45);

      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Start Plank set 1 timer & tick 2 seconds
      bloc.add(const ToggleSetTimer(exerciseId: 'ex_plank', setNumber: 1));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets.first.isTimerRunning, isTrue);

      bloc.add(const TickWorkoutTimer());
      bloc.add(const TickWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets.first.elapsedTimerSec, 2);
      expect(bloc.state.exercises.first.sets.first.durationSec, 2);
      expect(bloc.state.exercises.first.activeTimerLabel, '▶ 0:02');

      // Complete all 3 sets then mark Plank done -> card cannot open editable accordion or edit sets,
      // but ToggleDoneExerciseView expands read-only view.
      for (var s = 1; s <= 3; s++) {
        bloc.add(ToggleSetDone(exerciseId: 'ex_plank', setNumber: s));
      }
      bloc.add(const MarkExerciseDone('ex_plank'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.isDone, isTrue);

      bloc.add(const ToggleExerciseAccordion('ex_plank'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.expandedExerciseId, isNull);

      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_plank',
          setNumber: 1,
          durationSec: 99,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets.first.durationSec, 2);

      bloc.add(const ToggleDoneExerciseView('ex_plank'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.expandedDoneIds.contains('ex_plank'), isTrue);

      await bloc.close();
    },
  );

  test(
    'Removing unperformed extra exercise while running with no pending exercises triggers prompt immediately; extra exercise with completed/entered set cannot be removed',
    () async {
      final squat = Exercise(
        id: 'ex_squat',
        name: 'Barbell Back Squat',
        categoryId: 'cat_legs',
        equipment: 'Barbell',
        defaultSets: 3,
        defaultReps: 12,
        createdAt: now,
        updatedAt: now,
      );
      final legsCat = Category(
        id: 'cat_legs',
        name: 'Legs',
        sortOrder: 7,
        createdAt: now,
      );

      when(() => categoryRepo.getAllCategories())
          .thenAnswer((_) async => [chestCat, legsCat]);
      when(() => exerciseRepo.getAllExercises())
          .thenAnswer((_) async => [bench, squat]);
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Push Day',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_1',
            routineDayId: 'day_5',
            exerciseId: 'ex_bench',
            sortOrder: 0,
            targetSets: 3,
            targetReps: 10,
            exerciseName: 'Barbell Bench Press',
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        ],
      );

      final bloc = buildBloc(() => friday);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      bloc.add(const ToggleWorkoutTimer());
      for (var s = 1; s <= 3; s++) {
        bloc.add(ToggleSetDone(exerciseId: 'ex_bench', setNumber: s));
      }
      bloc.add(const MarkExerciseDone('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Add extra exercise Squat (unperformed -> canRemoveExtra == true)
      bloc.add(const AddExtraExercise(exerciseId: 'ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.last.canRemoveExtra, isTrue);

      // Remove Squat while timer running & all remaining are done -> immediate prompt
      bloc.add(const RemoveExtraExercise('ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.length, 1);
      expect(bloc.state.showAllDonePrompt, isTrue);

      // Add Squat again and log set 1 -> canRemoveExtra becomes false and RemoveExtraExercise ignores it
      bloc.add(const DismissAllDonePrompt());
      bloc.add(const AddExtraExercise(exerciseId: 'ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const ToggleSetDone(exerciseId: 'ex_squat', setNumber: 1));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.last.canRemoveExtra, isFalse);

      bloc.add(const RemoveExtraExercise('ex_squat'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.length, 2);

      await bloc.close();
    },
  );

  test(
    'Completed sets are locked from editing, untoggling, or extra-set removal',
    () async {
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Push Day',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_1',
            routineDayId: 'day_5',
            exerciseId: 'ex_bench',
            sortOrder: 0,
            targetSets: 2,
            targetReps: 10,
            exerciseName: 'Barbell Bench Press',
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        ],
      );

      final bloc = buildBloc(() => friday);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Log Set 1 as 10 x 60 kg and mark complete.
      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_bench',
          setNumber: 1,
          reps: 10,
          weightKg: 60,
        ),
      );
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 1));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Attempting to edit or untoggle Set 1 now must be ignored.
      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_bench',
          setNumber: 1,
          reps: 99,
          weightKg: 150,
        ),
      );
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 1));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      var set1 = bloc.state.exercises.first.sets.first;
      expect(set1.isCompleted, isTrue);
      expect(set1.reps, 10);
      expect(set1.weightKg, 60);

      // Complete Set 2, add extra Set 3, complete Set 3 -> cannot remove Set 3.
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 2));
      bloc.add(const AddSetToExercise('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 3));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(
        const RemoveSetFromExercise(exerciseId: 'ex_bench', setNumber: 3),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.exercises.first.sets.length, 3);
      expect(bloc.state.exercises.first.sets.last.isCompleted, isTrue);

      await bloc.close();
    },
  );

  test(
    'Plank SEC updates when timer runs 60s and stops even after initial SEC input',
    () async {
      final plank = Exercise(
        id: 'ex_plank',
        name: 'Plank',
        categoryId: 'cat_abs',
        equipment: 'Bodyweight',
        trackingType: TrackingType.setsTime,
        defaultSets: 1,
        defaultDurationSec: 45,
        targetText: '45 s',
        createdAt: now,
        updatedAt: now,
      );
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Core',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_plank',
            routineDayId: 'day_5',
            exerciseId: 'ex_plank',
            sortOrder: 0,
            targetSets: 1,
            targetReps: 45,
            exerciseName: 'Plank',
            categoryId: 'cat_abs',
            categoryName: 'Abs / Core',
          ),
        ],
      );
      when(() => exerciseRepo.getAllExercises()).thenAnswer((_) async => [plank]);

      final bloc = buildBloc(() => friday);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // Enter 3 into SEC first
      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_plank',
          setNumber: 1,
          durationSec: 3,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.exercises.first.sets.first.durationSec, 3);

      // Start TIMER, advance 60 ticks, then stop TIMER
      bloc.add(const ToggleSetTimer(exerciseId: 'ex_plank', setNumber: 1));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      for (var i = 0; i < 60; i++) {
        bloc.add(const TickWorkoutTimer());
      }
      bloc.add(const ToggleSetTimer(exerciseId: 'ex_plank', setNumber: 1));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final set1 = bloc.state.exercises.first.sets.first;
      expect(set1.isTimerRunning, isFalse);
      expect(set1.elapsedTimerSec, 60);
      expect(set1.durationSec, 60);

      await bloc.close();
    },
  );

  test(
    'Data entry, sets, timers, and Done are strictly disabled until workout timer is started',
    () async {
      when(() => routineRepo.getDay(5)).thenAnswer(
        (_) async => RoutineDay(
          id: 'day_5',
          dayOfWeek: 5,
          name: 'Push Day',
          updatedAt: now,
        ),
      );
      when(() => routineRepo.getDayExercises('day_5')).thenAnswer(
        (_) async => const [
          RoutineExerciseItem(
            id: 're_1',
            routineDayId: 'day_5',
            exerciseId: 'ex_bench',
            sortOrder: 0,
            targetSets: 2,
            targetReps: 10,
            exerciseName: 'Barbell Bench Press',
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        ],
      );

      final bloc = buildBloc(() => friday);
      bloc.add(const LoadHomeWorkout());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.status, HomeStatus.notStarted);

      // All mutations before starting timer must be ignored (read-only)
      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_bench',
          setNumber: 1,
          reps: 10,
          weightKg: 60,
        ),
      );
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 1));
      bloc.add(const ToggleSetTimer(exerciseId: 'ex_bench', setNumber: 1));
      bloc.add(const AddSetToExercise('ex_bench'));
      bloc.add(const MarkExerciseDone('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.status, HomeStatus.notStarted);
      expect(bloc.state.exercises.first.sets.length, 2);
      expect(bloc.state.exercises.first.sets.first.reps, isNull);
      expect(bloc.state.exercises.first.sets.first.weightKg, isNull);
      expect(bloc.state.exercises.first.sets.first.isCompleted, isFalse);
      expect(bloc.state.exercises.first.isDone, isFalse);
      verifyNever(() => workoutRepo.createSession(any()));
      verifyNever(() => workoutRepo.updateSetLog(any()));

      // Start workout timer -> data entry & clearing & persistence work
      bloc.add(const ToggleWorkoutTimer());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.status, HomeStatus.running);

      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_bench',
          setNumber: 1,
          reps: 12,
          weightKg: 50,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets.first.reps, 12);
      expect(bloc.state.exercises.first.sets.first.weightKg, 50);

      // Clearing reps clears both state and persisted SetLog
      bloc.add(
        const UpdateSetValues(
          exerciseId: 'ex_bench',
          setNumber: 1,
          clearReps: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.exercises.first.sets.first.reps, isNull);
      expect(bloc.state.exercises.first.sets.first.weightKg, 50);

      // MarkExerciseDone is ignored until ALL sets are completed
      bloc.add(const MarkExerciseDone('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(bloc.state.exercises.first.isDone, isFalse);

      // Completing only set 1 of 2 is still not enough for MarkExerciseDone
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 1));
      bloc.add(const MarkExerciseDone('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(bloc.state.exercises.first.isDone, isFalse);

      // Completing set 2 enables MarkExerciseDone
      bloc.add(const ToggleSetDone(exerciseId: 'ex_bench', setNumber: 2));
      bloc.add(const MarkExerciseDone('ex_bench'));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(bloc.state.exercises.first.isDone, isTrue);

      await bloc.close();
    },
  );
}
