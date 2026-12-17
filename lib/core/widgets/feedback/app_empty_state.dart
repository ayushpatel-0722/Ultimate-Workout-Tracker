import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';
import 'package:ultimateworkouttracker/core/widgets/buttons/app_button_primary.dart';

/// Centered empty / error state with icon, title, subtitle, and optional CTA.
///
/// Example:
/// ```dart
/// AppEmptyState(icon: Icons.history, title: 'No workouts yet', subtitle: '...')
/// ```
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(sc.setWidth(AppSpacing.xl)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: sc.setWidth(64),
              height: sc.setWidth(64),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(
                  sc.radius(AppSpacing.cardRadius),
                ),
              ),
              child: Icon(icon, size: sc.setWidth(32), color: scheme.primary),
            ),
            AppSizedBox.h16,
            Text(
              title,
              style: AppTextStyles.title(scheme.onSurface),
              textAlign: TextAlign.center,
            ),
            AppSizedBox.h8,
            Text(
              subtitle,
              style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              AppSizedBox.h24,
              AppButtonPrimary(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
