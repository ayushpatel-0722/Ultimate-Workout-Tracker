import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';

/// Consistent ≥56px list row with optional leading icon, subtitle, and trailing widget.
///
/// Example:
/// ```dart
/// AppListTile(title: 'Data Management', onTap: () {})
/// ```
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.isDestructive = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final titleColor = isDestructive ? scheme.error : scheme.onSurface;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: sc.setHeight(56)),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sc.setWidth(AppSpacing.lg),
            vertical: sc.setHeight(AppSpacing.sm),
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, AppSizedBox.w16],
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.body(titleColor)),
                    if (subtitle != null) ...[
                      AppSizedBox.h2,
                      Text(
                        subtitle!,
                        style: AppTextStyles.label(scheme.onSurfaceVariant)
                            .copyWith(fontWeight: FontWeight.w400),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[AppSizedBox.w8, trailing!],
            ],
          ),
        ),
      ),
    );
  }
}
