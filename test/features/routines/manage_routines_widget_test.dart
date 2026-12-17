import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_bloc.dart';
import 'package:ultimateworkouttracker/features/routines/view/manage_routines_page.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class MockRoutineRepo extends Mock implements RoutineRepository {}

class MockCategoryRepo extends Mock implements CategoryRepository {}

class MockExerciseRepo extends Mock implements ExerciseRepository {}

void main() {
  late MockRoutineRepo routineRepo;
  late MockCategoryRepo categoryRepo;
  late MockExerciseRepo exerciseRepo;
  late List<RoutineExerciseItem> mondayItems;

  final now = DateTime(2026, 12, 18);
  final chestCat = Category(
    id: 'cat_chest',
    name: 'Chest',
    iconName: 'fitness_center',
    sortOrder: 1,
    createdAt: now,
  );
  final bench = Exercise(
    id: 'ex_bench_press',
    name: 'Barbell Bench Press',
    categoryId: 'cat_chest',
    createdAt: now,
    updatedAt: now,
  );
  final fly = Exercise(
    id: 'ex_cable_fly',
    name: 'Cable Fly',
    categoryId: 'cat_chest',
    createdAt: now,
    updatedAt: now,
  );

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    routineRepo = MockRoutineRepo();
    categoryRepo = MockCategoryRepo();
    exerciseRepo = MockExerciseRepo();
    mondayItems = [];

    final monday = RoutineDay(
      id: 'day_1',
      dayOfWeek: 1,
      name: 'Monday',
      updatedAt: now,
    );

    when(() => routineRepo.getAllRoutineDays())
        .thenAnswer((_) async => [monday]);
    when(() => routineRepo.getDayExercises('day_1'))
        .thenAnswer((_) async => List.of(mondayItems));
    when(() => routineRepo.getDayExerciseCounts())
        .thenAnswer((_) async => {'day_1': mondayItems.length});
    when(() => routineRepo.getCategoryExerciseCounts())
        .thenAnswer((_) async => {'cat_chest': 2});
    when(() => routineRepo.addExercises('day_1', any())).thenAnswer((
      inv,
    ) async {
      final items =
          inv.positionalArguments[1] as List<({String exerciseId, int sets})>;
      for (final item in items) {
        final ex = item.exerciseId == bench.id ? bench : fly;
        mondayItems.add(
          RoutineExerciseItem(
            id: 're_${ex.id}',
            routineDayId: 'day_1',
            exerciseId: ex.id,
            sortOrder: mondayItems.length,
            targetSets: item.sets,
            targetReps: 10,
            exerciseName: ex.name,
            categoryId: 'cat_chest',
            categoryName: 'Chest',
          ),
        );
      }
      return items.length;
    });

    when(() => categoryRepo.getAllCategories())
        .thenAnswer((_) async => [chestCat]);
    when(() => exerciseRepo.getExercisesByCategory('cat_chest'))
        .thenAnswer((_) async => [bench, fly]);

    getIt
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<RoutineRepository>(routineRepo)
      ..registerSingleton<CategoryRepository>(categoryRepo)
      ..registerSingleton<ExerciseRepository>(exerciseRepo)
      ..registerFactory<RoutinesBloc>(
        () => RoutinesBloc(
          routineRepository: routineRepo,
          todayProvider: () => 1,
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'Add Exercise sheet: pick Chest, tick 2, set sets to 4, Add to Monday',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ManageRoutinesPage(initialWeekday: 1),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state visible
      expect(find.text('No exercises for Monday yet'), findsOneWidget);

      // Open Add Exercise sheet via FAB
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Step 1: pick Chest
      expect(find.text('Step 1 of 3'), findsOneWidget);
      await tester.tap(find.text('Chest'));
      await tester.pumpAndSettle();

      // Step 2: tick 2 exercises
      expect(find.text('Step 2 of 3'), findsOneWidget);
      await tester.tap(find.text('Barbell Bench Press'));
      await tester.pump();
      await tester.tap(find.text('Cable Fly'));
      await tester.pump();

      await tester.tap(find.text('Next (2 selected)'));
      await tester.pumpAndSettle();

      // Step 3: set Cable Fly sets from 3 -> 4 (Bench Press is already 4)
      expect(find.text('Step 3 of 3'), findsOneWidget);
      final addIcons = find.byIcon(Icons.add_outlined);
      await tester.tap(addIcons.last);
      await tester.pump();

      await tester.tap(find.text('Add to Monday'));
      await tester.pumpAndSettle();

      // List shows 2 new rows under Chest with "4 sets"
      expect(find.text('Chest'), findsOneWidget);
      expect(find.text('Barbell Bench Press'), findsOneWidget);
      expect(find.text('Cable Fly'), findsOneWidget);
      expect(find.text('4 sets'), findsNWidgets(2));
    },
  );
}
