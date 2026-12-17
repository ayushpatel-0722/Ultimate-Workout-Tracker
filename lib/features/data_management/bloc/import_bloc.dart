import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_manifest.dart';
import 'package:ultimateworkouttracker/features/data_management/services/backup_validator.dart';
import 'package:ultimateworkouttracker/features/data_management/services/import_service.dart';

sealed class ImportEvent extends Equatable {
  const ImportEvent();

  @override
  List<Object?> get props => [];
}

final class PickBackupFile extends ImportEvent {
  const PickBackupFile();
}

final class ContinueFromPreview extends ImportEvent {
  const ContinueFromPreview();
}

final class ConfirmReplaceData extends ImportEvent {
  const ConfirmReplaceData();
}

final class CancelConflict extends ImportEvent {
  const CancelConflict();
}

final class ResetImport extends ImportEvent {
  const ResetImport();
}

sealed class ImportState extends Equatable {
  const ImportState();

  @override
  List<Object?> get props => [];
}

final class ImportIdle extends ImportState {
  const ImportIdle({this.selectedFileName});

  final String? selectedFileName;

  @override
  List<Object?> get props => [selectedFileName];
}

final class PickingFile extends ImportState {
  const PickingFile();
}

final class Validating extends ImportState {
  const Validating();
}

final class ValidationFailed extends ImportState {
  const ValidationFailed(this.errors);

  final List<String> errors;

  @override
  List<Object?> get props => [errors];
}

final class PreviewReady extends ImportState {
  const PreviewReady({
    required this.fileName,
    required this.manifest,
    required this.backupCounts,
    required this.currentCounts,
    required this.hasExistingData,
    required this.backup,
  });

  final String fileName;
  final BackupManifest manifest;
  final Map<String, int> backupCounts;
  final Map<String, int> currentCounts;
  final bool hasExistingData;
  final ValidatedBackup backup;

  @override
  List<Object?> get props => [
    fileName,
    manifest,
    backupCounts,
    currentCounts,
    hasExistingData,
  ];
}

final class ConflictPrompt extends ImportState {
  const ConflictPrompt(this.preview);

  final PreviewReady preview;

  @override
  List<Object?> get props => [preview];
}

final class Restoring extends ImportState {
  const Restoring({
    required this.stepIndex,
    required this.stepLabel,
    required this.progress,
  });

  final int stepIndex;
  final String stepLabel;
  final double progress;

  @override
  List<Object?> get props => [stepIndex, stepLabel, progress];
}

final class RestoreSucceeded extends ImportState {
  const RestoreSucceeded(this.counts);

  final Map<String, int> counts;

  @override
  List<Object?> get props => [counts];
}

final class RestoreFailed extends ImportState {
  const RestoreFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ImportBloc extends Bloc<ImportEvent, ImportState> {
  ImportBloc(this._importService, {HistoryRepository? historyRepository})
    : _historyRepository = historyRepository,
      super(const ImportIdle()) {
    on<PickBackupFile>(_onPickFile);
    on<ContinueFromPreview>(_onContinueFromPreview);
    on<ConfirmReplaceData>(_onConfirmReplace);
    on<CancelConflict>(_onCancelConflict);
    on<ResetImport>(_onReset);
  }

  final ImportService _importService;
  final HistoryRepository? _historyRepository;
  PreviewReady? _lastPreview;

  Future<void> _onPickFile(
    PickBackupFile event,
    Emitter<ImportState> emit,
  ) async {
    emit(const PickingFile());
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
      );
      if (files.isEmpty) {
        emit(ImportIdle(selectedFileName: _lastPreview?.fileName));
        return;
      }

      emit(const Validating());
      final picked = files.first;
      final bytes = picked.path != null
          ? await File(picked.path!).readAsBytes()
          : null;
      if (bytes == null) {
        emit(const ValidationFailed(['Could not read the selected file.']));
        return;
      }

      final previewData = await _importService.validateAndPrepare(
        fileName: picked.name,
        zipBytes: bytes,
      );

      final preview = PreviewReady(
        fileName: previewData.fileName,
        manifest: previewData.backup.manifest,
        backupCounts: previewData.backup.manifest.recordCounts,
        currentCounts: previewData.currentCounts,
        hasExistingData: previewData.hasExistingData,
        backup: previewData.backup,
      );
      _lastPreview = preview;
      emit(preview);
    } on BackupValidationException catch (e) {
      emit(ValidationFailed([e.message]));
    } catch (e) {
      emit(ValidationFailed([e.toString()]));
    }
  }

  Future<void> _onContinueFromPreview(
    ContinueFromPreview event,
    Emitter<ImportState> emit,
  ) async {
    final current = state;
    if (current is! PreviewReady) return;
    if (current.hasExistingData) {
      emit(ConflictPrompt(current));
    } else {
      await _runRestore(current, emit);
    }
  }

  Future<void> _onConfirmReplace(
    ConfirmReplaceData event,
    Emitter<ImportState> emit,
  ) async {
    final preview = _lastPreview;
    if (preview == null) return;
    await _runRestore(preview, emit);
  }

  Future<void> _runRestore(
    PreviewReady preview,
    Emitter<ImportState> emit,
  ) async {
    try {
      emit(
        const Restoring(
          stepIndex: 0,
          stepLabel: 'Safety copy created',
          progress: 0.05,
        ),
      );
      await _importService.executeRestore(
        preview.backup,
        onProgress: (stepIndex, label) {
          if (!isClosed) {
            emit(
              Restoring(
                stepIndex: stepIndex,
                stepLabel: label,
                progress: ((stepIndex + 1) / 11).clamp(0.0, 1.0),
              ),
            );
          }
        },
      );
      await _historyRepository?.getStreak();
      emit(RestoreSucceeded(preview.backupCounts));
    } on BackupValidationException catch (e) {
      emit(RestoreFailed(e.message));
    } catch (e) {
      emit(RestoreFailed(e.toString()));
    }
  }

  void _onCancelConflict(CancelConflict event, Emitter<ImportState> emit) {
    emit(ImportIdle(selectedFileName: _lastPreview?.fileName));
  }

  void _onReset(ResetImport event, Emitter<ImportState> emit) {
    _lastPreview = null;
    emit(const ImportIdle());
  }
}
