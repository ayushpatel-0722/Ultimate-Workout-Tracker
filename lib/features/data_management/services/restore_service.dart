import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/database/migrations/v3.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_validator.dart';
import 'package:ultimateworkouttracker/features/data_management/services/export_service.dart';

class RestoreService {
  RestoreService({
    required AppDatabase appDatabase,
    required SettingsRepository settingsRepository,
  }) : _appDatabase = appDatabase,
       _settingsRepository = settingsRepository;

  final AppDatabase _appDatabase;
  final SettingsRepository _settingsRepository;

  static const List<String> _deleteOrder = [
    'set_logs',
    'exercise_logs',
    'workout_sessions',
    'routine_exercises',
    'routine_days',
    'body_measurements',
    'exercises',
    'categories',
  ];

  static const List<String> _insertOrder = [
    'categories',
    'exercises',
    'routine_days',
    'routine_exercises',
    'workout_sessions',
    'exercise_logs',
    'set_logs',
    'body_measurements',
  ];

  Future<Map<String, int>> getCurrentCounts() async {
    final db = await _appDatabase.database;
    final counts = <String, int>{};
    for (final spec in BackupSchema.tables) {
      final exists = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [spec.tableName],
      );
      if (exists.isEmpty) {
        counts[spec.fileName] = 0;
        continue;
      }
      final res = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM ${spec.tableName}',
      );
      counts[spec.fileName] = (res.first['c']! as num).toInt();
    }
    return counts;
  }

  Future<bool> hasExistingUserData() async {
    final db = await _appDatabase.database;
    Future<int> countWhere(String table, [String? where]) async {
      final exists = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [table],
      );
      if (exists.isEmpty) return 0;
      final q = where == null
          ? 'SELECT COUNT(*) AS c FROM $table'
          : 'SELECT COUNT(*) AS c FROM $table WHERE $where';
      final res = await db.rawQuery(q);
      return (res.first['c']! as num).toInt();
    }

    if (await countWhere('workout_sessions') > 0) return true;
    if (await countWhere('body_measurements') > 0) return true;
    if (await countWhere('routine_exercises') > 0) return true;
    if (await countWhere('exercises', 'is_custom = 1') > 0) return true;
    return false;
  }

  /// Restores [backup] in ONE atomic transaction.
  /// Any error rolls back so existing data remains intact.
  Future<void> restore(
    ValidatedBackup backup, {
    void Function(int stepIndex, String stepLabel)? onProgress,
    void Function(Transaction txn)? debugInjectFailure,
  }) async {
    final db = await _appDatabase.database;

    onProgress?.call(0, 'Safety copy created');
    onProgress?.call(1, 'Backup validated');

    await db.transaction((txn) async {
      for (final table in _deleteOrder) {
        final exists = await txn.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
          [table],
        );
        if (exists.isNotEmpty) {
          await txn.delete(table);
        }
      }

      var stepIdx = 2;
      for (final table in _insertOrder) {
        onProgress?.call(stepIdx++, table);
        final exists = await txn.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
          [table],
        );
        if (exists.isEmpty) continue;

        final rows = backup.tableRows[table] ?? const [];
        final batch = txn.batch();
        for (final row in rows) {
          batch.insert(
            table,
            _coerceRowTypes(table, row),
            conflictAlgorithm: ConflictAlgorithm.abort,
          );
        }
        await batch.commit(noResult: true);
      }

      if (backup.manifest.dbSchemaVersion < 3) {
        await migrateToV3(txn);
      }

      if (debugInjectFailure != null) {
        debugInjectFailure(txn);
      }

      final fkErrors = await txn.rawQuery('PRAGMA foreign_key_check');
      if (fkErrors.isNotEmpty) {
        throw const BackupValidationException('Broken links between tables');
      }
    });

    onProgress?.call(10, 'Final check');
    await _settingsRepository.restorePreferences(backup.preferences);
  }

  Map<String, Object?> _coerceRowTypes(String table, Map<String, String> row) {
    Object? intOrNull(String? v) =>
        (v == null || v.isEmpty) ? null : int.parse(v);
    Object? doubleOrNull(String? v) =>
        (v == null || v.isEmpty) ? null : double.parse(v);
    Object? textOrNull(String? v) => (v == null || v.isEmpty) ? null : v;

    return switch (table) {
      'categories' => {
        'id': row['id'],
        'name': row['name'],
        'color_hex': textOrNull(row['color_hex']),
        'icon_name': textOrNull(row['icon_name']),
        'sort_order': intOrNull(row['sort_order']) ?? 0,
        'is_default': intOrNull(row['is_default']) ?? 0,
        'created_at': intOrNull(row['created_at']) ?? 0,
      },
      'exercises' => {
        'id': row['id'],
        'name': row['name'],
        'category_id': row['category_id'],
        'notes': textOrNull(row['notes']),
        'is_custom': intOrNull(row['is_custom']) ?? 0,
        'created_at': intOrNull(row['created_at']) ?? 0,
        'updated_at': intOrNull(row['updated_at']) ?? 0,
      },
      'routine_days' => {
        'id': row['id'],
        'day_of_week': intOrNull(row['day_of_week']) ?? 1,
        'name': row['name'],
        'is_rest_day': intOrNull(row['is_rest_day']) ?? 0,
        'updated_at': intOrNull(row['updated_at']) ?? 0,
      },
      'routine_exercises' => {
        'id': row['id'],
        'routine_day_id': row['routine_day_id'],
        'exercise_id': row['exercise_id'],
        'sort_order': intOrNull(row['sort_order']) ?? 0,
        'target_sets': intOrNull(row['target_sets']) ?? 3,
        'target_reps': intOrNull(row['target_reps']) ?? 10,
        'rest_seconds': intOrNull(row['rest_seconds']),
      },
      'workout_sessions' => {
        'id': row['id'],
        'routine_day_id': textOrNull(row['routine_day_id']),
        'name': row['name'],
        'started_at': intOrNull(row['started_at']) ?? 0,
        'completed_at': intOrNull(row['completed_at']),
        'duration_seconds': intOrNull(row['duration_seconds']) ?? 0,
        'notes': textOrNull(row['notes']),
      },
      'exercise_logs' => {
        'id': row['id'],
        'session_id': row['session_id'],
        'exercise_id': row['exercise_id'],
        'sort_order': intOrNull(row['sort_order']) ?? 0,
        'notes': textOrNull(row['notes']),
        'is_completed': intOrNull(row['is_completed']) ?? 0,
      },
      'set_logs' => {
        'id': row['id'],
        'exercise_log_id': row['exercise_log_id'],
        'set_number': intOrNull(row['set_number']) ?? 1,
        'weight_kg': doubleOrNull(row['weight_kg']) ?? 0.0,
        'reps': intOrNull(row['reps']) ?? 0,
        'is_warmup': intOrNull(row['is_warmup']) ?? 0,
        'is_completed': intOrNull(row['is_completed']) ?? 0,
        'completed_at': intOrNull(row['completed_at']),
      },
      _ => {for (final e in row.entries) e.key: textOrNull(e.value)},
    };
  }
}
