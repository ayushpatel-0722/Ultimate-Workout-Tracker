import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Card with "Rest day" label and a Switch.
/// Turning ON when the day has exercises prompts confirmation.
class RestDayTile extends StatelessWidget {
  const RestDayTile({
    super.key,
    required this.weekday,
    required this.isRestDay,
    required this.exerciseCount,
    required this.onToggle,
  });

  final int weekday;
  final bool isRestDay;
  final int exerciseCount;
  final ValueChanged<bool> onToggle;

  Future<void> _handleChange(BuildContext context, bool nextValue) async {
    if (nextValue && exerciseCount > 0) {
      final dayName = AppDateUtils.weekdayName(weekday);
      final exWord = exerciseCount == 1 ? 'exercise' : 'exercises';
      final confirmed = await AppConfirmDialog.show(
        context,
        title: 'Mark $dayName as a rest day?',
        message:
            'Its $exerciseCount $exWord stay saved but Home will show a rest day.',
        confirmLabel: 'Mark rest day',
      );
      if (!confirmed) return;
    }
    onToggle(nextValue);
  }

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.lg),
        vertical: sc.setHeight(AppSpacing.xs),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: sc.minTapTarget),
        child: Row(
          children: [
            Icon(
              Icons.bedtime_outlined,
              size: sc.setWidth(AppSpacing.iconSize),
              color: isRestDay ? scheme.primary : scheme.onSurfaceVariant,
            ),
            AppSizedBox.w12,
            Expanded(
              child: Text(
                l10n.routinesRestDay,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Switch(
              value: isRestDay,
              activeThumbColor: scheme.onPrimary,
              activeTrackColor: scheme.primary,
              onChanged: (value) => _handleChange(context, value),
            ),
          ],
        ),
      ),
    );
  }
}
