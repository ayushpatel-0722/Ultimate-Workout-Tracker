import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// 64px row inside a grouped category card on All Exercises.
class ExerciseListTile extends StatelessWidget {
  const ExerciseListTile({
    super.key,
    required this.exercise,
    required this.onTap,
  });

  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: exercise.isArchived ? 0.55 : 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: sc.setHeight(AppSpacing.xxl * 2),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.lg),
              vertical: sc.setHeight(AppSpacing.sm),
            ),
            child: Row(
              children: [
                Expanded(child: _buildTitleColumn(theme, scheme, l10n)),
                AppSizedBox.w8,
                Icon(
                  Icons.chevron_right_outlined,
                  size: sc.setWidth(AppSpacing.iconSize),
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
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
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                exercise.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (exercise.isCustom) ...[
              AppSizedBox.w8,
              AppChip(
                label: l10n.exercisesCustomBadge,
                isOutlined: true,
                isSelected: true,
              ),
            ],
            if (exercise.isArchived) ...[
              AppSizedBox.w8,
              AppChip(label: l10n.exercisesArchivedBadge),
            ],
          ],
        ),
        AppSizedBox.h2,
        Text(
          '${exercise.equipment} · ${exercise.trackingType.label}',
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
