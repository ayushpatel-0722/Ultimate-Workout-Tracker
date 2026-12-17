import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ultimateworkouttracker/features/data_management/services/export_service.dart';

sealed class ExportState extends Equatable {
  const ExportState();

  @override
  List<Object?> get props => [];
}

final class ExportIdle extends ExportState {
  const ExportIdle();
}

final class Exporting extends ExportState {
  const Exporting(this.status);

  final String status;

  @override
  List<Object?> get props => [status];
}

final class ExportSuccess extends ExportState {
  const ExportSuccess({
    required this.result,
    required this.locationLabel,
    required this.filePath,
  });

  final ExportResult result;
  final String locationLabel;
  final String filePath;

  @override
  List<Object?> get props => [result, locationLabel, filePath];
}

final class ExportError extends ExportState {
  const ExportError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ExportCubit extends Cubit<ExportState> {
  ExportCubit(this._exportService) : super(const ExportIdle());

  final ExportService _exportService;

  Future<void> startExport({String appVersion = '1.2.0'}) async {
    emit(const Exporting('Exporting… preparing backup'));
    try {
      final result = await _exportService.buildBackup(
        appVersion: appVersion,
        onProgress: (status) {
          if (!isClosed) emit(Exporting(status));
        },
      );

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(p.join(tempDir.path, result.fileName));
      await tempFile.writeAsBytes(result.zipBytes, flush: true);

      String? savedPath;
      try {
        final savedUri = await FilePicker.saveFile(
          dialogTitle: 'Save Gym Tracker backup',
          fileName: result.fileName,
          bytes: result.zipBytes,
        );
        savedPath = savedUri?.path;
      } catch (_) {
        // Fallback to temp file when SAF/dialog is unavailable.
      }

      final finalPath = savedPath ?? tempFile.path;
      final locationLabel = savedPath != null
          ? p.basename(p.dirname(savedPath))
          : 'App storage';

      emit(
        ExportSuccess(
          result: result,
          locationLabel: locationLabel,
          filePath: finalPath,
        ),
      );
    } catch (_) {
      emit(const ExportError("Couldn't save the backup. Try another folder."));
    }
  }

  Future<void> shareExport(ExportSuccess success) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(success.filePath)],
        text: 'Gym Tracker backup (${success.result.fileName})',
      ),
    );
  }

  void reset() => emit(const ExportIdle());
}
