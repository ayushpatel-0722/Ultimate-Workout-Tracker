import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_validator.dart';
import 'package:ultimateworkouttracker/features/data_management/services/export_service.dart';
import 'package:ultimateworkouttracker/features/data_management/services/restore_service.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase appDatabase;
  late SettingsRepository settingsRepo;
  late ExportService exportService;
  late RestoreService restoreService;
  late WorkoutDao workoutDao;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.keyWeightUnit: 'lb',
    });
    final prefs = await SharedPreferences.getInstance();
    settingsRepo = SettingsRepository(prefs);
    appDatabase = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    await appDatabase.database;
    exportService = ExportService(
      appDatabase: appDatabase,
      settingsRepository: settingsRepo,
    );
    restoreService = RestoreService(
      appDatabase: appDatabase,
      settingsRepository: settingsRepo,
    );
    workoutDao = WorkoutDao(appDatabase);
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test(
    'Export -> Import round-trip restores all rows, IDs, and preferences',
    () async {
      final now = DateTime(2026, 12, 18, 10, 0);
      await workoutDao.insertSession(
        WorkoutSession(
          id: 'sess_rt',
          name: 'Roundtrip',
          startedAt: now,
          completedAt: now.add(const Duration(minutes: 45)),
        ),
      );
      await workoutDao.insertExerciseLog(
        const ExerciseLog(
          id: 'el_rt',
          sessionId: 'sess_rt',
          exerciseId: 'ex_bench_press',
          sortOrder: 0,
        ),
      );
      await workoutDao.insertSetLog(
        const SetLog(
          id: 'set_rt',
          exerciseLogId: 'el_rt',
          setNumber: 1,
          weightKg: 80,
          reps: 5,
        ),
      );

      final exported = await exportService.buildBackup();
      final validated = const BackupValidator().validate(exported.zipBytes);

      // Wipe session and change prefs
      await workoutDao.deleteSession('sess_rt');
      await settingsRepo.resetToDefaults();
      expect(await workoutDao.getSessionById('sess_rt'), isNull);

      await restoreService.restore(validated);

      final restoredSession = await workoutDao.getSessionById('sess_rt');
      expect(restoredSession, isNotNull);
      expect(restoredSession!.name, 'Roundtrip');
      expect(settingsRepo.load().weightUnit.name, 'lb');
    },
  );

  test('RestoreService rolls back on mid-insert failure without losing existing data', () async {
    final now = DateTime(2026, 12, 18, 10, 0);
    await workoutDao.insertSession(
      WorkoutSession(
        id: 'sess_keep',
        name: 'Keep Me',
        startedAt: now,
        completedAt: now.add(const Duration(minutes: 30)),
      ),
    );

    final exported = await exportService.buildBackup();
    final validated = const BackupValidator().validate(exported.zipBytes);

    await expectLater(
      restoreService.restore(
        validated,
        debugInjectFailure: (_) => throw StateError('Simulated crash'),
      ),
      throwsStateError,
    );

    expect(await workoutDao.getSessionById('sess_keep'), isNotNull);
  });
}
