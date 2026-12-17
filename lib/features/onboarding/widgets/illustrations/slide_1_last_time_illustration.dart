import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

/// Slide 1 illustration: "LAST TIME / TODAY" comparison rows.
class Slide1LastTimeIllustration extends StatelessWidget {
  const Slide1LastTimeIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const SizedBox(width: 48),
            Expanded(
              child: Text(
                'LAST TIME',
                style: AppTextStyles.label(scheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: AppDimens.space8),
            Expanded(
              child: Text(
                'TODAY',
                style: AppTextStyles.label(scheme.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.space12),
        _ComparisonRow(
          setLabel: 'Set 1',
          lastText: 'Last 10 × 40',
          todayText: '42.5 kg',
          isHighlighted: true,
        ),
        const SizedBox(height: AppDimens.space12),
        Opacity(
          opacity: 0.45,
          child: _ComparisonRow(
            setLabel: 'Set 2',
            lastText: 'Last 10 × 40',
            todayText: '40',
            isHighlighted: false,
          ),
        ),
      ],
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.setLabel,
    required this.lastText,
    required this.todayText,
    required this.isHighlighted,
  });

  final String setLabel;
  final String lastText;
  final String todayText;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(
            setLabel,
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.space12,
              vertical: AppDimens.space12,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppDimens.radiusInput),
              border: Border.all(
                color: scheme.outlineVariant,
                width: AppDimens.borderWidth,
              ),
            ),
            child: Text(
              lastText,
              style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: AppDimens.space8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.space12,
              vertical: AppDimens.space12,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppDimens.radiusInput),
              border: Border.all(
                color: isHighlighted ? scheme.primary : scheme.outlineVariant,
                width: AppDimens.borderWidth,
              ),
            ),
            child: Text(
              todayText,
              style: AppTextStyles.numberLarge(scheme.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
