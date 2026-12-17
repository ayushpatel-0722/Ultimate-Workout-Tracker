import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';

/// Confirmation dialog shown when tapping Stop Workout, presenting today's
/// live workout report before finishing the session.
class FinishWorkoutDialog extends StatelessWidget {
  const FinishWorkoutDialog({
    super.key,
    required this.state,
    this.weightUnit = WeightUnit.kg,
  });

  final HomeState state;
  final WeightUnit weightUnit;

  String _exerciseSummary(HomeExerciseItem item) {
    final completed = item.sets.where((s) => s.isCompleted).toList();
    if (completed.isEmpty) return 'Marked done';
    if (item.trackingType.usesWeight) {
      final volume = completed.fold<double>(
        0,
        (sum, s) => sum + (s.reps ?? 0) * (s.weightKg ?? 0),
      );
      final setsWord = completed.length == 1 ? 'set' : 'sets';
      if (volume > 0) {
        return '${completed.length} $setsWord · ${UnitConverter.formatWeight(volume, weightUnit, decimals: 0)}';
      }
    }
    final isTimedOrCardio = item.trackingType == TrackingType.setsTime ||
        item.trackingType == TrackingType.time ||
        item.trackingType.isCardio;
    final setLogs = [
      for (final s in completed)
        SetLog(
          id: s.setLogId ?? '${item.id}_${s.setNumber}',
          exerciseLogId: item.exerciseLogId ?? item.id,
          setNumber: s.setNumber,
          weightKg: item.trackingType.usesWeight
              ? (s.weightKg ?? 0)
              : ((s.distanceM ?? 0) / 1000.0),
          reps: isTimedOrCardio ? (s.durationSec ?? s.reps ?? 0) : (s.reps ?? 0),
          isCompleted: true,
          durationSec: s.durationSec,
          distanceM: s.distanceM,
          speedKmh: s.speedKmh,
          inclinePct: s.inclinePct,
          caloriesKcal: s.caloriesKcal,
          level: s.level,
          floors: s.floors,
        ),
    ];
    final formatted = formatLoggedExercise(
      item.trackingType,
      setLogs,
      unit: weightUnit,
    );
    return formatted != '—' ? formatted : '${completed.length} sets';
  }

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
    final subtitle = state.routineName.isNotEmpty
        ? '${state.dayTitle} · ${state.routineName}'
        : state.dayTitle;
    final reported = state.reportedExercises;

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Finish workout?',
            style: AppTextStyles.headline(scheme.onSurface),
          ),
          if (subtitle.isNotEmpty) ...[
            AppSizedBox.h4,
            Text(
              subtitle,
              style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
      content: SizedBox(
        width: sc.setWidth(340),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppStatTile(
                      label: 'Duration',
                      value: durationText,
                      useContainerHigh: true,
                      changeText: state.startedAtLabel.isNotEmpty
                          ? state.startedAtLabel
                          : null,
                    ),
                  ),
                  AppSizedBox.w8,
                  Expanded(
                    child: AppStatTile(
                      label: 'Exercises',
                      value: '${state.doneCount} / ${state.totalCount}',
                      useContainerHigh: true,
                      changeText: 'completed',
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
              AppSizedBox.h16,
              Text(
                "TODAY'S REPORT",
                style: AppTextStyles.label(scheme.onSurfaceVariant).copyWith(
                  letterSpacing: 0.7,
                ),
              ),
              AppSizedBox.h8,
              if (reported.isEmpty)
                Container(
                  padding: EdgeInsets.all(sc.setWidth(AppSpacing.md)),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(
                      sc.radius(AppSpacing.inputRadius),
                    ),
                    border: Border.all(
                      color: scheme.outlineVariant,
                      width: AppSpacing.borderWidth,
                    ),
                  ),
                  child: Text(
                    'No completed sets logged yet. You can finish now or keep going.',
                    style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: sc.setHeight(180)),
                  child: Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(
                        sc.radius(AppSpacing.inputRadius),
                      ),
                      border: Border.all(
                        color: scheme.outlineVariant,
                        width: AppSpacing.borderWidth,
                      ),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(
                        horizontal: sc.setWidth(AppSpacing.md),
                        vertical: sc.setHeight(AppSpacing.sm),
                      ),
                      itemCount: reported.length,
                      separatorBuilder: (_, _) => Divider(
                        height: sc.setHeight(AppSpacing.md),
                        color: scheme.outlineVariant,
                      ),
                      itemBuilder: (_, index) {
                        final item = reported[index];
                        return Row(
                          children: [
                            Icon(
                              item.isDone
                                  ? Icons.check_circle
                                  : Icons.timelapse_outlined,
                              size: sc.setWidth(16),
                              color: item.isDone
                                  ? appColors.success
                                  : scheme.primary,
                            ),
                            AppSizedBox.w8,
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.smallBody(
                                  scheme.onSurface,
                                ),
                              ),
                            ),
                            AppSizedBox.w8,
                            Text(
                              _exerciseSummary(item),
                              style: AppTextStyles.numberSmall(
                                scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        AppButtonText(
          label: 'Keep going',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButtonPrimary(
          label: 'Finish workout',
          expand: false,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
