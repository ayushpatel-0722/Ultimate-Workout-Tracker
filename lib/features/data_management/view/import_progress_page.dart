import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/features/data_management/bloc/import_bloc.dart';

class ImportProgressView extends StatelessWidget {
  const ImportProgressView({super.key, required this.state});

  final Restoring state;

  static const List<String> _steps = [
    'Safety copy created',
    'Backup validated',
    'Categories',
    'Exercises',
    'Routine days',
    'Routine exercises',
    'Workout sessions',
    'Exercise logs',
    'Set logs',
    'Body measurements',
    'Final check',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final pct = (state.progress * 100).round();

    return PopScope(
      canPop: false,
      child: ListView(
        padding: const EdgeInsets.all(AppDimens.pageMargin),
        children: [
          Text(
            'Restoring backup…',
            style: AppTextStyles.headline(scheme.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            "Don't close the app.",
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppDimens.space16),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  child: LinearProgressIndicator(
                    value: state.progress,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHigh,
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.space12),
              Text('$pct%', style: AppTextStyles.numberLarge(scheme.onSurface)),
            ],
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
                for (var i = 0; i < _steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        if (i < state.stepIndex)
                          Icon(
                            Icons.check_circle,
                            size: 20,
                            color: appColors.success,
                          )
                        else if (i == state.stepIndex)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: scheme.primary,
                            ),
                          )
                        else
                          Icon(
                            Icons.radio_button_unchecked,
                            size: 20,
                            color: scheme.outline,
                          ),
                        const SizedBox(width: AppDimens.space12),
                        Text(
                          _steps[i],
                          style: AppTextStyles.body(
                            i <= state.stepIndex
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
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
    );
  }
}
