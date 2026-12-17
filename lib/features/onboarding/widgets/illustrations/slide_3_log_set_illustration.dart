import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

/// Slide 3 illustration: expanded Lat Pulldown card with completed set and Done button.
class Slide3LogSetIllustration extends StatelessWidget {
  const Slide3LogSetIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.space16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppDimens.borderWidth,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lat Pulldown',
                  style: AppTextStyles.title(scheme.onSurface),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_up_outlined,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: AppDimens.space12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.space12,
              vertical: AppDimens.space8,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
              border: Border.all(
                color: appColors.success,
                width: AppDimens.borderWidth,
              ),
            ),
            child: Row(
              children: [
                Text(
                  '1',
                  style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
                ),
                const SizedBox(width: AppDimens.space12),
                Expanded(
                  child: Text(
                    '10 reps',
                    style: AppTextStyles.numberLarge(scheme.onSurface),
                  ),
                ),
                Expanded(
                  child: Text(
                    '42.5 kg',
                    style: AppTextStyles.numberLarge(scheme.onSurface),
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: appColors.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: 16,
                    color: appColors.onSuccessContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.space12),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.space16,
                vertical: AppDimens.space8,
              ),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(AppDimens.radiusButton),
              ),
              child: Text(
                'Done',
                style: AppTextStyles.label(scheme.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
