import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

class ImportSuccessView extends StatelessWidget {
  const ImportSuccessView({
    super.key,
    required this.counts,
    required this.onGoHome,
  });

  final Map<String, int> counts;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final workouts = counts['workout_sessions.csv'] ?? 0;
    final exercises = counts['exercises.csv'] ?? 0;
    final body = counts['body_measurements.csv'] ?? 0;

    return Padding(
      padding: const EdgeInsets.all(AppDimens.pageMargin),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: appColors.successContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, size: 32, color: appColors.success),
          ),
          const SizedBox(height: AppDimens.space16),
          Text(
            'Restore complete',
            style: AppTextStyles.headline(scheme.onSurface),
          ),
          const SizedBox(height: AppDimens.space8),
          Text(
            '$workouts workouts, $exercises exercises and $body body entries restored.',
            textAlign: TextAlign.center,
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
          const Spacer(),
          SafeArea(
            top: false,
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onGoHome,
                child: const Text('Go to Home'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ImportFailedView extends StatelessWidget {
  const ImportFailedView({
    super.key,
    required this.errorMessage,
    required this.onChooseAnother,
    required this.onClose,
  });

  final String errorMessage;
  final VoidCallback onChooseAnother;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppDimens.pageMargin),
      child: Column(
        children: [
          const Spacer(),
          Icon(Icons.error_outline, size: 56, color: scheme.error),
          const SizedBox(height: AppDimens.space16),
          Text(
            "Backup can't be imported",
            style: AppTextStyles.headline(scheme.onSurface),
          ),
          const SizedBox(height: AppDimens.space4),
          Text(
            'Nothing was changed. Your current data is safe.',
            textAlign: TextAlign.center,
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppDimens.space16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimens.space16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(
                color: scheme.error,
                width: AppDimens.borderWidth,
              ),
            ),
            child: Text(
              errorMessage,
              style: AppTextStyles.numberSmall(scheme.error),
            ),
          ),
          const Spacer(),
          SafeArea(
            top: false,
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: onChooseAnother,
                    child: const Text('Choose another file'),
                  ),
                ),
                const SizedBox(height: AppDimens.space12),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: onClose,
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
