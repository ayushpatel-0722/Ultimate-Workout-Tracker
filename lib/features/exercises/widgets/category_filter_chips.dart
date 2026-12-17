import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';

/// Horizontal scrollable pill chips: "All" + every category in sort_order.
class CategoryFilterChips extends StatelessWidget {
  const CategoryFilterChips({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<Category> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = <String>['All', for (final cat in categories) cat.name];
    final selectedIndex = selectedCategoryId == null
        ? 0
        : categories.indexWhere((c) => c.id == selectedCategoryId) + 1;

    return AppFilterChipRow(
      items: items,
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      onSelected: (index) {
        onSelected(index == 0 ? null : categories[index - 1].id);
      },
    );
  }
}
