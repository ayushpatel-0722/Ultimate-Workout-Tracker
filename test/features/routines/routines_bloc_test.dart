import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_bloc.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_event.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_state.dart';

class MockRoutineRepository extends Mock implements RoutineRepository {}

void main() {
  late MockRoutineRepository mockRepo;
  final now = DateTime(2026, 12, 18);

  final mon = RoutineDay(
    id: 'day_1',
    dayOfWeek: 1,
    name: 'Chest & Triceps',
    updatedAt: now,
  );
  final tue = RoutineDay(
    id: 'day_2',
    dayOfWeek: 2,
    name: 'Back & Biceps',
    updatedAt: now,
  );
  final sun = RoutineDay(
    id: 'day_7',
    dayOfWeek: 7,
    name: 'Sunday',
    isRestDay: true,
    updatedAt: now,
  );

  const benchItem = RoutineExerciseItem(
    id: 're_1',
    routineDayId: 'day_1',
    exerciseId: 'ex_bench_press',
    sortOrder: 0,
    targetSets: 4,
    targetReps: 8,
    exerciseName: 'Barbell Bench Press',
    categoryId: 'cat_chest',
    categoryName: 'Chest',
  );

  setUpAll(() {
    registerFallbackValue(
      const RoutineExercise(
        id: 're_fallback',
        routineDayId: 'day_1',
        exerciseId: 'ex_bench_press',
        sortOrder: 0,
      ),
    );
  });

  setUp(() {
    mockRepo = MockRoutineRepository();
    when(() => mockRepo.getAllRoutineDays())
        .thenAnswer((_) async => [mon, tue, sun]);
    when(() => mockRepo.getDayExercises('day_1'))
        .thenAnswer((_) async => [benchItem]);
    when(() => mockRepo.getDayExercises('day_2')).thenAnswer((_) async => []);
    when(() => mockRepo.getDayExercises('day_7')).thenAnswer((_) async => []);
    when(() => mockRepo.getDayExerciseCounts())
        .thenAnswer((_) async => {'day_1': 1});
    when(() => mockRepo.setRestDay(any(), any())).thenAnswer((_) async {});
    when(() => mockRepo.removeExerciseFromDay(any()))
        .thenAnswer((_) async => 1);
    when(() => mockRepo.restoreExercise(any())).thenAnswer((_) async {});
    when(() => mockRepo.addExercises(any(), any())).thenAnswer((_) async => 1);
  });

  blocTest<RoutinesBloc, RoutinesState>(
    'SelectDay switches selectedWeekday and reloads exercises',
    build: () =>
        RoutinesBloc(routineRepository: mockRepo, todayProvider: () => 1),
    act: (bloc) async {
      bloc.add(const LoadRoutines(initialWeekday: 1));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SelectDay(2));
    },
    expect: () => [
      isA<RoutinesLoaded>().having((s) => s.selectedWeekday, 'weekday', 1),
      isA<RoutinesLoaded>()
          .having((s) => s.selectedWeekday, 'weekday', 2)
          .having((s) => s.day.name, 'day.name', 'Back & Biceps'),
    ],
  );

  blocTest<RoutinesBloc, RoutinesState>(
    'ToggleRestDay persists rest flag',
    build: () =>
        RoutinesBloc(routineRepository: mockRepo, todayProvider: () => 1),
    act: (bloc) async {
      bloc.add(const LoadRoutines(initialWeekday: 1));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ToggleRestDay(true));
    },
    verify: (_) {
      verify(() => mockRepo.setRestDay('day_1', true)).called(1);
    },
  );

  blocTest<RoutinesBloc, RoutinesState>(
    'RemoveExercise and UndoRemove remove then restore item',
    build: () =>
        RoutinesBloc(routineRepository: mockRepo, todayProvider: () => 1),
    act: (bloc) async {
      bloc.add(const LoadRoutines(initialWeekday: 1));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const RemoveExercise('re_1'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const UndoRemove());
    },
    verify: (_) {
      verify(() => mockRepo.removeExerciseFromDay('re_1')).called(1);
      verify(() => mockRepo.restoreExercise(any())).called(1);
    },
  );

  blocTest<RoutinesBloc, RoutinesState>(
    'AddExercises calls repository addExercises',
    build: () =>
        RoutinesBloc(routineRepository: mockRepo, todayProvider: () => 1),
    act: (bloc) async {
      bloc.add(const LoadRoutines(initialWeekday: 1));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AddExercises([(exerciseId: 'ex_cable_fly', sets: 4)]));
    },
    verify: (_) {
      verify(
        () => mockRepo.addExercises('day_1', [
          (exerciseId: 'ex_cable_fly', sets: 4),
        ]),
      ).called(1);
    },
  );
}
