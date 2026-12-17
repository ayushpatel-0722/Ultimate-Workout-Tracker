import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_categories.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_default_routine.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repo, [this._appDatabase]) : super(_repo.load());

  final SettingsRepository _repo;
  final AppDatabase? _appDatabase;

  void reload() => emit(_repo.load());

  Future<void> setWeightUnit(WeightUnit unit) async {
    await _repo.setWeightUnit(unit);
    emit(state.copyWith(weightUnit: unit));
  }

  Future<void> setDistanceUnit(DistanceUnit unit) async {
    await _repo.setDistanceUnit(unit);
    emit(state.copyWith(distanceUnit: unit));
  }

  Future<void> setDefaultRestSeconds(int seconds) async {
    await _repo.setDefaultRestSeconds(seconds);
    emit(state.copyWith(defaultRestSeconds: seconds));
  }

  Future<void> setSoundAndVibration(bool value) async {
    await _repo.setSoundAndVibration(value);
    emit(state.copyWith(soundAndVibration: value));
  }

  Future<void> setAutoStartWorkout(bool value) async {
    await _repo.setAutoStartWorkout(value);
    emit(state.copyWith(autoStartWorkout: value));
  }

  Future<void> setKeepScreenOn(bool value) async {
    await _repo.setKeepScreenOn(value);
    emit(state.copyWith(keepScreenOn: value));
  }

  Future<void> setFirstDayOfWeek(int weekday) async {
    await _repo.setFirstDayOfWeek(weekday);
    emit(state.copyWith(firstDayOfWeek: weekday));
  }

  Future<void> setHeightUnit(HeightUnit unit) async {
    await _repo.setHeightUnit(unit);
    emit(state.copyWith(heightUnit: unit));
  }

  Future<void> setBmiScale(BmiScale scale) async {
    await _repo.setBmiScale(scale);
    emit(state.copyWith(bmiScale: scale));
  }

  Future<void> setBodyGoal(String goal) async {
    await _repo.setBodyGoal(goal);
    emit(state.copyWith(bodyGoal: goal));
  }

  Future<void> toggleMeasurementGroup(String groupId, bool enabled) async {
    final next = Set<String>.from(state.enabledMeasurementGroups);
    if (enabled) {
      next.add(groupId);
    } else {
      next.remove(groupId);
    }
    await _repo.setMeasurementGroups(next);
    emit(state.copyWith(enabledMeasurementGroups: next));
  }

  /// Deletes all user data in ONE transaction (keeping schema), re-runs
  /// seeders (categories, built-in exercises, 7 routine_days), and resets
  /// preferences to defaults (onboarding_seen = false).
  Future<void> resetAllData() async {
    final db = await _appDatabase?.database;
    if (db != null) {
      await db.transaction((txn) async {
        await txn.delete('set_logs');
        await txn.delete('exercise_logs');
        await txn.delete('workout_sessions');
        await txn.delete('routine_exercises');
        await txn.delete('routine_days');
        await txn.delete('exercises');
        await txn.delete('categories');

        final tables = await txn.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='body_measurements'",
        );
        if (tables.isNotEmpty) {
          await txn.delete('body_measurements');
        }

        final now = DateTime.now();
        await SeedCategories.seed(txn, now);
        await SeedExercises.seed(txn, now);
        await SeedDefaultRoutine.seed(txn, now);
      });
    }

    await _repo.resetToDefaults();
    emit(const AppSettings());
  }
}
