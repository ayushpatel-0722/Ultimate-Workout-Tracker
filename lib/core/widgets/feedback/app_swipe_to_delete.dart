import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Swipe-left-to-delete wrapper using theme error colors.
///
/// Example:
/// ```dart
/// AppSwipeToDelete(itemKey: ValueKey(id), onDismissed: () {}, child: row)
/// ```
class AppSwipeToDelete extends StatelessWidget {
  const AppSwipeToDelete({
    super.key,
    required this.itemKey,
    required this.child,
    required this.onDismissed,
    this.confirmDismiss,
    this.radius = AppSpacing.cardRadius,
  });

  final Key itemKey;
  final Widget child;
  final VoidCallback onDismissed;
  final ConfirmDismissCallback? confirmDismiss;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return Dismissible(
      key: itemKey,
      direction: DismissDirection.endToStart,
      confirmDismiss: confirmDismiss,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: sc.setWidth(AppSpacing.lg)),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(sc.radius(radius)),
        ),
        child: Icon(
          Icons.delete_outline,
          size: sc.setWidth(AppSpacing.iconSize),
          color: scheme.onError,
        ),
      ),
      child: child,
    );
  }
}
