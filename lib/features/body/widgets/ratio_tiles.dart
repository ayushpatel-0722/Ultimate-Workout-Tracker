import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_state.dart';

class RatioTiles extends StatelessWidget {
  const RatioTiles({super.key, required this.ratios, required this.weightUnit});

  final BodyRatiosData ratios;
  final WeightUnit weightUnit;

  @override
  Widget build(BuildContext context) {
    if (ratios.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        if (ratios.whr != null)
          Expanded(
            child: _RatioTile(
              label: 'Waist-to-hip',
              value: ratios.whr!.toStringAsFixed(2),
            ),
          ),
        if (ratios.whr != null && ratios.whtr != null)
          const SizedBox(width: AppDimens.space8),
        if (ratios.whtr != null)
          Expanded(
            child: _RatioTile(
              label: 'Waist-to-height',
              value: ratios.whtr!.toStringAsFixed(2),
              highlightColor: ratios.whtr! >= 0.5 ? scheme.primary : null,
            ),
          ),
        if ((ratios.whr != null || ratios.whtr != null) &&
            ratios.leanMassKg != null)
          const SizedBox(width: AppDimens.space8),
        if (ratios.leanMassKg != null)
          Expanded(
            child: _RatioTile(
              label: 'Lean mass',
              value: UnitConverter.formatWeight(ratios.leanMassKg!, weightUnit),
            ),
          ),
      ],
    );
  }
}

class _RatioTile extends StatelessWidget {
  const _RatioTile({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final String label;
  final String value;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(
          color: highlightColor ?? scheme.outlineVariant,
          width: AppDimens.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.numberLarge(
              highlightColor ?? scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
