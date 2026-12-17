import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_state.dart';
import 'package:ultimateworkouttracker/features/body/widgets/metric_tile.dart';

class CompareSummaryCard extends StatelessWidget {
  const CompareSummaryCard({
    super.key,
    required this.state,
    required this.weightUnit,
    required this.bodyGoal,
  });

  final CompareState state;
  final WeightUnit weightUnit;
  final String bodyGoal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unitLabel = weightUnit == WeightUnit.kg ? 'kg' : 'lb';

    String signed(double v, int dec) {
      final sign = v > 0 ? '+' : (v < 0 ? '−' : '');
      return '$sign${v.abs().toStringAsFixed(dec)}';
    }

    final spans = <InlineSpan>[
      TextSpan(
        text: 'In ${state.days.abs()} days: ',
        style: AppTextStyles.body(scheme.onSurface),
      ),
    ];

    if (state.weightDelta != null) {
      final wDisp = UnitConverter.toDisplay(state.weightDelta!, weightUnit);
      final tone = BodyCalc.changeTone(
        BodyMetric.weight,
        state.weightDelta!,
        bodyGoal,
      );
      spans.add(
        TextSpan(
          text: 'weight ${signed(wDisp, 1)} $unitLabel',
          style: AppTextStyles.numberSmall(colorForChangeTone(context, tone))
              .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      );
    }

    if (state.fatPctDelta != null) {
      final tone = BodyCalc.changeTone(
        BodyMetric.bodyFatPct,
        state.fatPctDelta!,
        bodyGoal,
      );
      spans.addAll([
        TextSpan(text: ', ', style: AppTextStyles.body(scheme.onSurface)),
        TextSpan(
          text: 'body fat ${signed(state.fatPctDelta!, 1)} %',
          style: AppTextStyles.numberSmall(colorForChangeTone(context, tone))
              .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ]);
    }

    if (state.muscleDelta != null) {
      final mDisp = UnitConverter.toDisplay(state.muscleDelta!, weightUnit);
      final tone = BodyCalc.changeTone(
        BodyMetric.skeletalMuscle,
        state.muscleDelta!,
        bodyGoal,
      );
      spans.addAll([
        TextSpan(text: ', ', style: AppTextStyles.body(scheme.onSurface)),
        TextSpan(
          text: 'muscle ${signed(mDisp, 1)} $unitLabel',
          style: AppTextStyles.numberSmall(colorForChangeTone(context, tone))
              .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ]);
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
          RichText(text: TextSpan(children: spans)),
          if (state.weightRatePerWeek != null) ...[
            const SizedBox(height: 6),
            Text(
              '${signed(UnitConverter.toDisplay(state.weightRatePerWeek!, weightUnit), 2)} $unitLabel / week',
              style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
