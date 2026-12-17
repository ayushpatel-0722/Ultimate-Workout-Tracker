import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercise_form_cubit.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_bloc.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_event.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_state.dart';

class MockExerciseRepo extends Mock implements ExerciseRepository {}

class MockCategoryRepo extends Mock implements CategoryRepository {}

void main() {
  late MockExerciseRepo exerciseRepo;
  late MockCategoryRepo categoryRepo;
  final now = DateTime(2026, 12, 18);

  final chestCat = Category(
    id: 'cat_chest',
    name: 'Chest',
    sortOrder: 1,
    createdAt: now,
  );
  final legsCat = Category(
    id: 'cat_legs',
    name: 'Legs',
    sortOrder: 6,
    createdAt: now,
  );

  final bench = ExerciseListItem(
    exercise: Exercise(
      id: 'ex_bench',
      name: 'Barbell Bench Press',
      categoryId: 'cat_chest',
      createdAt: now,
      updatedAt: now,
    ),
    categoryName: 'Chest',
    categorySortOrder: 1,
  );

  final archivedFly = ExerciseListItem(
    exercise: Exercise(
      id: 'ex_fly',
      name: 'Cable Fly',
      categoryId: 'cat_chest',
      isArchived: true,
      createdAt: now,
      updatedAt: now,
    ),
    categoryName: 'Chest',
    categorySortOrder: 1,
  );

  setUpAll(() {
    registerFallbackValue(
      Exercise(
        id: 'fallback',
        name: 'Fallback',
        categoryId: 'cat_chest',
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  setUp(() {
    exerciseRepo = MockExerciseRepo();
    categoryRepo = MockCategoryRepo();

    when(() => categoryRepo.getAllCategories())
        .thenAnswer((_) async => [chestCat, legsCat]);
    when(
      () => exerciseRepo.getAllItems(
        categoryId: any(named: 'categoryId'),
        query: any(named: 'query'),
        includeArchived: false,
      ),
    ).thenAnswer((_) async => [bench]);
    when(
      () => exerciseRepo.getAllItems(
        categoryId: any(named: 'categoryId'),
        query: any(named: 'query'),
        includeArchived: true,
      ),
    ).thenAnswer((_) async => [bench, archivedFly]);
    when(
      () => exerciseRepo.existsByName(
        any(),
        any(),
        excludeId: any(named: 'excludeId'),
      ),
    ).thenAnswer((_) async => false);
    when(() => exerciseRepo.createExercise(any())).thenAnswer((_) async {});
  });

  blocTest<ExercisesBloc, ExercisesState>(
    'ExercisesBloc filters by category, search query, and showArchived',
    build: () => ExercisesBloc(
      exerciseRepository: exerciseRepo,
      categoryRepository: categoryRepo,
    ),
    act: (bloc) async {
      bloc.add(const LoadExercises());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const FilterByCategory('cat_chest'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchExercises('bench'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      bloc.add(const ToggleShowArchived(true));
    },
    expect: () => [
      isA<ExercisesLoaded>().having((s) => s.sections.length, 'sections', 1),
      isA<ExercisesLoaded>().having(
        (s) => s.selectedCategoryId,
        'cat',
        'cat_chest',
      ),
      isA<ExercisesLoaded>().having((s) => s.searchQuery, 'query', 'bench'),
      isA<ExercisesLoaded>()
          .having((s) => s.showArchived, 'showArchived', true)
          .having((s) => s.sections.first.items.length, 'items', 2),
    ],
  );

  blocTest<ExerciseFormCubit, ExerciseFormState>(
    'ExerciseFormCubit validates duplicate name and saves valid exercise',
    build: () {
      when(
        () => exerciseRepo.existsByName(
          'Barbell Bench Press',
          'cat_chest',
          excludeId: any(named: 'excludeId'),
        ),
      ).thenAnswer((_) async => true);

      return ExerciseFormCubit(
        exerciseRepository: exerciseRepo,
        categoryRepository: categoryRepo,
      );
    },
    act: (cubit) async {
      await cubit.init();
      cubit.updateName('Barbell Bench Press');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      cubit.updateName('Smith Machine Squat');
      await cubit.updateCategory('cat_legs');
      cubit.updateEquipment('Machine');
      cubit.updateTrackingType(TrackingType.weightReps);
      await cubit.save();
    },
    verify: (_) {
      verify(() => exerciseRepo.createExercise(any())).called(1);
    },
  );
}
