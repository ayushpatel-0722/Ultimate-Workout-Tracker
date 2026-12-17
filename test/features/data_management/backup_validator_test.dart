import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_manifest.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_validator.dart';
import 'package:ultimateworkouttracker/features/data_management/services/csv_codec.dart';
import 'package:ultimateworkouttracker/features/data_management/services/export_service.dart';

void main() {
  const validator = BackupValidator();

  Uint8List buildZip({
    int formatVersion = 1,
    String? omitFile,
    bool badExercisesHeader = false,
    bool duplicateExerciseId = false,
    bool brokenFk = false,
  }) {
    final archive = Archive();
    final counts = <String, int>{};

    for (final spec in BackupSchema.tables) {
      if (spec.fileName == omitFile) continue;

      var headers = spec.headers;
      var rows = <Map<String, Object?>>[];

      if (spec.tableName == 'categories') {
        rows = [
          {
            'id': 'cat_1',
            'name': 'Chest',
            'color_hex': null,
            'icon_name': 'fitness_center',
            'sort_order': 1,
            'is_default': 1,
            'created_at': 1000,
          },
        ];
      } else if (spec.tableName == 'exercises') {
        if (badExercisesHeader) {
          headers = ['id', 'category_id']; // missing name
        }
        rows = [
          {
            'id': 'ex_1',
            'name': 'Bench',
            'category_id': brokenFk ? 'missing_cat' : 'cat_1',
            'notes': null,
            'is_custom': 0,
            'created_at': 1000,
            'updated_at': 1000,
          },
          if (duplicateExerciseId)
            {
              'id': 'ex_1',
              'name': 'Fly',
              'category_id': 'cat_1',
              'notes': null,
              'is_custom': 0,
              'created_at': 1000,
              'updated_at': 1000,
            },
        ];
      }

      counts[spec.fileName] = rows.length;
      final bytes = BackupCsvCodec.encodeRows(headers: headers, rows: rows);
      archive.addFile(ArchiveFile(spec.fileName, bytes.length, bytes));
    }

    counts[BackupSchema.preferencesFileName] = 0;
    final prefBytes = BackupCsvCodec.encodeRows(
      headers: BackupSchema.preferencesHeaders,
      rows: const [],
    );
    archive.addFile(
      ArchiveFile(
        BackupSchema.preferencesFileName,
        prefBytes.length,
        prefBytes,
      ),
    );

    final manifest = BackupManifest(
      backupFormatVersion: formatVersion,
      appVersion: '1.2.0',
      dbSchemaVersion: 1,
      exportedAt: DateTime(2026, 12, 18),
      recordCounts: counts,
    );
    final manifestBytes = utf8.encode(manifest.toJsonString());
    archive.addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );

    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  test('BackupValidator catches every error case with friendly messages', () {
    expect(
      () => validator.validate(Uint8List.fromList([1, 2, 3])),
      throwsA(
        isA<BackupValidationException>().having(
          (e) => e.message,
          'msg',
          'Invalid ZIP file',
        ),
      ),
    );

    expect(
      () => validator.validate(buildZip(omitFile: 'set_logs.csv')),
      throwsA(
        isA<BackupValidationException>().having(
          (e) => e.message,
          'msg',
          'Missing file: set_logs.csv',
        ),
      ),
    );

    expect(
      () => validator.validate(buildZip(badExercisesHeader: true)),
      throwsA(
        isA<BackupValidationException>().having(
          (e) => e.message,
          'msg',
          'Missing column: name in exercises.csv',
        ),
      ),
    );

    expect(
      () => validator.validate(buildZip(duplicateExerciseId: true)),
      throwsA(
        isA<BackupValidationException>().having(
          (e) => e.message,
          'msg',
          'Duplicate IDs in exercises.csv',
        ),
      ),
    );

    expect(
      () => validator.validate(buildZip(brokenFk: true)),
      throwsA(
        isA<BackupValidationException>().having(
          (e) => e.message,
          'msg',
          'Broken links between tables',
        ),
      ),
    );

    expect(
      () => validator.validate(buildZip(formatVersion: 99)),
      throwsA(
        isA<BackupValidationException>().having(
          (e) => e.message,
          'msg',
          'This backup needs a newer app version. Please update.',
        ),
      ),
    );
  });
}
