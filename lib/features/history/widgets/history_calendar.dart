import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

/// Month calendar card (#151922, radius 16px) using `table_calendar`.
/// Green #22C55E dot on workout days, 1px amber ring on today,
/// amber filled circle on selected day, future days dimmed, no future months.
class HistoryCalendar extends StatelessWidget {
  const HistoryCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.workoutDates,
    required this.onMonthChanged,
    required this.onDaySelected,
    this.startingDayOfWeek = StartingDayOfWeek.monday,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final Set<DateTime> workoutDates;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;
  final StartingDayOfWeek startingDayOfWeek;

  static final DateFormat _monthFormat = DateFormat('MMMM yyyy');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentMonth = DateTime(now.year, now.month, 1);
    final canGoForward =
        focusedMonth.year < currentMonth.year ||
        (focusedMonth.year == currentMonth.year &&
            focusedMonth.month < currentMonth.month);

    return Container(
      padding: const EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppDimens.borderWidth,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => onMonthChanged(
                  DateTime(focusedMonth.year, focusedMonth.month - 1, 1),
                ),
                icon: const Icon(Icons.chevron_left_outlined),
              ),
              Text(
                _monthFormat.format(focusedMonth),
                style: AppTextStyles.title(scheme.onSurface),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: canGoForward
                    ? () => onMonthChanged(
                        DateTime(focusedMonth.year, focusedMonth.month + 1, 1),
                      )
                    : null,
                icon: Icon(
                  Icons.chevron_right_outlined,
                  color: canGoForward
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
          TableCalendar<void>(
            firstDay: DateTime(2020, 1, 1),
            lastDay: today,
            focusedDay: focusedMonth.isAfter(today) ? today : focusedMonth,
            startingDayOfWeek: startingDayOfWeek,
            headerVisible: false,
            availableGestures: AvailableGestures.horizontalSwipe,
            selectedDayPredicate: (day) => isSameDay(day, selectedDate),
            enabledDayPredicate: (day) =>
                !DateTime(day.year, day.month, day.day).isAfter(today),
            onDaySelected: (selected, _) => onDaySelected(selected),
            onPageChanged: (focused) =>
                onMonthChanged(DateTime(focused.year, focused.month, 1)),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: AppTextStyles.label(scheme.onSurfaceVariant),
              weekendStyle: AppTextStyles.label(scheme.onSurfaceVariant),
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) => _DayCell(
                day: day,
                hasWorkout: workoutDates.contains(
                  DateTime(day.year, day.month, day.day),
                ),
                isToday: false,
                isSelected: false,
                isDimmed: false,
                successColor: appColors.success,
              ),
              todayBuilder: (context, day, focusedDay) => _DayCell(
                day: day,
                hasWorkout: workoutDates.contains(
                  DateTime(day.year, day.month, day.day),
                ),
                isToday: true,
                isSelected: false,
                isDimmed: false,
                successColor: appColors.success,
              ),
              selectedBuilder: (context, day, focusedDay) => _DayCell(
                day: day,
                hasWorkout: workoutDates.contains(
                  DateTime(day.year, day.month, day.day),
                ),
                isToday: isSameDay(day, today),
                isSelected: true,
                isDimmed: false,
                successColor: appColors.success,
              ),
              disabledBuilder: (context, day, focusedDay) => _DayCell(
                day: day,
                hasWorkout: false,
                isToday: false,
                isSelected: false,
                isDimmed: true,
                successColor: appColors.success,
              ),
              outsideBuilder: (context, day, focusedDay) =>
                  const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.hasWorkout,
    required this.isToday,
    required this.isSelected,
    required this.isDimmed,
    required this.successColor,
  });

  final DateTime day;
  final bool hasWorkout;
  final bool isToday;
  final bool isSelected;
  final bool isDimmed;
  final Color successColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = isSelected
        ? scheme.onPrimary
        : isDimmed
        ? scheme.onSurfaceVariant.withValues(alpha: 0.35)
        : scheme.onSurface;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? scheme.primary : Colors.transparent,
              border: !isSelected && isToday
                  ? Border.all(color: scheme.primary, width: 1)
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '${day.day}',
              style: AppTextStyles.numberSmall(textColor).copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 5,
            child: hasWorkout
                ? Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isSelected ? scheme.onPrimary : successColor,
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
