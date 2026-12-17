import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/features/data_management/bloc/import_bloc.dart';

class BackupPreviewView extends StatelessWidget {
  const BackupPreviewView({
    super.key,
    required this.preview,
    required this.onContinue,
  });

  final PreviewReady preview;
  final VoidCallback onContinue;

  static final DateFormat _dateFormat = DateFormat('d MMM yyyy, h:mm a');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final m = preview.manifest;
    final counts = preview.backupCounts;

    final rows = [
      ('Categories', counts['categories.csv'] ?? 0),
      ('Exercises', counts['exercises.csv'] ?? 0),
      ('Routines (days)', counts['routine_days.csv'] ?? 0),
      ('Workout sessions', counts['workout_sessions.csv'] ?? 0),
      ('Exercise logs', counts['exercise_logs.csv'] ?? 0),
      ('Body entries', counts['body_measurements.csv'] ?? 0),
    ];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppDimens.pageMargin),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.space12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: appColors.successContainer,
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: appColors.success,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Backup is valid',
                        style: AppTextStyles.label(appColors.success),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.space12),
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
                      preview.fileName,
                      style: AppTextStyles.numberSmall(scheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Exported ${_dateFormat.format(m.exportedAt)} · App v${m.appVersion} · Schema v${m.dbSchemaVersion}',
                      style: AppTextStyles.numberSmall(scheme.onSurfaceVariant)
                          .copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.space16),
              Text(
                'CONTENTS',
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
                    for (final r in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              r.$1,
                              style: AppTextStyles.body(scheme.onSurface),
                            ),
                            Text(
                              '${r.$2}',
                              style: AppTextStyles.numberLarge(
                                scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.pageMargin),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onContinue,
                child: const Text('Continue'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
