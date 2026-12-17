import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/dao/body_dao.dart';
import 'package:ultimateworkouttracker/data/dao/category_dao.dart';
import 'package:ultimateworkouttracker/data/dao/exercise_dao.dart';
import 'package:ultimateworkouttracker/data/dao/routine_dao.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/repositories/body_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/workout_repository.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_bloc.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_cubit.dart';
import 'package:ultimateworkouttracker/features/body/bloc/measurement_form_cubit.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_bloc.dart';
import 'package:ultimateworkouttracker/features/data_management/bloc/export_cubit.dart';
import 'package:ultimateworkouttracker/features/data_management/bloc/import_bloc.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_validator.dart';
import 'package:ultimateworkouttracker/features/data_management/services/export_service.dart';
import 'package:ultimateworkouttracker/features/data_management/services/import_service.dart';
import 'package:ultimateworkouttracker/features/data_management/services/restore_service.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercise_detail_cubit.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercise_form_cubit.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_bloc.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_bloc.dart';
import 'package:ultimateworkouttracker/features/health/data/repositories/health_repository.dart';
import 'package:ultimateworkouttracker/features/health/data/services/health_service.dart';
import 'package:ultimateworkouttracker/features/history/bloc/day_detail_cubit.dart';
import 'package:ultimateworkouttracker/features/history/bloc/exercise_timeline_cubit.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_bloc.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_filter_cubit.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_bloc.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_bloc.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/account_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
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
    ..registerLazySingleton<BodyDao>(() => BodyDao(getIt()))
    // Repositories
    ..registerLazySingleton<BodyRepository>(() => BodyRepository(getIt()))
    ..registerLazySingleton<CategoryRepository>(
      () => CategoryRepository(getIt()),
    )
    ..registerLazySingleton<ExerciseRepository>(
      () => ExerciseRepository(getIt(), getIt()),
    )
    ..registerLazySingleton<RoutineRepository>(() => RoutineRepository(getIt()))
    ..registerLazySingleton<WorkoutRepository>(() => WorkoutRepository(getIt()))
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepository(getIt(), getIt()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepository(getIt()),
    )
    // Data Management Services
    ..registerLazySingleton<BackupValidator>(BackupValidator.new)
    ..registerLazySingleton<ExportService>(
      () => ExportService(appDatabase: getIt(), settingsRepository: getIt()),
    )
    ..registerLazySingleton<RestoreService>(
      () => RestoreService(appDatabase: getIt(), settingsRepository: getIt()),
    )
    ..registerLazySingleton<ImportService>(
      () => ImportService(validator: getIt(), restoreService: getIt()),
    )
    // Health Integration
    ..registerLazySingleton<HealthService>(HealthService.new)
    ..registerLazySingleton<HealthRepository>(
      () => HealthRepository(service: getIt(), prefs: getIt()),
    )
    ..registerLazySingleton<HealthBloc>(() => HealthBloc(repository: getIt()))
    // Cubits / Blocs
    ..registerLazySingleton<ThemeCubit>(() => ThemeCubit(getIt()))
    ..registerLazySingleton<SettingsCubit>(
      () => SettingsCubit(getIt(), getIt()),
    )
    ..registerLazySingleton<AccountCubit>(() => AccountCubit(getIt()))
    ..registerFactory<ExportCubit>(() => ExportCubit(getIt()))
    ..registerFactory<ImportBloc>(
      () => ImportBloc(getIt(), historyRepository: getIt()),
    )
    ..registerFactory<BodyBloc>(() => BodyBloc(bodyRepository: getIt()))
    ..registerFactory<CompareCubit>(CompareCubit.new)
    ..registerFactory<MeasurementFormCubit>(
      () => MeasurementFormCubit(bodyRepository: getIt()),
    )
    ..registerFactory<RoutinesBloc>(
      () => RoutinesBloc(
        routineRepository: getIt(),
        workoutRepository: getIt(),
        historyRepository: getIt(),
      ),
    )
    ..registerFactory<ExercisesBloc>(
      () => ExercisesBloc(
        exerciseRepository: getIt(),
        categoryRepository: getIt(),
      ),
    )
    ..registerFactory<ExerciseDetailCubit>(
      () => ExerciseDetailCubit(
        exerciseRepository: getIt(),
        categoryRepository: getIt(),
      ),
    )
    ..registerFactory<ExerciseFormCubit>(
      () => ExerciseFormCubit(
        exerciseRepository: getIt(),
        categoryRepository: getIt(),
      ),
    )
    ..registerLazySingleton<HistoryFilterCubit>(
      () => HistoryFilterCubit(
        historyRepository: getIt(),
        categoryRepository: getIt(),
      ),
    )
    ..registerFactory<HistoryBloc>(
      () => HistoryBloc(historyRepository: getIt()),
    )
    ..registerFactory<DayDetailCubit>(
      () => DayDetailCubit(historyRepository: getIt()),
    )
    ..registerFactory<ExerciseTimelineCubit>(
      () => ExerciseTimelineCubit(
        exerciseRepository: getIt(),
        historyRepository: getIt(),
      ),
    )
    ..registerLazySingleton<CategoriesBloc>(
      () => CategoriesBloc(
        categoryRepository: getIt(),
        exerciseRepository: getIt(),
      ),
    )
    ..registerFactory<HomeBloc>(
      () => HomeBloc(
        routineRepository: getIt(),
        exerciseRepository: getIt(),
        categoryRepository: getIt(),
        workoutRepository: getIt(),
        settingsRepository: getIt(),
        historyRepository: getIt(),
      ),
    );
}
