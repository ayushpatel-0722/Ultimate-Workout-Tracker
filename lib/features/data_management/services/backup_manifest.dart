import 'dart:convert';

class BackupManifest {
  const BackupManifest({
    required this.backupFormatVersion,
    required this.appVersion,
    required this.dbSchemaVersion,
    required this.exportedAt,
    required this.recordCounts,
  });

  static const int currentFormatVersion = 1;

  final int backupFormatVersion;
  final String appVersion;
  final int dbSchemaVersion;
  final DateTime exportedAt;
  final Map<String, int> recordCounts;

  Map<String, dynamic> toJson() => {
    'backup_format_version': backupFormatVersion,
    'app_version': appVersion,
    'db_schema_version': dbSchemaVersion,
    'exported_at': exportedAt.toIso8601String(),
    'record_counts': recordCounts,
  };

  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());

  factory BackupManifest.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final countsRaw = map['record_counts'] as Map<String, dynamic>;
    return BackupManifest(
      backupFormatVersion: map['backup_format_version'] as int,
      appVersion: map['app_version'] as String,
      dbSchemaVersion: map['db_schema_version'] as int,
      exportedAt: DateTime.parse(map['exported_at'] as String),
      recordCounts: {
        for (final e in countsRaw.entries) e.key: (e.value as num).toInt(),
      },
    );
  }
}
