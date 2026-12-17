import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';

/// Daily Activity Overview section: Steps, goal, progress %, distance, calories.
class HealthActivitySection extends StatelessWidget {
  const HealthActivitySection({
    super.key,
    required this.summary,
    required this.dayCount,
    required this.distanceUnit,
    required this.onEditGoal,
  });

  final HealthActivitySummary summary;
  final int dayCount;
  final DistanceUnit distanceUnit;
  final VoidCallback onEditGoal;

  static final NumberFormat _intFormat = NumberFormat('#,##0');

  String _formatDistance(double meters) {
    final km = meters / 1000.0;
    if (distanceUnit == DistanceUnit.mi) {
      final mi = km * 0.621371;
      return '${mi.toStringAsFixed(2)} mi';
    }
    return '${km.toStringAsFixed(2)} km';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final effectiveGoal = summary.stepGoal * (dayCount < 1 ? 1 : dayCount);
    final progress = effectiveGoal <= 0
        ? 0.0
        : (summary.steps / effectiveGoal).clamp(0.0, 1.0);
    final pct = effectiveGoal <= 0 ? 0.0 : (summary.steps / effectiveGoal) * 100;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Daily Activity Overview',
                  style: AppTextStyles.title(scheme.onSurface),
                ),
              ),
              AppChip(
                label: 'Goal: ${_intFormat.format(summary.stepGoal)}/day',
                isOutlined: true,
                onTap: onEditGoal,
              ),
            ],
          ),
          AppSizedBox.h12,
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _intFormat.format(summary.steps),
                style: AppTextStyles.display(scheme.onSurface).copyWith(
                  fontFamily: AppTextStyles.monoFont,
                  fontSize: sc.setSp(28),
                ),
              ),
              AppSizedBox.w8,
              Padding(
                padding: EdgeInsets.only(bottom: sc.setHeight(4)),
                child: Text(
                  'steps (${pct.toStringAsFixed(0)}%)',
                  style: AppTextStyles.numberSmall(scheme.primary),
                ),
              ),
            ],
          ),
          AppSizedBox.h8,
          AppProgressBar(value: progress),
          AppSizedBox.h16,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AppStatTile(
                    label: 'Distance',
                    value: _formatDistance(summary.distanceMeters),
                    useContainerHigh: true,
                  ),
                ),
                AppSizedBox.w8,
                Expanded(
                  child: AppStatTile(
                    label: 'Active kcal',
                    value: '${_intFormat.format(summary.activeCaloriesKcal.round())} kcal',
                    useContainerHigh: true,
                  ),
                ),
                if (summary.totalCaloriesKcal != null) ...[
                  AppSizedBox.w8,
                  Expanded(
                    child: AppStatTile(
                      label: 'Total kcal',
                      value: '${_intFormat.format(summary.totalCaloriesKcal!.round())} kcal',
                      useContainerHigh: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
