import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Labeled dropdown field styled consistently with [AppTextField].
///
/// Example:
/// ```dart
/// AppDropdownField<String>(label: 'Equipment', value: 'Barbell', items: [...], onChanged: (v) {})
/// ```
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final radius = BorderRadius.circular(sc.radius(AppSpacing.inputRadius));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.label(scheme.onSurfaceVariant)),
        SizedBox(height: sc.setHeight(6)),
        DropdownButtonFormField<T>(
          key: ValueKey(value),
          initialValue: value,
          isExpanded: true,
          hint: hint != null
              ? Text(
                  hint!,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body(scheme.onSurfaceVariant),
                )
              : null,
          items: items,
          onChanged: onChanged,
          dropdownColor: scheme.surfaceContainerHigh,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: scheme.outlineVariant,
                width: AppSpacing.borderWidth,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: scheme.outlineVariant,
                width: AppSpacing.borderWidth,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.45),
                width: AppSpacing.borderWidth,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
