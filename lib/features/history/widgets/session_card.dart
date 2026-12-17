import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';

/// Workout history card in List and Calendar views.
///
/// Accepts either a full [dayGroup] (merging same-date workouts into one card)
/// or a single [session].
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    this.session,
    this.dayGroup,
    required this.onTap,
    this.weightUnit = WeightUnit.kg,
  }) : assert(session != null || dayGroup != null);

  final SessionSummary? session;
  final HistoryDayGroup? dayGroup;
  final VoidCallback onTap;
  final WeightUnit weightUnit;

  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final NumberFormat _intFormat = NumberFormat('#,##0');

  HistoryDayGroup get _effectiveGroup =>
      dayGroup ??
      HistoryDayGroup(
        date: DateTime(
          session!.startedAt.year,
          session!.startedAt.month,
          session!.startedAt.day,
        ),
        sessions: [session!],
      );

  String _buildStatsLine(HistoryDayGroup group) {
    if (group.totalVolumeKg <= 0 &&
        group.totalCardioDistanceKm > 0 &&
        group.cardioLabel != null) {
      return '${group.cardioLabel} ${group.totalCardioDistanceKm.toStringAsFixed(2)} km';
    }

    final parts = <String>[
      '${group.totalExercises} ${group.totalExercises == 1 ? 'exercise' : 'exercises'}',
    ];
    if (group.totalVolumeKg > 0) {
      final displayVol = UnitConverter.toDisplay(
        group.totalVolumeKg,
        weightUnit,
      );
      final unitLabel = weightUnit == WeightUnit.kg ? 'kg' : 'lb';
      parts.add('${_intFormat.format(displayVol.round())} $unitLabel');
    }
    if (group.totalCardioDurationSec > 0) {
      parts.add(
        '${DurationFormat.formatTimerSeconds(group.totalCardioDurationSec)} cardio',
      );
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final group = _effectiveGroup;
    final dateLabel = AppDateUtils.formatShortDate(group.date);
    final durationLabel = DurationFormat.formatWorkoutDuration(
      group.totalDuration,
    );
    final isMulti = group.sessionCount > 1;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      dateLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isMulti)
                      AppChip(
                        label: '${group.sessionCount} sessions',
                        useSecondaryContainer: true,
                      ),
                  ],
                ),
              ),
              AppSizedBox.w8,
              Text(
                durationLabel,
                style: AppTextStyles.numberSmall(scheme.onSurface),
              ),
            ],
          ),
          AppSizedBox.h4,
          Text(
            group.subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          AppSizedBox.h4,
          if (!isMulti)
            Text(
              '${_timeFormat.format(group.sessions.first.startedAt)} – ${_timeFormat.format(group.sessions.first.completedAt)}',
              style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
            )
          else
            for (var i = 0; i < group.sessions.length; i++) ...[
              Text(
                'Session ${i + 1}: ${_timeFormat.format(group.sessions[i].startedAt)} – ${_timeFormat.format(group.sessions[i].completedAt)} · ${DurationFormat.formatWorkoutDuration(group.sessions[i].duration)}',
                style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
              ),
            ],
          AppSizedBox.h12,
          const Divider(height: 1),
          AppSizedBox.h12,
          Row(
            children: [
              Expanded(
                child: Text(
                  _buildStatsLine(group),
                  style: AppTextStyles.numberSmall(scheme.onSurface),
                ),
              ),
              if (group.totalPrCount > 0) ...[
                AppSizedBox.w8,
                AppChip(
                  label:
                      '🏆 ${group.totalPrCount} ${group.totalPrCount == 1 ? 'PR' : 'PRs'}',
                  isOutlined: true,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
