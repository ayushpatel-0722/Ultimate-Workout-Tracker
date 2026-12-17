import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Standard app bar with optional subtitle and actions.
///
/// Example:
/// ```dart
/// AppAppBar(title: 'Settings', actions: [IconButton(...)])
/// ```
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.automaticallyImplyLeading = true,
  });

  final String? title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => Size.fromHeight(SizeConfig.instance.setHeight(56));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return AppBar(
      toolbarHeight: sc.setHeight(56),
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      actions: actions,
      title: title == null
          ? null
          : subtitle == null
          ? Text(title!)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title!),
                Text(
                  subtitle!,
                  style: AppTextStyles.numberSmall(scheme.onSurfaceVariant)
                      .copyWith(fontSize: sc.setSp(12)),
                ),
              ],
            ),
    );
  }
}
