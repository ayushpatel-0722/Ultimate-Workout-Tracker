import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';

/// Outlined secondary button with optional accent or destructive tint.
///
/// Example:
/// ```dart
/// AppButtonOutlined(label: 'Cancel', onPressed: () {})
/// ```
class AppButtonOutlined extends StatelessWidget {
  const AppButtonOutlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.usePrimaryColor = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool usePrimaryColor;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final fg = usePrimaryColor ? scheme.primary : scheme.onSurface;
    final border = usePrimaryColor ? scheme.primary : scheme.outlineVariant;

    return SizedBox(
      width: expand ? double.infinity : null,
      height: sc.minTapTarget,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          side: BorderSide(color: border, width: AppSpacing.borderWidth),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              sc.radius(AppSpacing.buttonRadius),
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: sc.setWidth(AppSpacing.smallIconSize)),
              AppSizedBox.w8,
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
