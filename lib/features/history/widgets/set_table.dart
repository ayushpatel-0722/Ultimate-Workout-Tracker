import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';

/// Read-only set table for `weight_reps` and `reps_only` exercises.
class SetTable extends StatelessWidget {
  const SetTable({
    super.key,
    required this.sets,
    required this.showWeight,
    this.weightUnit = WeightUnit.kg,
    this.onPrInfoTap,
  });

  final List<LoggedSetDetail> sets;
  final bool showWeight;
  final WeightUnit weightUnit;
  final VoidCallback? onPrInfoTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unitLabel = weightUnit == WeightUnit.kg ? 'KG' : 'LB';
    final hasAnyPr = sets.any((s) => s.isPr);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.space4),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  'SET',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
              Expanded(
                child: Text(
                  'REPS',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
              if (showWeight)
                Expanded(
                  child: Text(
                    unitLabel,
                    style: AppTextStyles.label(scheme.onSurfaceVariant),
                  ),
                ),
              SizedBox(
                width: 32,
                child: hasAnyPr && onPrInfoTap != null
                    ? Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onPrInfoTap,
                          child: Tooltip(
                            message: 'About PR trophy',
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(
                                Icons.info_outline,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        for (final detail in sets) ...[
          Opacity(
            opacity: detail.setLog.isWarmup ? 0.5 : 1.0,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDimens.space8),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: detail.setLog.isWarmup
                        ? Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusPill,
                                ),
                              ),
                              child: Text(
                                'W',
                                style: AppTextStyles.numberSmall(
                                  scheme.onSecondaryContainer,
                                ).copyWith(fontSize: 11),
                              ),
                            ),
                          )
                        : Text(
                            '${detail.setLog.setNumber}',
                            style: AppTextStyles.numberSmall(scheme.onSurface),
                          ),
                  ),
                  Expanded(
                    child: Text(
                      '${detail.setLog.reps}',
                      style:
                          AppTextStyles.numberSmall(
                            detail.isPr ? scheme.primary : scheme.onSurface,
                          ).copyWith(
                            fontWeight: detail.isPr
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                    ),
                  ),
                  if (showWeight)
                    Expanded(
                      child: Text(
                        UnitConverter.toDisplay(
                          detail.setLog.weightKg,
                          weightUnit,
                        ).toStringAsFixed(
                          detail.setLog.weightKg ==
                                  detail.setLog.weightKg.roundToDouble()
                              ? 0
                              : 1,
                        ),
                        style:
                            AppTextStyles.numberSmall(
                              detail.isPr ? scheme.primary : scheme.onSurface,
                            ).copyWith(
                              fontWeight: detail.isPr
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                      ),
                    ),
                  SizedBox(
                    width: 32,
                    child: detail.isPr
                        ? GestureDetector(
                            onTap: onPrInfoTap,
                            child: const Text('🏆', textAlign: TextAlign.right),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
