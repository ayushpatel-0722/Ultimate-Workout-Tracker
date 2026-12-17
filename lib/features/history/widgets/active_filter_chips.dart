import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';

/// Amber-outlined pills for active History filters; tap × to remove.
class ActiveFilterChips extends StatelessWidget {
  const ActiveFilterChips({
    super.key,
    required this.filter,
    required this.categories,
    required this.onRemoveDate,
    required this.onRemoveExercise,
    required this.onRemoveCategory,
    required this.onRemoveTimeOfDay,
  });

  final HistoryFilter filter;
  final List<Category> categories;
  final VoidCallback onRemoveDate;
  final VoidCallback onRemoveExercise;
  final ValueChanged<String> onRemoveCategory;
  final ValueChanged<TimeOfDayFilter> onRemoveTimeOfDay;

  @override
  Widget build(BuildContext context) {
    if (!filter.hasActiveFilters) return const SizedBox.shrink();

    final sc = SizeConfig.instance;
    final categoryNames = {for (final c in categories) c.id: c.name};
    final chips = <Widget>[];

    if (filter.datePreset != null) {
      final label =
          filter.datePreset == HistoryDatePreset.custom &&
              filter.fromDate != null &&
              filter.toDate != null
          ? '${AppDateUtils.formatFullDate(filter.fromDate!)} – ${AppDateUtils.formatFullDate(filter.toDate!)}'
          : filter.datePreset!.label;
      chips.add(_buildChip(label, onRemoveDate));
    }

    if (filter.exerciseName != null && filter.exerciseName!.isNotEmpty) {
      chips.add(_buildChip(filter.exerciseName!, onRemoveExercise));
    }

    for (final catId in filter.categoryIds) {
      chips.add(
        _buildChip(
          categoryNames[catId] ?? catId,
          () => onRemoveCategory(catId),
        ),
      );
    }

    for (final tod in filter.timesOfDay) {
      chips.add(_buildChip(tod.label, () => onRemoveTimeOfDay(tod)));
    }

    return SizedBox(
      height: sc.setHeight(AppSpacing.xxl + AppSpacing.sm),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, _) => AppSizedBox.w8,
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }

  Widget _buildChip(String label, VoidCallback onRemove) {
    return Center(
      child: AppChip(
        label: label,
        isOutlined: true,
        trailingIcon: Icons.close_outlined,
        onTap: onRemove,
      ),
    );
  }
}
