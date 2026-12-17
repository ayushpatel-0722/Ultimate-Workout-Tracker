import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';

Color colorForChangeTone(BuildContext context, ChangeTone tone) {
  final scheme = Theme.of(context).colorScheme;
  final appColors = context.appColors;
  return switch (tone) {
    ChangeTone.positive => appColors.success,
    ChangeTone.negative => scheme.error,
    ChangeTone.neutral => scheme.onSurfaceVariant,
  };
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.changeText,
    this.changeTone = ChangeTone.neutral,
    this.badgeText,
    this.badgeColor,
  });

  final String label;
  final String value;
  final String? changeText;
  final ChangeTone changeTone;
  final String? badgeText;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppDimens.borderWidth,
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
              if (badgeText != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  ),
                  child: Text(
                    badgeText!,
                    style: AppTextStyles.label(
                      badgeColor ?? scheme.onSecondaryContainer,
                    ).copyWith(fontSize: 10),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.numberLarge(scheme.onSurface)
                .copyWith(fontSize: 18),
          ),
          if (changeText != null) ...[
            const SizedBox(height: 2),
            Text(
              changeText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.numberSmall(
                colorForChangeTone(context, changeTone),
              ).copyWith(fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
