import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_state.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/routine_exercise_tile.dart';

IconData categoryIconFromName(String? iconName) {
  return switch (iconName) {
    'directions_run' => Icons.directions_run_outlined,
    'accessibility_new' => Icons.accessibility_new_outlined,
    'favorite' => Icons.favorite_outline,
    'sports_gymnastics' => Icons.sports_gymnastics_outlined,
    _ => Icons.fitness_center_outlined,
  };
}

/// Expandable/collapsible card grouping exercises by category (no setState).
class CategoryGroupCard extends StatelessWidget {
  const CategoryGroupCard({
    super.key,
    required this.group,
    required this.onReorder,
    required this.onChangeSets,
    required this.onRemove,
  });

  final CategoryGroup group;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(String id, int sets) onChangeSets;
  final void Function(String id) onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context)
            .copyWith(dividerColor: scheme.surface.withValues(alpha: 0)),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: EdgeInsets.symmetric(
            horizontal: sc.setWidth(AppSpacing.lg),
            vertical: sc.setHeight(AppSpacing.xs),
          ),
          leading: Container(
            width: sc.setWidth(36),
            height: sc.setWidth(36),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(
                sc.radius(AppSpacing.smallRadius),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              categoryIconFromName(group.categoryIconName),
              size: sc.setWidth(20),
              color: scheme.onSecondaryContainer,
            ),
          ),
          title: Text(
            group.categoryName,
            style: AppTextStyles.title(scheme.onSurface),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppChip(
                label: '${group.exercises.length}',
                useSecondaryContainer: true,
              ),
              AppSizedBox.w8,
              Icon(
                Icons.keyboard_arrow_down_outlined,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          children: [
            const Divider(height: 1),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              padding: EdgeInsets.symmetric(
                vertical: sc.setHeight(AppSpacing.xs),
              ),
              itemCount: group.exercises.length,
              onReorderItem: (oldIndex, newIndex) {
                final adjusted = oldIndex < newIndex ? newIndex + 1 : newIndex;
                onReorder(oldIndex, adjusted);
              },
              itemBuilder: (_, index) {
                final item = group.exercises[index];
                return RoutineExerciseTile(
                  key: ValueKey(item.id),
                  item: item,
                  index: index,
                  onChangeSets: (sets) => onChangeSets(item.id, sets),
                  onRemove: () => onRemove(item.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
