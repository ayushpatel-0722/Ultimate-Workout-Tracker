import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';

/// Modal bottom sheet shell with grab handle, header, body, and optional footer.
///
/// Example:
/// ```dart
/// AppBottomSheetShell(title: 'Filters', child: listView)
/// ```
class AppBottomSheetShell extends StatelessWidget {
  const AppBottomSheetShell({
    super.key,
    required this.title,
    this.stepLabel,
    this.leading,
    this.trailing,
    required this.child,
    this.footer,
    this.heightFraction,
  });

  final String title;
  final String? stepLabel;
  final Widget? leading;
  final Widget? trailing;
  final Widget child;
  final Widget? footer;
  final double? heightFraction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    final body = Column(
      mainAxisSize: heightFraction == null
          ? MainAxisSize.min
          : MainAxisSize.max,
      children: [
        AppSizedBox.h12,
        Container(
          width: sc.setWidth(36),
          height: sc.setHeight(4),
          decoration: BoxDecoration(
            color: scheme.outlineVariant,
            borderRadius: BorderRadius.circular(
              sc.radius(AppSpacing.pillRadius),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            sc.setWidth(AppSpacing.sm),
            sc.setHeight(AppSpacing.sm),
            sc.setWidth(AppSpacing.lg),
            sc.setHeight(AppSpacing.md),
          ),
          child: Row(
            children: [
              if (leading != null) leading! else AppSizedBox.w8,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (stepLabel != null)
                      Text(
                        stepLabel!,
                        style: AppTextStyles.numberSmall(
                          scheme.onSurfaceVariant,
                        ).copyWith(fontSize: sc.setSp(12)),
                      ),
                    Text(title, style: AppTextStyles.title(scheme.onSurface)),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
        const Divider(height: 1),
        if (heightFraction != null)
          Expanded(child: child)
        else
          Flexible(child: child),
        if (footer != null)
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
              child: footer!,
            ),
          ),
      ],
    );

    if (heightFraction == null) return SafeArea(child: body);
    return SizedBox(
      height: MediaQuery.of(context).size.height * heightFraction!,
      child: body,
    );
  }
}
