import 'dart:typed_data';

import 'package:ultimateworkouttracker/features/data_management/services/backup_validator.dart';
import 'package:ultimateworkouttracker/features/data_management/services/restore_service.dart';

class ImportPreviewData {
  const ImportPreviewData({
    required this.fileName,
    required this.backup,
    required this.currentCounts,
    required this.hasExistingData,
  });

  final String fileName;
  final ValidatedBackup backup;
  final Map<String, int> currentCounts;
  final bool hasExistingData;
}

class ImportService {
  ImportService({
    required BackupValidator validator,
    required RestoreService restoreService,
  }) : _validator = validator,
       _restoreService = restoreService;

  final BackupValidator _validator;
  final RestoreService _restoreService;

  Future<ImportPreviewData> validateAndPrepare({
    required String fileName,
    required Uint8List zipBytes,
  }) async {
    final backup = _validator.validate(zipBytes);
    final currentCounts = await _restoreService.getCurrentCounts();
    final hasExisting = await _restoreService.hasExistingUserData();
    return ImportPreviewData(
      fileName: fileName,
      backup: backup,
      currentCounts: currentCounts,
      hasExistingData: hasExisting,
    );
  }

  Future<void> executeRestore(
    ValidatedBackup backup, {
    void Function(int stepIndex, String stepLabel)? onProgress,
  }) => _restoreService.restore(backup, onProgress: onProgress);
}
