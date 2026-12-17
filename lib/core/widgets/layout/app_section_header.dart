import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Small-caps section header (`11px`, `#9BA3B4` / `onSurfaceVariant`).
///
/// Example:
/// ```dart
/// AppSectionHeader(title: 'WORKOUT')
/// ```
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({super.key, required this.title, this.padding});

  final String title;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return Padding(
      padding:
          padding ??
          EdgeInsets.only(
            left: sc.setWidth(AppSpacing.xs),
            bottom: sc.setHeight(AppSpacing.sm),
          ),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.label(scheme.onSurfaceVariant).copyWith(
          fontSize: sc.setSp(11),
          letterSpacing: 0.7,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
