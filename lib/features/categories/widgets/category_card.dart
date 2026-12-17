import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/features/categories/widgets/category_exercise_tile.dart';
import 'package:ultimateworkouttracker/features/categories/widgets/category_icon_tile.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Expandable category card showing icon, name, exercise count, and exercises.
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.item,
    required this.isExpanded,
    required this.isLoading,
    required this.exercises,
    required this.onToggle,
    required this.onExerciseTap,
  });

  final CategoryWithCount item;
  final bool isExpanded;
  final bool isLoading;
  final List<Exercise> exercises;
  final VoidCallback onToggle;
  final ValueChanged<String> onExerciseTap;

  String _countLabel(int count) {
    if (count == 0) return 'No exercises';
    if (count == 1) return '1 exercise';
    return '$count exercises';
  }

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final countText = _countLabel(item.exerciseCount);

    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: isExpanded ? scheme.primary : scheme.outlineVariant,
      child: Column(
        children: [
          _buildHeader(theme, scheme, sc, countText),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: const Cubic(0.2, 0, 0, 1),
            alignment: Alignment.topCenter,
            child: isExpanded
                ? _buildExpandedContent(context, theme, scheme, sc)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    ThemeData theme,
    ColorScheme scheme,
    SizeConfig sc,
    String countText,
  ) {
    return Semantics(
      button: true,
      label:
          '${item.category.name}, $countText, ${isExpanded ? "expanded" : "collapsed"}',
      child: InkWell(
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.cardRadius)),
        onTap: onToggle,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: sc.setHeight(72),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.lg),
              vertical: sc.setHeight(AppSpacing.md),
            ),
            child: Row(
              children: [
                CategoryIconTile(
                  iconName: item.category.iconName,
                  colorHex: item.category.colorHex,
                ),
                AppSizedBox.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.category.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppSizedBox.h2,
                      Text(
                        countText,
                        style: AppTextStyles.numberSmall(
                          scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_outlined
                      : Icons.keyboard_arrow_down_outlined,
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

  Widget _buildExpandedContent(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    SizeConfig sc,
  ) {
    final l10n = AppLocalizations.of(context);
    if (isLoading) {
      return AppShimmer(
        child: Padding(
          padding: EdgeInsets.all(sc.setWidth(AppSpacing.lg)),
          child: Column(
            children: [
              AppSkeletonLine(widthFactor: 0.65, height: sc.setHeight(14)),
              AppSizedBox.h8,
              AppSkeletonLine(widthFactor: 0.48, height: sc.setHeight(14)),
            ],
          ),
        ),
      );
    }

    if (exercises.isEmpty) {
      return Column(
        children: [
          const Divider(height: 1),
          Padding(
            padding: EdgeInsets.all(sc.setWidth(AppSpacing.lg)),
            child: Text(
              l10n.categoriesNoExercises,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < exercises.length; i++) ...[
          const Divider(height: 1),
          CategoryExerciseTile(
            index: i,
            exercise: exercises[i],
            onTap: () => onExerciseTap(exercises[i].id),
          ),
        ],
      ],
    );
  }
}
