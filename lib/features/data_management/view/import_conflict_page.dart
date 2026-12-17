import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/features/data_management/bloc/import_bloc.dart';

class ImportConflictView extends StatelessWidget {
  const ImportConflictView({
    super.key,
    required this.preview,
    required this.onReplace,
    required this.onCancel,
  });

  final PreviewReady preview;
  final VoidCallback onReplace;
  final VoidCallback onCancel;

  Future<void> _confirmReplace(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Replace all current data?'),
        content: const Text(
          'A safety copy is made first. This cannot be undone from the app.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Replace'),
          ),
        ],
      ),
    );
    if (confirmed == true) onReplace();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final curr = preview.currentCounts;
    final bak = preview.backupCounts;

    final rows = [
      (
        'Workout sessions',
        curr['workout_sessions.csv'] ?? 0,
        bak['workout_sessions.csv'] ?? 0,
      ),
      ('Exercises', curr['exercises.csv'] ?? 0, bak['exercises.csv'] ?? 0),
      (
        'Body entries',
        curr['body_measurements.csv'] ?? 0,
        bak['body_measurements.csv'] ?? 0,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppDimens.pageMargin),
      children: [
        Text(
          'Existing data detected',
          style: AppTextStyles.headline(scheme.onSurface),
        ),
        const SizedBox(height: AppDimens.space4),
        Text(
          'Import will not mix records. Choose what to do.',
          style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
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
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'RECORD',
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'CURRENT',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'BACKUP',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.space8),
              const Divider(height: 1),
              for (final r in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          r.$1,
                          style: AppTextStyles.body(scheme.onSurface),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${r.$2}',
                          textAlign: TextAlign.right,
                          style: AppTextStyles.numberSmall(
                            scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${r.$3}',
                          textAlign: TextAlign.right,
                          style: AppTextStyles.numberSmall(scheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.space24),
        SizedBox(
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => _confirmReplace(context),
            child: const Text('Replace Current Data'),
          ),
        ),
        const SizedBox(height: AppDimens.space4),
        Text(
          'Permanently replace local data. Existing records will be removed.',
          style: AppTextStyles.label(scheme.onSurfaceVariant)
              .copyWith(fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: AppDimens.space16),
        SizedBox(
          height: 56,
          child: OutlinedButton(
            onPressed: onCancel,
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(height: AppDimens.space4),
        Text(
          'Stop import. Your data stays unchanged.',
          style: AppTextStyles.label(scheme.onSurfaceVariant)
              .copyWith(fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}
