import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Pill chip supporting selected, outlined, or soft secondary container styles.
///
/// Example:
/// ```dart
/// AppChip(label: 'Chest', isSelected: true, onTap: () {})
/// ```
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.isOutlined = false,
    this.useSecondaryContainer = false,
    this.onTap,
    this.trailingIcon,
  });

  final String label;
  final bool isSelected;
  final bool isOutlined;
  final bool useSecondaryContainer;
  final VoidCallback? onTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final radius = BorderRadius.circular(sc.radius(AppSpacing.pillRadius));

    final Color bg;
    final Color fg;
    final Border? border;

    if (isSelected) {
      bg = scheme.primary;
      fg = scheme.onPrimary;
      border = null;
    } else if (isOutlined) {
      bg = scheme.surface.withValues(alpha: 0);
      fg = scheme.primary;
      border = Border.all(color: scheme.primary, width: AppSpacing.borderWidth);
    } else if (useSecondaryContainer) {
      bg = scheme.secondaryContainer;
      fg = scheme.onSecondaryContainer;
      border = null;
    } else {
      bg = scheme.surfaceContainer;
      fg = scheme.onSurface;
      border = Border.all(
        color: scheme.outlineVariant,
        width: AppSpacing.borderWidth,
      );
    }

    final inner = Container(
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.md),
        vertical: sc.setHeight(6),
      ),
      decoration: BoxDecoration(borderRadius: radius, border: border),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyles.label(fg).copyWith(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (trailingIcon != null) ...[
            SizedBox(width: sc.setWidth(AppSpacing.xs)),
            Icon(trailingIcon, size: sc.setWidth(14), color: fg),
          ],
        ],
      ),
    );

    return Material(
      color: bg,
      borderRadius: radius,
      child: onTap != null
          ? InkWell(borderRadius: radius, onTap: onTap, child: inner)
          : inner,
    );
  }
}
