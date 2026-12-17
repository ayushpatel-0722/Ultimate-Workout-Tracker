import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/features/body/widgets/metric_tile.dart';

class MeasurementTile extends StatelessWidget {
  const MeasurementTile({
    super.key,
    required this.entry,
    this.previous,
    required this.settings,
    required this.selectMode,
    required this.isSelected,
    required this.onTap,
    required this.onDelete,
  });

  final BodyMeasurement entry;
  final BodyMeasurement? previous;
  final AppSettings settings;
  final bool selectMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  ({String text, ChangeTone tone}) _buildChangeLine() {
    if (previous == null) {
      return (text: 'First entry', tone: ChangeTone.neutral);
    }

    final wDiff = entry.weightKg - previous!.weightKg;
    if (wDiff.abs() >= 0.05) {
      final d = UnitConverter.toDisplay(wDiff.abs(), settings.weightUnit);
      final u = settings.weightUnit == WeightUnit.kg ? 'kg' : 'lb';
      final arrow = wDiff > 0 ? '↑' : '↓';
      return (
        text: 'Weight $arrow ${d.toStringAsFixed(1)} $u',
        tone: BodyCalc.changeTone(BodyMetric.weight, wDiff, settings.bodyGoal),
      );
    }

    final fCurr = entry.effectiveBodyFatPct;
    final fPrev = previous!.effectiveBodyFatPct;
    if (fCurr != null && fPrev != null && (fCurr - fPrev).abs() >= 0.05) {
      final d = fCurr - fPrev;
      final arrow = d > 0 ? '↑' : '↓';
      return (
        text: 'Body fat $arrow ${d.abs().toStringAsFixed(1)} %',
        tone: BodyCalc.changeTone(BodyMetric.bodyFatPct, d, settings.bodyGoal),
      );
    }

    final waCurr = entry.waistCm;
    final waPrev = previous!.waistCm;
    if (waCurr != null && waPrev != null && (waCurr - waPrev).abs() >= 0.1) {
      final d = waCurr - waPrev;
      final disp = UnitConverter.toDisplayLength(d.abs(), settings.heightUnit);
      final u = settings.heightUnit == HeightUnit.cm ? 'cm' : 'in';
      final arrow = d > 0 ? '↑' : '↓';
      return (
        text: 'Waist $arrow ${disp.toStringAsFixed(1)} $u',
        tone: BodyCalc.changeTone(BodyMetric.waist, d, settings.bodyGoal),
      );
    }

    return (text: 'No change', tone: ChangeTone.neutral);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateStr = AppDateUtils.formatFullDate(entry.parsedDate);
    final wStr = UnitConverter.formatWeight(
      entry.weightKg,
      settings.weightUnit,
    );
    final fat = entry.effectiveBodyFatPct;
    final subStats = fat != null
        ? '$wStr · ${fat.toStringAsFixed(1)} % fat'
        : wStr;
    final change = _buildChangeLine();

    final card = Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppDimens.space16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(
              color: isSelected ? scheme.primary : scheme.outlineVariant,
              width: AppDimens.borderWidth,
            ),
          ),
          child: Row(
            children: [
              if (selectMode) ...[
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? scheme.primary : Colors.transparent,
                    border: isSelected
                        ? null
                        : Border.all(color: scheme.outlineVariant, width: 1.5),
                  ),
                  child: isSelected
                      ? Icon(Icons.check, size: 16, color: scheme.onPrimary)
                      : null,
                ),
                const SizedBox(width: AppDimens.space12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateStr,
                      style: AppTextStyles.title(scheme.onSurface)
                          .copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subStats,
                      style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      change.text,
                      style: AppTextStyles.numberSmall(
                        colorForChangeTone(context, change.tone),
                      ).copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (!selectMode)
                Icon(
                  Icons.chevron_right_outlined,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );

    if (selectMode) return card;

    return Dismissible(
      key: ValueKey('body_del_${entry.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => AppConfirmDialog.show(
        context,
        title: 'Delete entry for $dateStr?',
        message: "This can't be undone.",
        confirmLabel: 'Delete',
        isDestructive: true,
      ),
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppDimens.space16),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onError),
      ),
      child: card,
    );
  }
}
