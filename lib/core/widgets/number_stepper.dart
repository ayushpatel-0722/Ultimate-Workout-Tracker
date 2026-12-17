import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

/// Compact +/- numeric stepper with tabular monospace readout.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
    this.step = 1,
    this.suffix,
  });

  final num value;
  final ValueChanged<num> onChanged;
  final num min;
  final num max;
  final num step;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final formatted =
        value == value.roundToDouble() ? value.toInt().toString() : '$value';

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppDimens.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            constraints: const BoxConstraints(
              minWidth: AppDimens.minTapTarget,
              minHeight: AppDimens.minTapTarget,
            ),
            onPressed: value - step >= min
                ? () => onChanged(value - step)
                : null,
            icon: const Icon(Icons.remove_outlined),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.space8),
            child: Text(
              suffix != null ? '$formatted $suffix' : formatted,
              style: AppTextStyles.numberLarge(scheme.onSurface),
            ),
          ),
          IconButton(
            constraints: const BoxConstraints(
              minWidth: AppDimens.minTapTarget,
              minHeight: AppDimens.minTapTarget,
            ),
            onPressed: value + step <= max
                ? () => onChanged(value + step)
                : null,
            icon: const Icon(Icons.add_outlined),
          ),
        ],
      ),
    );
  }
}
