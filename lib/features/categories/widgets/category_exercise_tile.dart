import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Exercise row inside an expanded [CategoryCard].
class CategoryExerciseTile extends StatelessWidget {
  const CategoryExerciseTile({
    super.key,
    required this.index,
    required this.exercise,
    required this.onTap,
  });

  final int index;
  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final indexLabel = (index + 1).toString().padLeft(2, '0');

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: sc.setHeight(AppSpacing.largeButtonHeight),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sc.setWidth(AppSpacing.lg),
            vertical: sc.setHeight(AppSpacing.sm),
          ),
          child: Row(
            children: [
              SizedBox(
                width: sc.setWidth(28),
                child: Text(
                  indexLabel,
                  style: AppTextStyles.numberSmall(scheme.primary).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              AppSizedBox.w8,
              Expanded(child: _buildTitleColumn(theme, scheme, sc, l10n)),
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
    );
  }

  Widget _buildTitleColumn(
    ThemeData theme,
    ColorScheme scheme,
    SizeConfig sc,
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
              ),
            ],
          ],
        ),
        AppSizedBox.h4,
        Wrap(
          spacing: sc.setWidth(AppSpacing.xs),
          runSpacing: sc.setHeight(AppSpacing.xs),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              exercise.equipment,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            AppChip(
              label: exercise.trackingType.label,
              useSecondaryContainer: true,
            ),
          ],
        ),
      ],
    );
  }
}
