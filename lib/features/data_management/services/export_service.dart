import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_manifest.dart';
import 'package:ultimateworkouttracker/features/data_management/services/csv_codec.dart';

class BackupTableSpec {
  const BackupTableSpec({
    required this.tableName,
    required this.fileName,
    required this.headers,
  });

  final String tableName;
  final String fileName;
  final List<String> headers;
}

abstract final class BackupSchema {
  static const List<BackupTableSpec> tables = [
    BackupTableSpec(
      tableName: 'categories',
      fileName: 'categories.csv',
      headers: [
        'id',
        'name',
        'color_hex',
        'icon_name',
        'sort_order',
        'is_default',
        'created_at',
      ],
    ),
    BackupTableSpec(
      tableName: 'exercises',
      fileName: 'exercises.csv',
      headers: [
        'id',
        'name',
        'category_id',
        'notes',
        'is_custom',
        'created_at',
        'updated_at',
      ],
    ),
    BackupTableSpec(
      tableName: 'routine_days',
      fileName: 'routine_days.csv',
      headers: ['id', 'day_of_week', 'name', 'is_rest_day', 'updated_at'],
    ),
    BackupTableSpec(
      tableName: 'routine_exercises',
      fileName: 'routine_exercises.csv',
      headers: [
        'id',
        'routine_day_id',
        'exercise_id',
        'sort_order',
        'target_sets',
        'target_reps',
        'rest_seconds',
      ],
    ),
    BackupTableSpec(
      tableName: 'workout_sessions',
      fileName: 'workout_sessions.csv',
      headers: [
        'id',
        'routine_day_id',
        'name',
        'started_at',
        'completed_at',
        'duration_seconds',
        'notes',
      ],
    ),
    BackupTableSpec(
      tableName: 'exercise_logs',
      fileName: 'exercise_logs.csv',
      headers: [
        'id',
        'session_id',
        'exercise_id',
        'sort_order',
        'notes',
        'is_completed',
      ],
    ),
    BackupTableSpec(
      tableName: 'set_logs',
      fileName: 'set_logs.csv',
      headers: [
        'id',
        'exercise_log_id',
        'set_number',
        'weight_kg',
        'reps',
        'is_warmup',
        'is_completed',
        'completed_at',
      ],
    ),
    BackupTableSpec(
      tableName: 'body_measurements',
      fileName: 'body_measurements.csv',
      headers: [
        'id',
        'date',
        'height_cm',
        'weight_kg',
        'body_fat_pct',
        'fat_mass_kg',
        'skeletal_muscle_kg',
        'visceral_fat_level',
        'body_water_pct',
        'bone_mass_kg',
        'bmr_kcal',
        'fat_right_arm_kg',
        'fat_left_arm_kg',
        'fat_trunk_kg',
        'fat_right_leg_kg',
        'fat_left_leg_kg',
        'muscle_right_arm_kg',
        'muscle_left_arm_kg',
        'muscle_trunk_kg',
        'muscle_right_leg_kg',
        'muscle_left_leg_kg',
        'neck_cm',
        'chest_cm',
        'shoulders_cm',
        'waist_cm',
        'hips_cm',
        'right_arm_cm',
        'left_arm_cm',
        'forearm_right_cm',
        'forearm_left_cm',
        'thigh_right_cm',
        'thigh_left_cm',
        'calf_right_cm',
        'calf_left_cm',
        'resting_hr_bpm',
        'source',
        'notes',
        'created_at',
        'updated_at',
      ],
    ),
  ];

  static const String preferencesFileName = 'preferences.csv';
  static const List<String> preferencesHeaders = ['key', 'value'];
}

class ExportResult {
  const ExportResult({
    required this.zipBytes,
    required this.fileName,
    required this.recordCounts,
  });

  final Uint8List zipBytes;
  final String fileName;
  final Map<String, int> recordCounts;
}

class ExportService {
  ExportService({
    required AppDatabase appDatabase,
    required SettingsRepository settingsRepository,
  }) : _appDatabase = appDatabase,
       _settingsRepository = settingsRepository;

  final AppDatabase _appDatabase;
  final SettingsRepository _settingsRepository;

  Future<ExportResult> buildBackup({
    String appVersion = '1.2.0',
    void Function(String status)? onProgress,
    int suffixNumber = 1,
  }) async {
    final db = await _appDatabase.database;
    final archive = Archive();
    final counts = <String, int>{};

    for (final spec in BackupSchema.tables) {
      onProgress?.call('Exporting… writing ${spec.fileName}');
      final exists = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [spec.tableName],
      );
      final rows = exists.isNotEmpty
          ? await db.query(spec.tableName)
          : const <Map<String, Object?>>[];

      counts[spec.fileName] = rows.length;
      final csvBytes = BackupCsvCodec.encodeRows(
        headers: spec.headers,
        rows: rows,
      );
      archive.addFile(ArchiveFile(spec.fileName, csvBytes.length, csvBytes));
    }

    onProgress?.call('Exporting… writing ${BackupSchema.preferencesFileName}');
    final prefs = _settingsRepository.exportablePreferences();
    final prefRows = [
      for (final e in prefs.entries)
        <String, Object?>{'key': e.key, 'value': e.value},
    ];
    counts[BackupSchema.preferencesFileName] = prefRows.length;
    final prefBytes = BackupCsvCodec.encodeRows(
      headers: BackupSchema.preferencesHeaders,
      rows: prefRows,
    );
    archive.addFile(
      ArchiveFile(
        BackupSchema.preferencesFileName,
        prefBytes.length,
        prefBytes,
      ),
    );

    final manifest = BackupManifest(
      backupFormatVersion: BackupManifest.currentFormatVersion,
      appVersion: appVersion,
      dbSchemaVersion: AppDatabase.currentVersion,
      exportedAt: DateTime.now(),
      recordCounts: counts,
    );
    final manifestBytes = Uint8List.fromList(
      utf8.encode(manifest.toJsonString()),
    );
    archive.addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );

    final zipBytes = Uint8List.fromList(ZipEncoder().encode(archive));
    final dateStr = AppDateUtils.toIsoDate(DateTime.now());
    final suffix = suffixNumber > 1 ? '-$suffixNumber' : '';
    final fileName = 'GymTracker_Backup_$dateStr$suffix.zip';

    return ExportResult(
      zipBytes: zipBytes,
      fileName: fileName,
      recordCounts: counts,
    );
  }
}
