import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Single exercise row inside a category group card with drag handle,
/// subtitle, optional Archived pill, editable sets pill, and swipe/trash delete.
class RoutineExerciseTile extends StatelessWidget {
  const RoutineExerciseTile({
    super.key,
    required this.item,
    required this.index,
    required this.onChangeSets,
    required this.onRemove,
  });

  final RoutineExerciseItem item;
  final int index;
  final ValueChanged<int> onChangeSets;
  final VoidCallback onRemove;

  Future<void> _showSetsSheet(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final setsNotifier = ValueNotifier<int>(item.targetSets);
    final result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(
            SizeConfig.instance.radius(AppSpacing.sheetTopRadius),
          ),
        ),
      ),
      builder: (sheetContext) {
        return ValueListenableBuilder<int>(
          valueListenable: setsNotifier,
          builder: (_, currentSets, _) {
            return AppBottomSheetShell(
              title: item.exerciseName,
              trailing: AppIconButton(
                icon: Icons.close_outlined,
                tooltip: l10n.commonClose,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
              footer: AppButtonPrimary(
                label: l10n.commonDone,
                onPressed: () => Navigator.of(sheetContext).pop(currentSets),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: SizeConfig.instance.setHeight(AppSpacing.lg),
                ),
                child: AppNumberStepper(
                  value: currentSets,
                  min: AppConstants.minSets,
                  max: AppConstants.maxSets,
                  suffix: currentSets == 1 ? 'set' : 'sets',
                  onChanged: (v) => setsNotifier.value = v.toInt(),
                ),
              ),
            );
          },
        );
      },
    );
    setsNotifier.dispose();
    if (result != null && result != item.targetSets) {
      onChangeSets(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final setsLabel = item.targetSets == 1
        ? '1 set'
        : '${item.targetSets} sets';

    return AppSwipeToDelete(
      itemKey: ValueKey('dismiss_${item.id}'),
      radius: AppSpacing.inputRadius,
      onDismissed: onRemove,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: sc.setHeight(AppSpacing.largeButtonHeight),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sc.setWidth(AppSpacing.sm),
            vertical: sc.setHeight(AppSpacing.sm),
          ),
          child: Row(
            children: [
              _buildDragHandle(scheme, sc),
              Expanded(child: _buildTitleColumn(theme, scheme, l10n)),
              AppSizedBox.w8,
              AppChip(label: setsLabel, onTap: () => _showSetsSheet(context)),
              AppIconButton(
                icon: Icons.delete_outline,
                tooltip: 'Remove ${item.exerciseName}',
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDragHandle(ColorScheme scheme, SizeConfig sc) {
    return ReorderableDragStartListener(
      index: index,
      child: SizedBox(
        width: sc.setWidth(AppSpacing.xxl + AppSpacing.xs),
        height: sc.minTapTarget,
        child: Icon(
          Icons.drag_handle_outlined,
          size: sc.setWidth(AppSpacing.iconSize),
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildTitleColumn(
    ThemeData theme,
    ColorScheme scheme,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                item.exerciseName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (item.isArchived) ...[
              AppSizedBox.w8,
              AppChip(label: l10n.exercisesArchivedBadge),
            ],
          ],
        ),
        AppSizedBox.h2,
        Text(
          item.subtitleLine,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
