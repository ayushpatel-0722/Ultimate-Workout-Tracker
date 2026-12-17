import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_state.dart';
import 'package:ultimateworkouttracker/features/body/widgets/balance_badge.dart';

class LeftRightPanel extends StatelessWidget {
  const LeftRightPanel({
    super.key,
    required this.rows,
    required this.weightUnit,
    required this.heightUnit,
  });

  final List<LeftRightRowData> rows;
  final WeightUnit weightUnit;
  final HeightUnit heightUnit;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;

    String fmtVal(LeftRightRowData r, double raw) {
      if (r.isWeight) {
        return UnitConverter.toDisplay(raw, weightUnit).toStringAsFixed(1);
      }
      return UnitConverter.toDisplayLength(raw, heightUnit).toStringAsFixed(1);
    }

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
          Text('Left vs Right', style: AppTextStyles.title(scheme.onSurface)),
          const SizedBox(height: AppDimens.space12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'METRIC',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
              Expanded(
                child: Text(
                  'RIGHT',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
              Expanded(
                child: Text(
                  'LEFT',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'DIFF',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.space8),
          const Divider(height: 1),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      r.label,
                      style: AppTextStyles.smallBody(scheme.onSurface),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      fmtVal(r, r.rightValue),
                      textAlign: TextAlign.right,
                      style: AppTextStyles.numberSmall(scheme.onSurface),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      fmtVal(r, r.leftValue),
                      textAlign: TextAlign.right,
                      style: AppTextStyles.numberSmall(scheme.onSurface),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${r.diffPct.toStringAsFixed(1)}%',
                          style: AppTextStyles.numberSmall(scheme.onSurface),
                        ),
                        const SizedBox(width: 4),
                        BalanceBadge(category: r.balance),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
