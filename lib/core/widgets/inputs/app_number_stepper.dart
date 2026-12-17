import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Compact `- value +` numeric stepper with tabular monospace readout.
///
/// Example:
/// ```dart
/// AppNumberStepper(value: 3, min: 1, max: 10, onChanged: (v) {})
/// ```
class AppNumberStepper extends StatelessWidget {
  const AppNumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
    this.step = 1,
    this.suffix,
    this.decrementTooltip = 'Decrease',
    this.incrementTooltip = 'Increase',
  });

  final num value;
  final ValueChanged<num> onChanged;
  final num min;
  final num max;
  final num step;
  final String? suffix;
  final String decrementTooltip;
  final String incrementTooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final formatted = value == value.roundToDouble()
        ? value.toInt().toString()
        : '$value';

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: decrementTooltip,
            constraints: BoxConstraints(
              minWidth: sc.minTapTarget,
              minHeight: sc.minTapTarget,
            ),
            onPressed: value - step >= min
                ? () => onChanged(value - step)
                : null,
            icon: const Icon(Icons.remove_outlined),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.sm),
            ),
            child: Text(
              suffix != null ? '$formatted $suffix' : formatted,
              style: AppTextStyles.numberLarge(scheme.onSurface),
            ),
          ),
          IconButton(
            tooltip: incrementTooltip,
            constraints: BoxConstraints(
              minWidth: sc.minTapTarget,
              minHeight: sc.minTapTarget,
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
