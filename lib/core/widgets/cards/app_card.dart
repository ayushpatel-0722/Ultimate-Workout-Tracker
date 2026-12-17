import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Bordered flat card matching Dark Gym and Light/Hariyali themes.
///
/// Example:
/// ```dart
/// AppCard(child: Text('Content'))
/// ```
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.backgroundColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final radius = BorderRadius.circular(sc.radius(AppSpacing.cardRadius));
    final content = Padding(
      padding: padding ?? EdgeInsets.all(sc.setWidth(AppSpacing.cardPadding)),
      child: child,
    );

    return Material(
      color: backgroundColor ?? scheme.surfaceContainer,
      borderRadius: radius,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: borderColor ?? scheme.outlineVariant,
            width: AppSpacing.borderWidth,
          ),
        ),
        child: onTap != null
            ? InkWell(borderRadius: radius, onTap: onTap, child: content)
            : content,
      ),
    );
  }
}
