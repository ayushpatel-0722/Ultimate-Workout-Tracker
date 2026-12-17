import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_bloc.dart';
import 'package:ultimateworkouttracker/features/categories/view/categories_screen.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class _MockCategoryRepo extends Mock implements CategoryRepository {}

class _MockExerciseRepo extends Mock implements ExerciseRepository {}

void main() {
  late _MockCategoryRepo categoryRepo;
  late _MockExerciseRepo exerciseRepo;
  final now = DateTime(2026, 12, 18);

  setUp(() async {
    await getIt.reset();
    categoryRepo = _MockCategoryRepo();
    exerciseRepo = _MockExerciseRepo();

    final chest = Category(
      id: 'cat_chest',
      name: 'Chest',
      iconName: 'fitness_center',
      sortOrder: 1,
      createdAt: now,
    );
    final bench = Exercise(
      id: 'ex_bench',
      name: 'Barbell Bench Press',
      categoryId: 'cat_chest',
      equipment: 'Barbell',
      isCustom: true,
      createdAt: now,
      updatedAt: now,
    );

    when(() => categoryRepo.getCategoriesWithCount()).thenAnswer(
      (_) async => [CategoryWithCount(category: chest, exerciseCount: 1)],
    );
    when(() => exerciseRepo.getExercisesByCategory('cat_chest'))
        .thenAnswer((_) async => [bench]);

    getIt.registerLazySingleton<CategoriesBloc>(
      () => CategoriesBloc(
        categoryRepository: categoryRepo,
        exerciseRepository: exerciseRepo,
      ),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('CategoriesScreen expands category and shows exercise + Custom badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromType(AppThemeType.darkGym),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CategoriesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Chest'), findsOneWidget);
    expect(find.text('1 exercise'), findsOneWidget);

    await tester.tap(find.text('Chest'));
    await tester.pumpAndSettle();

    expect(find.text('01'), findsOneWidget);
    expect(find.text('Barbell Bench Press'), findsOneWidget);
    expect(find.text('Custom'), findsOneWidget);
  });
}
