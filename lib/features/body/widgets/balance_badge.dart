import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';

class BalanceBadge extends StatelessWidget {
  const BalanceBadge({super.key, required this.category});

  final BalanceCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;

    final color = switch (category) {
      BalanceCategory.balanced => appColors.success,
      BalanceCategory.slight => scheme.primary,
      BalanceCategory.noticeable => scheme.error,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Text(
        category.label,
        style: AppTextStyles.label(color).copyWith(fontSize: 10),
      ),
    );
  }
}
