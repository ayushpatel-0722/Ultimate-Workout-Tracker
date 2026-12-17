import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_manifest.dart';
import 'package:ultimateworkouttracker/features/data_management/services/csv_codec.dart';
import 'package:ultimateworkouttracker/features/data_management/services/export_service.dart';

class ValidatedBackup {
  const ValidatedBackup({
    required this.manifest,
    required this.tableRows,
    required this.preferences,
  });

  final BackupManifest manifest;
  final Map<String, List<Map<String, String>>> tableRows;
  final Map<String, String> preferences;
}

class BackupValidationException implements Exception {
  const BackupValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Read-only validator for Gym Tracker `.zip` backup archives.
/// Never touches the database.
class BackupValidator {
  const BackupValidator();

  ValidatedBackup validate(Uint8List zipBytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes);
    } catch (_) {
      throw const BackupValidationException('Invalid ZIP file');
    }
    if (archive.files.isEmpty) {
      throw const BackupValidationException('Invalid ZIP file');
    }

    final filesByName = <String, ArchiveFile>{
      for (final f in archive.files)
        if (f.isFile) f.name.split('/').last: f,
    };

    final manifestFile = filesByName['manifest.json'];
    if (manifestFile == null) {
      throw const BackupValidationException('Missing file: manifest.json');
    }

    final BackupManifest manifest;
    try {
      final raw = utf8.decode(manifestFile.content as List<int>);
      manifest = BackupManifest.fromJsonString(raw);
    } catch (_) {
      throw const BackupValidationException('Invalid manifest.json');
    }

    if (manifest.backupFormatVersion > BackupManifest.currentFormatVersion) {
      throw const BackupValidationException(
        'This backup needs a newer app version. Please update.',
      );
    }

    final tableRows = <String, List<Map<String, String>>>{};
    final idsByTable = <String, Set<String>>{};

    for (final spec in BackupSchema.tables) {
      final file = filesByName[spec.fileName];
      if (file == null) {
        throw BackupValidationException('Missing file: ${spec.fileName}');
      }

      final decoded = BackupCsvCodec.decodeBytes(
        Uint8List.fromList(file.content as List<int>),
      );

      for (final requiredHeader in spec.headers) {
        if (!decoded.headers.contains(requiredHeader)) {
          throw BackupValidationException(
            'Missing column: $requiredHeader in ${spec.fileName}',
          );
        }
      }

      final expectedCount = manifest.recordCounts[spec.fileName];
      if (expectedCount != null && expectedCount != decoded.rows.length) {
        throw BackupValidationException(
          'Row count mismatch in ${spec.fileName}',
        );
      }

      final seenIds = <String>{};
      for (final row in decoded.rows) {
        final id = row['id'] ?? '';
        if (id.isEmpty) {
          throw BackupValidationException(
            'Missing required ID in ${spec.fileName}',
          );
        }
        if (!seenIds.add(id)) {
          throw BackupValidationException('Duplicate IDs in ${spec.fileName}');
        }
      }

      idsByTable[spec.tableName] = seenIds;
      tableRows[spec.tableName] = decoded.rows;
    }

    // Foreign key resolution checks
    final catIds = idsByTable['categories']!;
    final exIds = idsByTable['exercises']!;
    final dayIds = idsByTable['routine_days']!;
    final sessIds = idsByTable['workout_sessions']!;
    final exLogIds = idsByTable['exercise_logs']!;

    for (final r in tableRows['exercises']!) {
      if (!catIds.contains(r['category_id'])) {
        throw const BackupValidationException('Broken links between tables');
      }
    }
    for (final r in tableRows['routine_exercises']!) {
      if (!dayIds.contains(r['routine_day_id']) ||
          !exIds.contains(r['exercise_id'])) {
        throw const BackupValidationException('Broken links between tables');
      }
    }
    for (final r in tableRows['exercise_logs']!) {
      if (!sessIds.contains(r['session_id']) ||
          !exIds.contains(r['exercise_id'])) {
        throw const BackupValidationException('Broken links between tables');
      }
    }
    for (final r in tableRows['set_logs']!) {
      if (!exLogIds.contains(r['exercise_log_id'])) {
        throw const BackupValidationException('Broken links between tables');
      }
    }

    // Preferences file
    final prefFile = filesByName[BackupSchema.preferencesFileName];
    if (prefFile == null) {
      throw const BackupValidationException(
        'Missing file: ${BackupSchema.preferencesFileName}',
      );
    }
    final decodedPrefs = BackupCsvCodec.decodeBytes(
      Uint8List.fromList(prefFile.content as List<int>),
    );
    for (final h in BackupSchema.preferencesHeaders) {
      if (!decodedPrefs.headers.contains(h)) {
        throw BackupValidationException(
          'Missing column: $h in ${BackupSchema.preferencesFileName}',
        );
      }
    }
    final preferences = <String, String>{
      for (final r in decodedPrefs.rows)
        if ((r['key'] ?? '').isNotEmpty) r['key']!: r['value'] ?? '',
    };

    return ValidatedBackup(
      manifest: manifest,
      tableRows: tableRows,
      preferences: preferences,
    );
  }
}
