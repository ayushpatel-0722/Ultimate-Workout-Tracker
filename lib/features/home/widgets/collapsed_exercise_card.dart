import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';

class CollapsedExerciseCard extends StatelessWidget {
  const CollapsedExerciseCard({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
    this.onRemove,
  });

  final HomeExerciseItem item;
  final int index;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final isCardio = item.category.toLowerCase().contains('cardio');
    final indexLabel = (index + 1).toString().padLeft(2, '0');

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.lg),
        vertical: sc.setHeight(AppSpacing.md),
      ),
      child: Row(
        children: [
          _buildLeadingBadge(scheme, sc, isCardio, indexLabel),
          AppSizedBox.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title(scheme.onSurface)
                      .copyWith(fontSize: sc.setSp(16)),
                ),
                AppSizedBox.h4,
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.lastSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.numberSmall(
                          scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (item.activeTimerLabel != null) ...[
                      AppSizedBox.w8,
                      AppChip(label: item.activeTimerLabel!, isSelected: true),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (item.isExtra && onRemove != null)
            AppIconButton(
              icon: Icons.delete_outline,
              tooltip: 'Remove ${item.name}',
              color: scheme.error,
              onPressed: onRemove,
            ),
          Icon(
            Icons.keyboard_arrow_down_outlined,
            size: sc.setWidth(AppSpacing.iconSize),
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _buildLeadingBadge(
    ColorScheme scheme,
    SizeConfig sc,
    bool isCardio,
    String indexLabel,
  ) {
    final size = sc.setWidth(40);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      alignment: Alignment.center,
      child: isCardio
          ? Icon(
              Icons.directions_run_outlined,
              size: sc.setWidth(AppSpacing.smallIconSize),
              color: scheme.onSurfaceVariant,
            )
          : Text(
              indexLabel,
              style: AppTextStyles.numberSmall(scheme.primary).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
