import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/dao/category_dao.dart';
import 'package:ultimateworkouttracker/data/dao/exercise_dao.dart';
import 'package:ultimateworkouttracker/data/dao/routine_dao.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/workout_repository.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/theme_cubit.dart';

final GetIt getIt = GetIt.instance;

/// Registers core services, DAOs, repositories, and app-wide cubits.
Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton<AppDatabase>(AppDatabase.new)
    // DAOs
    ..registerLazySingleton<CategoryDao>(() => CategoryDao(getIt()))
    ..registerLazySingleton<ExerciseDao>(() => ExerciseDao(getIt()))
    ..registerLazySingleton<RoutineDao>(() => RoutineDao(getIt()))
    ..registerLazySingleton<WorkoutDao>(() => WorkoutDao(getIt()))
    // Repositories
    ..registerLazySingleton<CategoryRepository>(
      () => CategoryRepository(getIt()),
    )
    ..registerLazySingleton<ExerciseRepository>(
      () => ExerciseRepository(getIt()),
    )
    ..registerLazySingleton<RoutineRepository>(() => RoutineRepository(getIt()))
    ..registerLazySingleton<WorkoutRepository>(() => WorkoutRepository(getIt()))
    // Cubits
    ..registerLazySingleton<ThemeCubit>(() => ThemeCubit(getIt()));
}
