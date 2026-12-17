import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_bloc.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_event.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_state.dart';

class _MockCategoryRepo extends Mock implements CategoryRepository {}

class _MockExerciseRepo extends Mock implements ExerciseRepository {}

void main() {
  late _MockCategoryRepo categoryRepo;
  late _MockExerciseRepo exerciseRepo;
  final now = DateTime(2026, 12, 18);

  final chest = Category(
    id: 'cat_chest',
    name: 'Chest',
    sortOrder: 1,
    createdAt: now,
  );
  final back = Category(
    id: 'cat_back',
    name: 'Back',
    sortOrder: 2,
    createdAt: now,
  );
  final bench = Exercise(
    id: 'ex_bench',
    name: 'Barbell Bench Press',
    categoryId: 'cat_chest',
    equipment: 'Barbell',
    createdAt: now,
    updatedAt: now,
  );
  final row = Exercise(
    id: 'ex_row',
    name: 'Barbell Row',
    categoryId: 'cat_back',
    equipment: 'Barbell',
    isCustom: true,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() {
    categoryRepo = _MockCategoryRepo();
    exerciseRepo = _MockExerciseRepo();
    when(() => categoryRepo.getCategoriesWithCount()).thenAnswer(
      (_) async => [
        CategoryWithCount(category: chest, exerciseCount: 1),
        CategoryWithCount(category: back, exerciseCount: 1),
      ],
    );
    when(() => exerciseRepo.getExercisesByCategory('cat_chest'))
        .thenAnswer((_) async => [bench]);
    when(() => exerciseRepo.getExercisesByCategory('cat_back'))
        .thenAnswer((_) async => [row]);
  });

  test('LoadCategories, ExpandCategory (only one open, cached), SearchCategories, RefreshCategories', () async {
    final bloc = CategoriesBloc(
      categoryRepository: categoryRepo,
      exerciseRepository: exerciseRepo,
    );

    bloc.add(const LoadCategories());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state, isA<CategoriesLoaded>());
    var loaded = bloc.state as CategoriesLoaded;
    expect(loaded.categories.length, 2);
    expect(loaded.expandedCategoryId, isNull);

    // Expand Chest
    bloc.add(const ExpandCategory('cat_chest'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    loaded = bloc.state as CategoriesLoaded;
    expect(loaded.expandedCategoryId, 'cat_chest');
    expect(loaded.exercisesByCategory['cat_chest'], [bench]);

    // Tap Chest again -> collapses
    bloc.add(const ExpandCategory('cat_chest'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    loaded = bloc.state as CategoriesLoaded;
    expect(loaded.expandedCategoryId, isNull);

    // Expand Back -> loads Back
    bloc.add(const ExpandCategory('cat_back'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    loaded = bloc.state as CategoriesLoaded;
    expect(loaded.expandedCategoryId, 'cat_back');
    expect(loaded.exercisesByCategory['cat_back'], [row]);

    // Search "chest" -> collapses Back since filtered out
    bloc.add(const SearchCategories('chest'));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    loaded = bloc.state as CategoriesLoaded;
    expect(loaded.filteredCategories.length, 1);
    expect(loaded.expandedCategoryId, isNull);

    // Clear search, expand Chest, RefreshCategories keeps expandedCategoryId
    bloc.add(const SearchCategories(''));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    bloc.add(const ExpandCategory('cat_chest'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    bloc.add(const RefreshCategories());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    loaded = bloc.state as CategoriesLoaded;
    expect(loaded.expandedCategoryId, 'cat_chest');

    await bloc.close();
  });
}
