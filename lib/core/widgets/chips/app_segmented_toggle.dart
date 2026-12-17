import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Full-width pill segmented toggle (`List | Calendar`, `Overview | History | Compare`).
///
/// Example:
/// ```dart
/// AppSegmentedToggle(labels: ['List', 'Calendar'], selectedIndex: 0, onChanged: (i) {})
/// ```
class AppSegmentedToggle extends StatelessWidget {
  const AppSegmentedToggle({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final pillRadius = BorderRadius.circular(sc.radius(AppSpacing.pillRadius));

    return Container(
      height: sc.minTapTarget,
      padding: EdgeInsets.all(sc.setWidth(AppSpacing.xs)),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: pillRadius,
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Material(
                color: i == selectedIndex
                    ? scheme.secondaryContainer
                    : scheme.surface.withValues(alpha: 0),
                borderRadius: pillRadius,
                child: InkWell(
                  borderRadius: pillRadius,
                  onTap: () => onChanged(i),
                  child: Center(
                    child: Text(
                      labels[i],
                      style:
                          AppTextStyles.body(
                            i == selectedIndex
                                ? scheme.onSecondaryContainer
                                : scheme.onSurfaceVariant,
                          ).copyWith(
                            fontSize: sc.setSp(14),
                            fontWeight: i == selectedIndex
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
