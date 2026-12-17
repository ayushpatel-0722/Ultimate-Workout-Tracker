import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Pill-shaped linear progress bar using `colorScheme.primary`.
///
/// Example:
/// ```dart
/// AppProgressBar(value: 0.33)
/// ```
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.height = 6});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return ClipRRect(
      borderRadius: BorderRadius.circular(sc.radius(AppSpacing.pillRadius)),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: sc.setHeight(height),
        backgroundColor: scheme.surfaceContainerHigh,
        valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
      ),
    );
  }
}
