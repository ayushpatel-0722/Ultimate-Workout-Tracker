import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';
import 'package:ultimateworkouttracker/core/widgets/chips/app_chip.dart';

/// Horizontal scrollable row of [AppChip]s for filtering.
///
/// Example:
/// ```dart
/// AppFilterChipRow(items: ['All', 'Chest'], selectedIndex: 0, onSelected: (i) {})
/// ```
class AppFilterChipRow extends StatelessWidget {
  const AppFilterChipRow({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    return SizedBox(
      height: sc.minTapTarget,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: sc.setWidth(AppSpacing.pageMargin),
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => AppSizedBox.w8,
        itemBuilder: (_, index) => Center(
          child: AppChip(
            label: items[index],
            isSelected: index == selectedIndex,
            onTap: () => onSelected(index),
          ),
        ),
      ),
    );
  }
}
