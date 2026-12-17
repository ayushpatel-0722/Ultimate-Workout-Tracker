import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/features/body/widgets/metric_tile.dart';

class LatestSummaryCard extends StatelessWidget {
  const LatestSummaryCard({
    super.key,
    required this.latest,
    this.previous,
    this.fallbackHeightCm,
    required this.settings,
  });

  final BodyMeasurement latest;
  final BodyMeasurement? previous;
  final double? fallbackHeightCm;
  final AppSettings settings;

  String? _deltaText(
    double? curr,
    double? prev,
    String unit, {
    int decimals = 1,
  }) {
    if (previous == null || curr == null || prev == null) return null;
    final d = curr - prev;
    if (d == 0) return '–';
    final arrow = d > 0 ? '↑' : '↓';
    return '$arrow ${d.abs().toStringAsFixed(decimals)} $unit';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final wUnit = settings.weightUnit;
    final hUnit = settings.heightUnit;
    final h = latest.heightCm ?? fallbackHeightCm;
    final prevH = previous?.heightCm ?? fallbackHeightCm;

    final bmiVal = BodyCalc.bmi(weightKg: latest.weightKg, heightCm: h);
    final prevBmi = previous != null
        ? BodyCalc.bmi(weightKg: previous!.weightKg, heightCm: prevH)
        : null;
    final bmiCat = bmiVal != null
        ? BodyCalc.bmiCategory(bmiVal, settings.bmiScale)
        : null;
    final bmiColor = switch (bmiCat) {
      BmiCategory.normal => appColors.success,
      BmiCategory.obese => scheme.error,
      BmiCategory.under || BmiCategory.over => scheme.primary,
      null => scheme.onSurfaceVariant,
    };

    final fatPct = latest.effectiveBodyFatPct;
    final prevFatPct = previous?.effectiveBodyFatPct;
    final fatMass = latest.effectiveFatMassKg;
    final prevFatMass = previous?.effectiveFatMassKg;
    final muscle = latest.skeletalMuscleKg;
    final prevMuscle = previous?.skeletalMuscleKg;

    final wDisplay = UnitConverter.toDisplay(latest.weightKg, wUnit);
    final prevWDisplay = previous != null
        ? UnitConverter.toDisplay(previous!.weightKg, wUnit)
        : null;
    final wUnitLabel = wUnit == WeightUnit.kg ? 'kg' : 'lb';

    final tiles = <Widget>[
      MetricTile(
        label: 'Weight',
        value: UnitConverter.formatWeight(latest.weightKg, wUnit),
        changeText: _deltaText(wDisplay, prevWDisplay, wUnitLabel),
        changeTone: previous != null
            ? BodyCalc.changeTone(
                BodyMetric.weight,
                latest.weightKg - previous!.weightKg,
                settings.bodyGoal,
              )
            : ChangeTone.neutral,
      ),
      MetricTile(
        label: 'Height',
        value: h != null
            ? UnitConverter.formatLength(h, hUnit, decimals: 0)
            : '—',
        changeText: previous != null ? '–' : null,
      ),
      MetricTile(
        label: 'BMI',
        value: bmiVal != null ? bmiVal.toStringAsFixed(1) : '—',
        badgeText: bmiCat?.label,
        badgeColor: bmiColor,
        changeText: _deltaText(bmiVal, prevBmi, ''),
      ),
      if (fatPct != null)
        MetricTile(
          label: 'Body fat',
          value: '${fatPct.toStringAsFixed(1)} %',
          changeText: _deltaText(fatPct, prevFatPct, '%'),
          changeTone: previous != null && prevFatPct != null
              ? BodyCalc.changeTone(
                  BodyMetric.bodyFatPct,
                  fatPct - prevFatPct,
                  settings.bodyGoal,
                )
              : ChangeTone.neutral,
        ),
      if (fatMass != null)
        MetricTile(
          label: 'Fat mass',
          value: UnitConverter.formatWeight(fatMass, wUnit),
          changeText: _deltaText(
            UnitConverter.toDisplay(fatMass, wUnit),
            prevFatMass != null
                ? UnitConverter.toDisplay(prevFatMass, wUnit)
                : null,
            wUnitLabel,
          ),
          changeTone: previous != null && prevFatMass != null
              ? BodyCalc.changeTone(
                  BodyMetric.fatMass,
                  fatMass - prevFatMass,
                  settings.bodyGoal,
                )
              : ChangeTone.neutral,
        ),
      if (muscle != null)
        MetricTile(
          label: 'Muscle',
          value: UnitConverter.formatWeight(muscle, wUnit),
          changeText: _deltaText(
            UnitConverter.toDisplay(muscle, wUnit),
            prevMuscle != null
                ? UnitConverter.toDisplay(prevMuscle, wUnit)
                : null,
            wUnitLabel,
          ),
          changeTone: previous != null && prevMuscle != null
              ? BodyCalc.changeTone(
                  BodyMetric.skeletalMuscle,
                  muscle - prevMuscle,
                  settings.bodyGoal,
                )
              : ChangeTone.neutral,
        ),
    ];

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppDateUtils.formatFullDate(latest.parsedDate),
                style: AppTextStyles.title(scheme.onSurface),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.space12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
                child: Text(
                  latest.source.label,
                  style: AppTextStyles.label(scheme.onSecondaryContainer),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.space12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppDimens.space8,
            crossAxisSpacing: AppDimens.space8,
            childAspectRatio: 1.55,
            children: tiles,
          ),
          if (previous != null) ...[
            const SizedBox(height: AppDimens.space12),
            Text(
              'Change since ${AppDateUtils.formatFullDate(previous!.parsedDate)}',
              style: AppTextStyles.label(scheme.onSurfaceVariant)
                  .copyWith(fontWeight: FontWeight.w400),
            ),
          ],
        ],
      ),
    );
  }
}
