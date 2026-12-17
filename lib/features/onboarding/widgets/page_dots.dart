import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';

/// Animated page indicator dots with an amber pill for the active slide.
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: AppDimens.standardCurve,
          margin: const EdgeInsets.symmetric(horizontal: AppDimens.space4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? scheme.primary : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          ),
        );
      }),
    );
  }
}
