import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Accessible icon button enforcing ≥48px tap target and required semantic tooltip.
///
/// Example:
/// ```dart
/// AppIconButton(icon: Icons.edit_outlined, tooltip: 'Edit', onPressed: () {})
/// ```
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: BoxConstraints(
        minWidth: sc.minTapTarget,
        minHeight: sc.minTapTarget,
      ),
      icon: Icon(
        icon,
        size: sc.setWidth(AppSpacing.iconSize),
        color: color ?? scheme.onSurface,
      ),
    );
  }
}
