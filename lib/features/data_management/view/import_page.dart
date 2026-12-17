import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/data_management/bloc/import_bloc.dart';
import 'package:ultimateworkouttracker/features/data_management/view/backup_preview_page.dart';
import 'package:ultimateworkouttracker/features/data_management/view/import_conflict_page.dart';
import 'package:ultimateworkouttracker/features/data_management/view/import_progress_page.dart';
import 'package:ultimateworkouttracker/features/data_management/view/import_result_page.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/theme_cubit.dart';

class ImportPage extends StatelessWidget {
  const ImportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ImportBloc>(
      create: (_) => getIt<ImportBloc>(),
      child: const _ImportView(),
    );
  }
}

class _ImportView extends StatelessWidget {
  const _ImportView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImportBloc, ImportState>(
      builder: (context, state) {
        final bloc = context.read<ImportBloc>();
        final isFailed = state is ValidationFailed || state is RestoreFailed;
        final isRestoring = state is Restoring;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !isRestoring && !isFailed,
            leading: isFailed
                ? IconButton(
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_outlined),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : null,
            title: Text(isFailed ? 'Import Failed' : 'Import Data'),
          ),
          body: AppStateSwitcher(
            child: switch (state) {
              ImportIdle() || PickingFile() => KeyedSubtree(
                key: const ValueKey('import_idle'),
                child: _buildIdle(context, bloc),
              ),
              Validating() => const KeyedSubtree(
                key: ValueKey('import_validating'),
                child: AppScreenSkeleton(layout: AppSkeletonLayout.generic),
              ),
              ValidationFailed(:final errors) => KeyedSubtree(
                key: const ValueKey('import_validation_failed'),
                child: ImportFailedView(
                  errorMessage: errors.first,
                  onChooseAnother: () => bloc.add(const PickBackupFile()),
                  onClose: () => Navigator.of(context).pop(),
                ),
              ),
              PreviewReady() => KeyedSubtree(
                key: const ValueKey('import_preview'),
                child: BackupPreviewView(
                  preview: state,
                  onContinue: () => bloc.add(const ContinueFromPreview()),
                ),
              ),
              ConflictPrompt(:final preview) => KeyedSubtree(
                key: const ValueKey('import_conflict'),
                child: ImportConflictView(
                  preview: preview,
                  onReplace: () => bloc.add(const ConfirmReplaceData()),
                  onCancel: () => bloc.add(const CancelConflict()),
                ),
              ),
              Restoring() => KeyedSubtree(
                key: const ValueKey('import_restoring'),
                child: ImportProgressView(state: state),
              ),
              RestoreSucceeded(:final counts) => KeyedSubtree(
                key: const ValueKey('import_succeeded'),
                child: ImportSuccessView(
                  counts: counts,
                  onGoHome: () {
                    context.read<SettingsCubit>().reload();
                    final theme = context.read<ThemeCubit>();
                    theme.setTheme(theme.state);
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (route) => false,
                    );
                  },
                ),
              ),
              RestoreFailed(:final message) => KeyedSubtree(
                key: const ValueKey('import_restore_failed'),
                child: ImportFailedView(
                  errorMessage: message,
                  onChooseAnother: () => bloc.add(const PickBackupFile()),
                  onClose: () => Navigator.of(context).pop(),
                ),
              ),
            },
          ),
        );
      },
    );
  }

  Widget _buildIdle(BuildContext context, ImportBloc bloc) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppDimens.pageMargin),
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimens.space24),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(
              color: scheme.outlineVariant,
              width: AppDimens.borderWidth,
            ),
          ),
          child: Column(
            children: [
              Icon(Icons.folder_zip_outlined, size: 40, color: scheme.primary),
              const SizedBox(height: AppDimens.space12),
              Text(
                'Select a backup file (.zip)',
                style: AppTextStyles.title(scheme.onSurface),
              ),
              const SizedBox(height: AppDimens.space4),
              Text(
                'Choose a GymTracker_Backup_*.zip exported from this app.',
                textAlign: TextAlign.center,
                style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppDimens.space16),
              SizedBox(
                width: double.infinity,
                height: AppDimens.minTapTarget,
                child: ElevatedButton(
                  onPressed: () => bloc.add(const PickBackupFile()),
                  child: const Text('Choose file'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.space24),
        Text(
          'HOW IMPORT WORKS',
          style: AppTextStyles.label(scheme.onSurfaceVariant)
              .copyWith(fontSize: 11, letterSpacing: 0.7),
        ),
        const SizedBox(height: AppDimens.space8),
        Container(
          padding: const EdgeInsets.all(AppDimens.space16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(
              color: scheme.outlineVariant,
              width: AppDimens.borderWidth,
            ),
          ),
          child: Text(
            '1 Select file  ·  2 Validate  ·  3 Preview  ·  4 Restore',
            style: AppTextStyles.smallBody(scheme.onSurface),
          ),
        ),
      ],
    );
  }
}
