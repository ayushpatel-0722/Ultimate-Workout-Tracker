import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';

/// 7 round 44px chips Mon..Sun in a row.
/// Selected = amber fill; Today = small amber dot; Rest day = small moon icon.
class DaySelector extends StatelessWidget {
  const DaySelector({
    super.key,
    required this.selectedWeekday,
    required this.todayWeekday,
    required this.restDayWeekdays,
    required this.onSelectDay,
  });

  final int selectedWeekday;
  final int todayWeekday;
  final Set<int> restDayWeekdays;
  final ValueChanged<int> onSelectDay;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final weekday = index + 1;
        return Expanded(child: _buildDayItem(context, weekday));
      }),
    );
  }

  Widget _buildDayItem(BuildContext context, int weekday) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isSelected = weekday == selectedWeekday;
    final isToday = weekday == todayWeekday;
    final isRest = restDayWeekdays.contains(weekday);
    final chipSize = sc.setWidth(AppSpacing.xxl + AppSpacing.md);

    return Semantics(
      button: true,
      selected: isSelected,
      label: AppDateUtils.weekdayName(weekday),
      child: InkWell(
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.pillRadius)),
        onTap: () => onSelectDay(weekday),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: sc.minTapTarget),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOutCubic,
                width: chipSize,
                height: chipSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? scheme.primary : scheme.surfaceContainer,
                  border: isSelected
                      ? null
                      : Border.all(
                          color: scheme.outlineVariant,
                          width: AppSpacing.borderWidth,
                        ),
                ),
                alignment: Alignment.center,
                child: Text(
                  AppDateUtils.weekdayShort(weekday),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isSelected ? scheme.onPrimary : scheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              AppSizedBox.h4,
              _buildIndicatorRow(scheme, sc, isToday, isRest),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicatorRow(
    ColorScheme scheme,
    SizeConfig sc,
    bool isToday,
    bool isRest,
  ) {
    final dotSize = sc.setWidth(AppSpacing.xs + AppSpacing.xxs);
    return SizedBox(
      height: sc.setHeight(AppSpacing.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isToday)
            Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          if (isToday && isRest) AppSizedBox.w4,
          if (isRest)
            Icon(
              Icons.bedtime_outlined,
              size: sc.setWidth(AppSpacing.md),
              color: scheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}
