import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v1.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v2.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v3.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_manifest.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_validator.dart';
import 'package:ultimateworkouttracker/features/data_management/services/restore_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('Fresh install v3 seeds 12 categories and 260 unique exercises', () async {
    final appDb = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final db = await appDb.database;

    final cats = await db.query('categories', orderBy: 'sort_order ASC');
    expect(cats.length, 12);

    final exRows = await db.query('exercises');
    expect(exRows.length, 260);
    final namesByCat = {
      for (final r in exRows)
        '${r['category_id']}::${(r['name']! as String).toLowerCase()}',
    };
    expect(namesByCat.length, 260);

    await appDb.close();
  });

  test('Upgrade v2 -> v3 preserves IDs, set_logs, and custom exercises', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, v) async {
          await migrateToV1(db);
          await migrateToV2(db);
        },
      ),
    );
    final now = DateTime(2026, 12, 18).millisecondsSinceEpoch;
    await db.insert('categories', {
      'id': 'cat_back',
      'name': 'Back',
      'sort_order': 2,
      'is_default': 1,
      'created_at': now,
    });
    await db.insert('exercises', {
      'id': 'ex_lat_pulldown',
      'name': 'Lat Pulldown',
      'category_id': 'cat_back',
      'notes': null,
      'is_custom': 0,
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('exercises', {
      'id': 'custom_1',
      'name': 'My Custom Row',
      'category_id': 'cat_back',
      'notes': null,
      'is_custom': 1,
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('workout_sessions', {
      'id': 's_1',
      'name': 'Back',
      'started_at': now,
      'completed_at': now + 1000,
      'duration_seconds': 60,
    });
    await db.insert('exercise_logs', {
      'id': 'el_1',
      'session_id': 's_1',
      'exercise_id': 'ex_lat_pulldown',
      'sort_order': 0,
      'is_completed': 1,
    });
    await db.insert('set_logs', {
      'id': 'sl_1',
      'exercise_log_id': 'el_1',
      'set_number': 1,
      'weight_kg': 45.0,
      'reps': 10,
      'is_warmup': 0,
      'is_completed': 1,
    });

    await migrateToV3(db);

    final renamed = (await db.query(
      'exercises',
      where: 'id = ?',
      whereArgs: ['ex_lat_pulldown'],
    )).first;
    expect(renamed['name'], 'Lat Pulldown (Wide Grip)');
    expect(Exercise.fromMap(renamed).defaultReps, 12);

    final custom = (await db.query(
      'exercises',
      where: 'id = ?',
      whereArgs: ['custom_1'],
    )).first;
    expect(custom['name'], 'My Custom Row');

    final allEx = await db.query('exercises');
    expect(allEx.length, SeedExercises.items.length + 1);

    final setLogs = await db.query('set_logs', where: 'id = ?', whereArgs: ['sl_1']);
    expect(setLogs.length, 1);

    await db.close();
  });

  test('Restore old v2 backup migrates to v3 with no duplicates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final appDb = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    await appDb.database;

    final restoreService = RestoreService(
      appDatabase: appDb,
      settingsRepository: SettingsRepository(prefs),
    );
    final backup = ValidatedBackup(
      manifest: BackupManifest(
        backupFormatVersion: 1,
        appVersion: '1.2.0',
        dbSchemaVersion: 2,
        exportedAt: DateTime(2026, 12, 18),
        recordCounts: const {},
      ),
      tableRows: {
        'categories': [
          {
            'id': 'cat_back',
            'name': 'Back',
            'color_hex': '',
            'icon_name': 'fitness_center',
            'sort_order': '2',
            'is_default': '1',
            'created_at': '1000',
          },
        ],
        'exercises': [
          {
            'id': 'ex_lat_pulldown',
            'name': 'Lat Pulldown',
            'category_id': 'cat_back',
            'notes': '',
            'is_custom': '0',
            'created_at': '1000',
            'updated_at': '1000',
          },
        ],
        'routine_days': const [],
        'routine_exercises': const [],
        'workout_sessions': const [],
        'exercise_logs': const [],
        'set_logs': const [],
        'body_measurements': const [],
      },
      preferences: const {},
    );

    await restoreService.restore(backup);
    final db = await appDb.database;
    final exercises = await db.query('exercises');
    expect(exercises.length, 260);
    final lat = exercises.firstWhere((e) => e['id'] == 'ex_lat_pulldown');
    expect(lat['name'], 'Lat Pulldown (Wide Grip)');

    await appDb.close();
  });
}
