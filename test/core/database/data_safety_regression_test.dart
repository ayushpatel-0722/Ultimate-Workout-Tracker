import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_manifest.dart';
import 'package:ultimateworkouttracker/features/data_management/services/export_service.dart';

void main() {
  test(
    'DB constants, model maps, preference keys, and backup schema are intact',
    () async {
      expect(AppDatabase.dbName, 'gym_tracker.db');
      expect(AppDatabase.currentVersion, 4);
      expect(BackupManifest.currentFormatVersion, 1);

      // Preferences round-trip under exact existing keys
      SharedPreferences.setMockInitialValues({
        SettingsRepository.keyWeightUnit: 'lb',
        SettingsRepository.keyDistanceUnit: 'mi',
        SettingsRepository.keyDefaultRestSeconds: 120,
        SettingsRepository.keyFirstDayOfWeek: 7,
        SettingsRepository.keyHeightUnit: 'in',
        SettingsRepository.keyBmiScale: 'asian',
        SettingsRepository.keyBodyGoal: 'Build muscle',
        SettingsRepository.keyOnboardingSeen: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsRepository(prefs).load();
      expect(settings.weightUnit, WeightUnit.lb);
      expect(settings.distanceUnit, DistanceUnit.mi);
      expect(settings.defaultRestSeconds, 120);
      expect(settings.firstDayOfWeek, 7);
      expect(settings.heightUnit, HeightUnit.inches);
      expect(settings.bmiScale, BmiScale.asian);
      expect(settings.bodyGoal, 'Build muscle');

      // Model toMap / fromMap round-trips preserve exact SQL column names
      final now = DateTime(2026, 12, 18, 18, 30);
      final session = WorkoutSession(
        id: 's_1',
        routineDayId: 'day_1',
        name: 'Chest & Triceps',
        startedAt: now,
        completedAt: now.add(const Duration(minutes: 45)),
        durationSeconds: 2700,
        notes: 'Strong session',
      );
      expect(WorkoutSession.fromMap(session.toMap()), session);

      const exLog = ExerciseLog(
        id: 'el_1',
        sessionId: 's_1',
        exerciseId: 'ex_1',
        sortOrder: 0,
        isCompleted: true,
      );
      expect(ExerciseLog.fromMap(exLog.toMap()), exLog);

      final setLog = SetLog(
        id: 'sl_1',
        exerciseLogId: 'el_1',
        setNumber: 1,
        weightKg: 80.0,
        reps: 8,
        isCompleted: true,
        completedAt: now,
      );
      expect(SetLog.fromMap(setLog.toMap()), setLog);

      final body = BodyMeasurement(
        id: 'bm_1',
        date: '2026-12-18',
        heightCm: 175.0,
        weightKg: 75.0,
        bodyFatPct: 20.5,
        createdAt: now,
        updatedAt: now,
      );
      expect(BodyMeasurement.fromMap(body.toMap()), body);

      // Backup CSV table names are unchanged
      expect(BackupSchema.tables.map((t) => t.tableName).toList(), [
        'categories',
        'exercises',
        'routine_days',
        'routine_exercises',
        'workout_sessions',
        'exercise_logs',
        'set_logs',
        'body_measurements',
      ]);
    },
  );
}
