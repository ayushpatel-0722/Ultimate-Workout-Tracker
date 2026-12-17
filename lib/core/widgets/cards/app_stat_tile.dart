import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';

/// Metric stat tile with label, tabular mono value, and optional badge/change line.
///
/// Example:
/// ```dart
/// AppStatTile(label: 'Best set', value: '80 kg × 6', showTrophy: true)
/// ```
class AppStatTile extends StatelessWidget {
  const AppStatTile({
    super.key,
    required this.label,
    required this.value,
    this.changeText,
    this.changeColor,
    this.badgeText,
    this.badgeColor,
    this.showTrophy = false,
    this.useContainerHigh = false,
  });

  final String label;
  final String value;
  final String? changeText;
  final Color? changeColor;
  final String? badgeText;
  final Color? badgeColor;
  final bool showTrophy;
  final bool useContainerHigh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final radius = sc.radius(
      useContainerHigh ? AppSpacing.inputRadius : AppSpacing.cardRadius,
    );

    return Container(
      padding: EdgeInsets.all(sc.setWidth(AppSpacing.md)),
      decoration: BoxDecoration(
        color: useContainerHigh
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
              if (showTrophy)
                Icon(
                  Icons.emoji_events_outlined,
                  size: sc.setWidth(16),
                  color: scheme.primary,
                ),
              if (badgeText != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: sc.setWidth(6),
                    vertical: sc.setHeight(2),
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(
                      sc.radius(AppSpacing.pillRadius),
                    ),
                  ),
                  child: Text(
                    badgeText!,
                    style: AppTextStyles.label(
                      badgeColor ?? scheme.onSecondaryContainer,
                    ).copyWith(fontSize: sc.setSp(10)),
                  ),
                ),
            ],
          ),
          AppSizedBox.h4,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: AppTextStyles.timerLarge(scheme.onSurface)
                  .copyWith(fontSize: sc.setSp(18)),
            ),
          ),
          if (changeText != null) ...[
            AppSizedBox.h2,
            Text(
              changeText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.numberSmall(
                changeColor ?? scheme.onSurfaceVariant,
              ).copyWith(fontSize: sc.setSp(12)),
            ),
          ],
        ],
      ),
    );
  }
}
