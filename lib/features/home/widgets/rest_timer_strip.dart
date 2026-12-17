import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class RestTimerStrip extends StatelessWidget {
  const RestTimerStrip({
    super.key,
    required this.remainingSeconds,
    required this.onAdd15,
    required this.onSkip,
  });

  final int remainingSeconds;
  final VoidCallback onAdd15;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.md),
        vertical: sc.setHeight(AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.timer_outlined,
            size: sc.setWidth(20),
            color: scheme.onSurfaceVariant,
          ),
          AppSizedBox.w8,
          Expanded(
            child: Text(
              'Rest ${DurationFormat.formatTimerSeconds(remainingSeconds)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.numberLarge(scheme.onSurface)
                  .copyWith(fontSize: sc.setSp(14)),
            ),
          ),
          AppSizedBox.w8,
          AppChip(
            label: l10n.homeRestAdd15,
            useSecondaryContainer: true,
            onTap: onAdd15,
          ),
          AppSizedBox.w4,
          AppChip(
            label: l10n.homeRestSkip,
            useSecondaryContainer: true,
            onTap: onSkip,
          ),
        ],
      ),
    );
  }
}
