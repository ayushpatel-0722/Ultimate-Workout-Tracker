import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

/// Slide 2 illustration: wrapping Mon-Sun chips and Monday routine card.
class Slide2RoutineIllustration extends StatelessWidget {
  const Slide2RoutineIllustration({super.key});

  static const List<String> _days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppDimens.space8,
          runSpacing: AppDimens.space8,
          children: _days.map((day) {
            final isSelected = day == 'Mon';
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.space12,
                vertical: AppDimens.space8,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? scheme.primary
                    : scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                border: Border.all(
                  color: isSelected ? scheme.primary : scheme.outlineVariant,
                  width: AppDimens.borderWidth,
                ),
              ),
              child: Text(
                day,
                style: AppTextStyles.label(
                  isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppDimens.space16),
        Container(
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
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppDimens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monday — Chest & Triceps',
                      style: AppTextStyles.title(scheme.onSurface),
                    ),
                    const SizedBox(height: AppDimens.space4),
                    Text(
                      '6 exercises',
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
