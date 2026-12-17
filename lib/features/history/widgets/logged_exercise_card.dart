import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/features/history/widgets/edit_set_row.dart';
import 'package:ultimateworkouttracker/features/history/widgets/set_table.dart';

/// Card for one logged exercise inside DayDetailPage.
class LoggedExerciseCard extends StatelessWidget {
  const LoggedExerciseCard({
    super.key,
    required this.exercise,
    required this.isEditing,
    required this.onTapHeader,
    required this.onSetChanged,
    required this.onSetDeleted,
    this.weightUnit = WeightUnit.kg,
    this.onPrInfoTap,
  });

  final LoggedExercise exercise;
  final bool isEditing;
  final VoidCallback onTapHeader;
  final ValueChanged<SetLog> onSetChanged;
  final ValueChanged<String> onSetDeleted;
  final WeightUnit weightUnit;
  final VoidCallback? onPrInfoTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showTable =
        !isEditing &&
        (exercise.trackingType == TrackingType.weightReps ||
            exercise.trackingType == TrackingType.repsOnly);

    return Container(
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
          InkWell(
            onTap: isEditing ? null : onTapHeader,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimens.minTapTarget,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      exercise.exerciseName,
                      style: AppTextStyles.title(scheme.onSurface),
                    ),
                  ),
                  if (!isEditing)
                    Icon(
                      Icons.chevron_right_outlined,
                      size: AppDimens.iconSize,
                      color: scheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimens.space8),
          if (isEditing)
            for (final detail in exercise.sets)
              EditSetRow(
                setLog: detail.setLog,
                trackingType: exercise.trackingType,
                weightUnit: weightUnit,
                onChanged: onSetChanged,
                onDeleted: () => onSetDeleted(detail.setLog.id),
              )
          else if (showTable)
            SetTable(
              sets: exercise.sets,
              showWeight: exercise.trackingType == TrackingType.weightReps,
              weightUnit: weightUnit,
              onPrInfoTap: onPrInfoTap,
            )
          else
            Text(
              formatLoggedExercise(
                exercise.trackingType,
                exercise.sets.map((s) => s.setLog).toList(),
                unit: weightUnit,
              ),
              style: AppTextStyles.numberSmall(scheme.onSurface),
            ),
        ],
      ),
    );
  }
}
