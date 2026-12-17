import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';

/// Picker for [TrackingType] showing a check mark on the selected item and
/// helper text "Decides the fields on the Home card."
class TrackingTypeDropdown extends StatelessWidget {
  const TrackingTypeDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final TrackingType value;
  final ValueChanged<TrackingType> onChanged;

  Future<void> _openPicker(BuildContext context) async {
    final sc = SizeConfig.instance;
    final picked = await showModalBottomSheet<TrackingType>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(sc.radius(AppSpacing.sheetTopRadius)),
        ),
      ),
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return AppBottomSheetShell(
          title: 'Tracking type',
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final type in TrackingType.values)
                AppListTile(
                  title: type.label,
                  trailing: type == value
                      ? Icon(Icons.check, color: scheme.primary)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(type),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tracking type',
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        AppSizedBox.h4,
        InkWell(
          borderRadius: BorderRadius.circular(
            sc.radius(AppSpacing.inputRadius),
          ),
          onTap: () => _openPicker(context),
          child: Container(
            height: sc.setHeight(AppSpacing.largeButtonHeight - AppSpacing.xs),
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.lg),
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(
                sc.radius(AppSpacing.inputRadius),
              ),
              border: Border.all(
                color: scheme.outlineVariant,
                width: AppSpacing.borderWidth,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(value.label, style: theme.textTheme.bodyLarge),
                ),
                Icon(
                  Icons.keyboard_arrow_down_outlined,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        AppSizedBox.h4,
        Text(
          'Decides the fields on the Home card.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
