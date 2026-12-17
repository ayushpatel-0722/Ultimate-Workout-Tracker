import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/features/data_management/bloc/export_cubit.dart';
import 'package:ultimateworkouttracker/features/data_management/view/export_result_page.dart';
import 'package:ultimateworkouttracker/features/data_management/view/import_page.dart';

class DataManagementPage extends StatelessWidget {
  const DataManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExportCubit>(
      create: (_) => getIt<ExportCubit>(),
      child: const _DataManagementView(),
    );
  }
}

class _DataManagementView extends StatelessWidget {
  const _DataManagementView();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocConsumer<ExportCubit, ExportState>(
      listener: (context, state) {
        if (state is ExportSuccess) {
          final cubit = context.read<ExportCubit>();
          Navigator.of(context).push(
            AppPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: cubit,
                child: ExportResultPage(success: state),
              ),
            ),
          );
        } else if (state is ExportError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final isExporting = state is Exporting;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Data Management'),
                Text(
                  'Backup and restore your workout data',
                  style: AppTextStyles.smallBody(scheme.onSurfaceVariant)
                      .copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppDimens.pageMargin),
            children: [
              // Info strip
              Container(
                padding: const EdgeInsets.all(AppDimens.space12),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.wifi_off_outlined,
                      size: 20,
                      color: scheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: AppDimens.space12),
                    Expanded(
                      child: Text(
                        'Works fully offline. No account needed.',
                        style: AppTextStyles.smallBody(
                          scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.space16),

              // Export Data
              Material(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  onTap: isExporting
                      ? null
                      : () => context.read<ExportCubit>().startExport(),
                  child: Container(
                    padding: const EdgeInsets.all(AppDimens.space16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                      border: Border.all(
                        color: scheme.outlineVariant,
                        width: AppDimens.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusInput,
                            ),
                          ),
                          child: Icon(
                            Icons.download_outlined,
                            color: scheme.onPrimary,
                          ),
                        ),
                        const SizedBox(width: AppDimens.space12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Export Data',
                                style: AppTextStyles.title(scheme.onSurface),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Download a complete CSV backup of your data.',
                                style: AppTextStyles.smallBody(
                                  scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (state is Exporting) ...[
                const SizedBox(height: AppDimens.space12),
                Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: AppDimens.space12),
                    Text(
                      state.status,
                      style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppDimens.space12),

              // Import Data
              Material(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  onTap: () => Navigator.of(context).push(
                    AppPageRoute<void>(builder: (_) => const ImportPage()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppDimens.space16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                      border: Border.all(
                        color: scheme.outlineVariant,
                        width: AppDimens.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusInput,
                            ),
                          ),
                          child: Icon(
                            Icons.upload_file_outlined,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(width: AppDimens.space12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Import Data',
                                style: AppTextStyles.title(scheme.onSurface),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Restore your workout data from a CSV backup.',
                                style: AppTextStyles.smallBody(
                                  scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.space24),

              // Tips card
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Moving to a new phone? Export here, send the ZIP to the new phone, then Import there.',
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppDimens.space8),
                    Text(
                      'Reinstalling deletes app data — export first.',
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
