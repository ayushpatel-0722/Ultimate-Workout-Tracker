import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/widgets/health_chart_card.dart';

/// Body Measurements card: Weight, Height, calculated BMI, and weight trend chart.
class HealthBodySection extends StatelessWidget {
  const HealthBodySection({
    super.key,
    required this.body,
    required this.settings,
  });

  final HealthBodySummary body;
  final AppSettings settings;

  static final DateFormat _xFmt = DateFormat('d MMM');

  @override
  Widget build(BuildContext context) {
    if (!body.hasAnyData) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final bmi = body.calculatedBmi;
    final bmiCat = bmi != null
        ? BodyCalc.bmiCategory(bmi, settings.bmiScale)
        : null;

    final weightDisplay = body.latestWeightKg != null
        ? UnitConverter.formatWeight(body.latestWeightKg!, settings.weightUnit)
        : '—';
    final heightDisplay = body.latestHeightCm != null
        ? UnitConverter.formatLength(body.latestHeightCm!, settings.heightUnit)
        : '—';
    final bmiDisplay = bmi != null ? bmi.toStringAsFixed(1) : '—';

    final weightUnitLabel = settings.weightUnit == WeightUnit.kg ? 'kg' : 'lb';
    final spots = [
      for (var i = 0; i < body.weightHistory.length; i++)
        FlSpot(
          i.toDouble(),
          UnitConverter.toDisplay(
            body.weightHistory[i].weightKg,
            settings.weightUnit,
          ),
        ),
    ];
    final xLabels = [
      for (final w in body.weightHistory) _xFmt.format(w.timestamp),
    ];
    final tooltips = [
      for (final w in body.weightHistory)
        '${_xFmt.format(w.timestamp)} · ${UnitConverter.formatWeight(w.weightKg, settings.weightUnit)}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Body Measurements',
                style: AppTextStyles.title(scheme.onSurface),
              ),
              AppSizedBox.h12,
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: AppStatTile(
                        label: 'Weight',
                        value: weightDisplay,
                        useContainerHigh: true,
                      ),
                    ),
                    AppSizedBox.w8,
                    Expanded(
                      child: AppStatTile(
                        label: 'Height',
                        value: heightDisplay,
                        useContainerHigh: true,
                      ),
                    ),
                    AppSizedBox.w8,
                    Expanded(
                      child: AppStatTile(
                        label: 'BMI',
                        value: bmiDisplay,
                        badgeText: bmiCat?.label,
                        useContainerHigh: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (body.weightHistory.isNotEmpty) ...[
          AppSizedBox.h8,
          HealthChartCard(
            title: 'Weight History ($weightUnitLabel)',
            spots: spots,
            xLabels: xLabels,
            tooltips: tooltips,
            emptyTitle: 'Record at least 2 weight measurements to see a trend',
          ),
        ],
      ],
    );
  }
}

/// Additional vitals card: SpO2, Blood Pressure, Glucose, Temperature, Respiratory Rate.
class HealthVitalsSection extends StatelessWidget {
  const HealthVitalsSection({super.key, required this.vitals});

  final List<HealthVitalReading> vitals;

  static final DateFormat _dtFmt = DateFormat('d MMM · h:mm a');

  @override
  Widget build(BuildContext context) {
    if (vitals.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.lg),
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.sm),
            ),
            child: Text(
              'Additional Health Vitals',
              style: AppTextStyles.title(scheme.onSurface),
            ),
          ),
          for (final item in vitals) ...[
            const Divider(height: 1),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sc.setWidth(AppSpacing.lg),
                vertical: sc.setHeight(AppSpacing.md),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: AppTextStyles.body(scheme.onSurface),
                        ),
                        AppSizedBox.h2,
                        Text(
                          '${_dtFmt.format(item.timestamp)} · ${item.sourceName}',
                          style: AppTextStyles.smallBody(
                            scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSizedBox.w12,
                  Text(
                    '${item.formattedValue} ${item.unit}',
                    style: AppTextStyles.numberLarge(scheme.primary),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Exercise sessions read from Google Health Connect / Apple HealthKit.
class HealthExercisesSection extends StatelessWidget {
  const HealthExercisesSection({
    super.key,
    required this.exercises,
    required this.distanceUnit,
  });

  final List<HealthExerciseRecord> exercises;
  final DistanceUnit distanceUnit;

  static final DateFormat _dtFmt = DateFormat('EEE, d MMM · h:mm a');

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.lg),
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.sm),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Recorded Exercise Sessions',
                    style: AppTextStyles.title(scheme.onSurface),
                  ),
                ),
                AppChip(
                  label: '${exercises.length}',
                  useSecondaryContainer: true,
                ),
              ],
            ),
          ),
          for (final ex in exercises.take(15)) ...[
            const Divider(height: 1),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sc.setWidth(AppSpacing.lg),
                vertical: sc.setHeight(AppSpacing.md),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ex.activityName,
                          style: AppTextStyles.body(scheme.onSurface),
                        ),
                        AppSizedBox.h2,
                        Text(
                          '${_dtFmt.format(ex.start)} · ${ex.sourceName}',
                          style: AppTextStyles.smallBody(
                            scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSizedBox.w8,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${ex.durationMinutes} min',
                        style: AppTextStyles.numberLarge(scheme.onSurface),
                      ),
                      if (ex.caloriesKcal != null && ex.caloriesKcal! > 0)
                        Text(
                          '${ex.caloriesKcal} kcal',
                          style: AppTextStyles.numberSmall(
                            scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
