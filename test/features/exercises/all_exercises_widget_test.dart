import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercise_detail_cubit.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercise_form_cubit.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_bloc.dart';
import 'package:ultimateworkouttracker/features/exercises/view/all_exercises_page.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class MockExerciseRepo extends Mock implements ExerciseRepository {}

class MockCategoryRepo extends Mock implements CategoryRepository {}

void main() {
  late MockExerciseRepo exerciseRepo;
  late MockCategoryRepo categoryRepo;
  late List<Exercise> storedExercises;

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
    registerFallbackValue(ProgressMetric.maxWeight);
    registerFallbackValue(ProgressRange.m3);
    registerFallbackValue(WeightUnit.kg);
  });

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    exerciseRepo = MockExerciseRepo();
    categoryRepo = MockCategoryRepo();
    storedExercises = [];

    when(() => categoryRepo.getAllCategories())
        .thenAnswer((_) async => [chestCat, legsCat]);
    when(() => categoryRepo.getCategoryById('cat_legs'))
        .thenAnswer((_) async => legsCat);
    when(
      () => exerciseRepo.getAllItems(
        categoryId: any(named: 'categoryId'),
        query: any(named: 'query'),
        includeArchived: any(named: 'includeArchived'),
      ),
    ).thenAnswer((_) async {
      return [
        for (final ex in storedExercises)
          ExerciseListItem(
            exercise: ex,
            categoryName: ex.categoryId == 'cat_legs' ? 'Legs' : 'Chest',
            categorySortOrder: ex.categoryId == 'cat_legs' ? 6 : 1,
          ),
      ];
    });
    when(
      () => exerciseRepo.existsByName(
        any(),
        any(),
        excludeId: any(named: 'excludeId'),
      ),
    ).thenAnswer((_) async => false);
    when(() => exerciseRepo.createExercise(any())).thenAnswer((inv) async {
      storedExercises.add(inv.positionalArguments[0] as Exercise);
    });
    when(() => exerciseRepo.getExerciseById(any())).thenAnswer((inv) async {
      final id = inv.positionalArguments[0] as String;
      for (final ex in storedExercises) {
        if (ex.id == id) return ex;
      }
      return null;
    });
    when(() => exerciseRepo.getStats(any(), any()))
        .thenAnswer((_) async => const ExerciseStats.empty());
    when(() => exerciseRepo.getProgress(any(), any(), any(), any()))
        .thenAnswer((_) async => const []);
    when(() => exerciseRepo.getRecentSessions(any(), any()))
        .thenAnswer((_) async => const []);
    when(() => exerciseRepo.hasHistory(any())).thenAnswer((_) async => false);
    when(() => exerciseRepo.isInAnyRoutine(any()))
        .thenAnswer((_) async => false);

    getIt
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<ExerciseRepository>(exerciseRepo)
      ..registerSingleton<CategoryRepository>(categoryRepo)
      ..registerFactory<ExercisesBloc>(
        () => ExercisesBloc(
          exerciseRepository: exerciseRepo,
          categoryRepository: categoryRepo,
        ),
      )
      ..registerFactory<ExerciseDetailCubit>(
        () => ExerciseDetailCubit(
          exerciseRepository: exerciseRepo,
          categoryRepository: categoryRepo,
        ),
      )
      ..registerFactory<ExerciseFormCubit>(
        () => ExerciseFormCubit(
          exerciseRepository: exerciseRepo,
          categoryRepository: categoryRepo,
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'Create Smith Machine Squat in Legs (Machine) -> appears with Custom pill -> open detail shows —',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AllExercisesPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap FAB
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Fill name
      await tester.enterText(
        find.byType(TextField).first,
        'Smith Machine Squat',
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Select Category = Legs
      await tester.tap(find.text('Chest'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Legs').last);
      await tester.pumpAndSettle();

      // Select Equipment = Machine
      await tester.tap(find.text('Barbell'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Machine').last);
      await tester.pumpAndSettle();

      // Save
      await tester.tap(find.text('Save exercise'));
      await tester.pumpAndSettle();

      // Row appears under LEGS with Custom pill
      expect(find.text('LEGS · 1'), findsOneWidget);
      expect(find.text('Smith Machine Squat'), findsOneWidget);
      expect(find.text('Custom'), findsOneWidget);

      // Open detail -> stat tiles show "—"
      await tester.tap(find.text('Smith Machine Squat'));
      await tester.pumpAndSettle();

      expect(find.text('Smith Machine Squat'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(3));
    },
  );
}
