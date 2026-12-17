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

/// Read-only card for completed exercises.
/// Tapping expands/collapses a read-only breakdown of the logged data without
/// ever allowing edits once the exercise is marked Done.
class DoneExerciseCard extends StatelessWidget {
  const DoneExerciseCard({
    super.key,
    required this.item,
    this.isExpanded = false,
    this.weightUnit = WeightUnit.kg,
    this.onTap,
    this.onRemove,
  });

  final HomeExerciseItem item;
  final bool isExpanded;
  final WeightUnit weightUnit;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  SetLog _entryToSetLog(HomeSetEntry s) {
    final isTimedOrCardio = item.trackingType == TrackingType.setsTime ||
        item.trackingType == TrackingType.time ||
        item.trackingType.isCardio;
    final dur = s.durationSec ?? (isTimedOrCardio ? s.reps : null);
    final dist = s.distanceM;
    return SetLog(
      id: s.setLogId ?? '${item.id}_${s.setNumber}',
      exerciseLogId: item.exerciseLogId ?? item.id,
      setNumber: s.setNumber,
      weightKg: item.trackingType.usesWeight
          ? (s.weightKg ?? s.lastWeightKg ?? 0)
          : ((dist ?? 0) / 1000.0),
      reps: isTimedOrCardio
          ? (dur ?? s.lastDurationSec ?? 0)
          : (s.reps ?? s.lastReps ?? 0),
      isCompleted: s.isCompleted,
      durationSec: dur,
      distanceM: dist,
      speedKmh: s.speedKmh,
      inclinePct: s.inclinePct,
      caloriesKcal: s.caloriesKcal,
      level: s.level,
      floors: s.floors,
    );
  }

  String _doneLine() {
    final completed = item.sets.where((s) => s.isCompleted).toList();
    if (completed.isEmpty) return 'Done';
    final formatted = formatLoggedExercise(
      item.trackingType,
      completed.map(_entryToSetLog).toList(),
      unit: weightUnit,
    );
    return formatted == '—' ? 'Done · ${completed.length} sets' : 'Done · $formatted';
  }

  String _formatSingleSet(HomeSetEntry s) {
    if (!s.isCompleted) return 'Skipped';
    final formatted = formatLoggedExercise(
      item.trackingType,
      [_entryToSetLog(s)],
      unit: weightUnit,
    );
    if (formatted != '—') {
      // Strip leading "1 × " or "1 set · " for clean per-row read-only label
      return formatted
          .replaceFirst(RegExp(r'^1\s*[×x]\s*'), '')
          .replaceFirst(RegExp(r'^1\s+sets?\s*·\s*'), '');
    }
    return 'Done';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final size = sc.setWidth(40);
    final completedSets = item.sets.where((s) => s.isCompleted).toList();

    return AppCard(
      onTap: onTap,
      borderColor: appColors.success,
      backgroundColor: appColors.successContainer.withValues(alpha: 0.22),
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.lg),
        vertical: sc.setHeight(AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: size,
                height: size,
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
                alignment: Alignment.center,
                child: Icon(
                  Icons.check,
                  size: sc.setWidth(AppSpacing.smallIconSize),
                  color: appColors.success,
                ),
              ),
              AppSizedBox.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title(scheme.onSurface)
                          .copyWith(fontSize: sc.setSp(16)),
                    ),
                    AppSizedBox.h4,
                    Text(
                      _doneLine(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.numberSmall(appColors.success),
                    ),
                  ],
                ),
              ),
              if (item.isExtra && onRemove != null)
                AppIconButton(
                  icon: Icons.delete_outline,
                  tooltip: 'Remove ${item.name}',
                  color: scheme.error,
                  onPressed: onRemove,
                ),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_outlined
                    : Icons.keyboard_arrow_down_outlined,
                size: sc.setWidth(AppSpacing.iconSize),
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          if (isExpanded) ...[
            AppSizedBox.h12,
            Container(
              padding: EdgeInsets.all(sc.setWidth(AppSpacing.md)),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(
                  sc.radius(AppSpacing.inputRadius),
                ),
                border: Border.all(
                  color: scheme.outlineVariant,
                  width: AppSpacing.borderWidth,
                ),
              ),
              child: completedSets.isEmpty
                  ? Text(
                      'Marked done with no logged sets.',
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: sc.setWidth(14),
                              color: scheme.onSurfaceVariant,
                            ),
                            AppSizedBox.w4,
                            Text(
                              'LOGGED DATA (READ-ONLY)',
                              style: AppTextStyles.label(
                                scheme.onSurfaceVariant,
                              ).copyWith(letterSpacing: 0.6),
                            ),
                          ],
                        ),
                        AppSizedBox.h8,
                        for (var i = 0; i < item.sets.length; i++) ...[
                          if (i > 0) AppSizedBox.h4,
                          Row(
                            children: [
                              Icon(
                                item.sets[i].isCompleted
                                    ? Icons.check_circle
                                    : Icons.remove_circle_outline,
                                size: sc.setWidth(16),
                                color: item.sets[i].isCompleted
                                    ? appColors.success
                                    : scheme.onSurfaceVariant,
                              ),
                              AppSizedBox.w8,
                              Text(
                                item.sets.length == 1 &&
                                        item.trackingType.isSingleBlock
                                    ? 'Session'
                                    : 'Set ${item.sets[i].setNumber}',
                                style: AppTextStyles.smallBody(
                                  scheme.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatSingleSet(item.sets[i]),
                                style: AppTextStyles.numberSmall(
                                  item.sets[i].isCompleted
                                      ? scheme.onSurface
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
