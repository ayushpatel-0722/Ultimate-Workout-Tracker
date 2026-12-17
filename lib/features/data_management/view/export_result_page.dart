import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/features/data_management/bloc/export_cubit.dart';

class ExportResultPage extends StatelessWidget {
  const ExportResultPage({super.key, required this.success});

  final ExportSuccess success;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final counts = success.result.recordCounts;

    return Scaffold(
      appBar: AppBar(title: const Text('Backup saved')),
      body: ListView(
        padding: const EdgeInsets.all(AppDimens.pageMargin),
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: appColors.successContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, size: 32, color: appColors.success),
            ),
          ),
          const SizedBox(height: AppDimens.space16),
          Center(
            child: Text(
              'Backup saved',
              style: AppTextStyles.headline(scheme.onSurface),
            ),
          ),
          const SizedBox(height: AppDimens.space16),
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
                  success.result.fileName,
                  style: AppTextStyles.numberSmall(scheme.onSurface),
                ),
                const SizedBox(height: 4),
                Text(
                  'Location: ${success.locationLabel}',
                  style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.space16),
          Text(
            'RECORD COUNTS',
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
            child: Column(
              children: [
                for (final entry in counts.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: AppTextStyles.numberSmall(
                            scheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${entry.value}',
                          style: AppTextStyles.numberSmall(scheme.onSurface),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppDimens.space24),
          SizedBox(
            height: AppDimens.minTapTarget,
            child: ElevatedButton.icon(
              onPressed: () => context.read<ExportCubit>().shareExport(success),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Share'),
            ),
          ),
          const SizedBox(height: AppDimens.space12),
          SizedBox(
            height: AppDimens.minTapTarget,
            child: OutlinedButton(
              onPressed: () {
                context.read<ExportCubit>().reset();
                Navigator.of(context).pop();
              },
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}
