import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';

enum AllDonePromptAction { addExtra, completeWorkout }

/// Prompt shown when all exercises for today are done and the workout timer
/// is still running after 10 seconds.
class AllDonePromptDialog extends StatelessWidget {
  const AllDonePromptDialog({
    super.key,
    required this.state,
    this.weightUnit = WeightUnit.kg,
  });

  final HomeState state;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final durationText = DurationFormat.formatWorkoutDuration(
      Duration(seconds: state.elapsedSeconds),
    );
    final volumeText = UnitConverter.formatWeight(
      state.totalVolumeKg,
      weightUnit,
      decimals: 0,
    );
    final hasAnyExercise = state.totalCount > 0;
    final titleText = hasAnyExercise
        ? 'All exercises done!'
        : 'No pending exercises';
    final messageText = hasAnyExercise
        ? 'Your workout timer is still running. Add an extra exercise for today or complete and stop the timer.'
        : 'Your workout timer is still running with no exercises left. Add an exercise or stop the timer.';

    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Row(
          children: [
            Container(
              width: sc.setWidth(36),
              height: sc.setWidth(36),
              decoration: BoxDecoration(
                color: appColors.successContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(
                  sc.radius(AppSpacing.inputRadius),
                ),
                border: Border.all(
                  color: appColors.success,
                  width: AppSpacing.borderWidth,
                ),
              ),
              child: Icon(
                Icons.check_circle_outline,
                color: appColors.success,
                size: sc.setWidth(20),
              ),
            ),
            AppSizedBox.w12,
            Expanded(
              child: Text(
                titleText,
                style: AppTextStyles.headline(scheme.onSurface),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: sc.setWidth(340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                messageText,
                style: AppTextStyles.body(scheme.onSurfaceVariant),
              ),
            AppSizedBox.h16,
            Row(
              children: [
                Expanded(
                  child: AppStatTile(
                    label: 'Time',
                    value: durationText,
                    useContainerHigh: true,
                  ),
                ),
                AppSizedBox.w8,
                Expanded(
                  child: AppStatTile(
                    label: 'Exercises',
                    value: '${state.doneCount} / ${state.totalCount}',
                    useContainerHigh: true,
                  ),
                ),
              ],
            ),
            AppSizedBox.h8,
            Row(
              children: [
                Expanded(
                  child: AppStatTile(
                    label: 'Sets',
                    value:
                        '${state.completedSetsCount} / ${state.totalSetsCount}',
                    useContainerHigh: true,
                  ),
                ),
                AppSizedBox.w8,
                Expanded(
                  child: AppStatTile(
                    label: 'Volume',
                    value: volumeText,
                    useContainerHigh: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        sc.setWidth(AppSpacing.lg),
        0,
        sc.setWidth(AppSpacing.lg),
        sc.setHeight(AppSpacing.lg),
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButtonPrimary(
              label: 'Complete & stop timer',
              onPressed: () =>
                  Navigator.of(context).pop(AllDonePromptAction.completeWorkout),
            ),
            AppSizedBox.h8,
            AppButtonOutlined(
              label: 'Add extra exercise',
              icon: Icons.add,
              usePrimaryColor: true,
              onPressed: () =>
                  Navigator.of(context).pop(AllDonePromptAction.addExtra),
            ),
          ],
        ),
      ],
      ),
    );
  }
}
