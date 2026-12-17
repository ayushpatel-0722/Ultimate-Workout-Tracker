import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';

/// Text button with optional leading icon and ≥48px tap target.
///
/// Example:
/// ```dart
/// AppButtonText(label: 'Add set', icon: Icons.add, onPressed: () {})
/// ```
class AppButtonText extends StatelessWidget {
  const AppButtonText({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final color = isDestructive ? scheme.error : scheme.primary;

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: Size(sc.minTapTarget, sc.minTapTarget),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: sc.setWidth(AppSpacing.smallIconSize)),
            AppSizedBox.w4,
          ],
          Text(label),
        ],
      ),
    );
  }
}
