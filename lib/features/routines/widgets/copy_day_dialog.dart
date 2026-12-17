import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';

/// Dialog listing the other 6 days as checkboxes (uses ValueNotifier, no setState).
class CopyDayDialog extends StatefulWidget {
  const CopyDayDialog({
    super.key,
    required this.sourceWeekday,
    required this.allDays,
    required this.dayExerciseCounts,
  });

  final int sourceWeekday;
  final List<RoutineDay> allDays;
  final Map<String, int> dayExerciseCounts;

  static Future<List<int>?> show(
    BuildContext context, {
    required int sourceWeekday,
    required List<RoutineDay> allDays,
    required Map<String, int> dayExerciseCounts,
  }) {
    return showDialog<List<int>>(
      context: context,
      builder: (_) => CopyDayDialog(
        sourceWeekday: sourceWeekday,
        allDays: allDays,
        dayExerciseCounts: dayExerciseCounts,
      ),
    );
  }

  @override
  State<CopyDayDialog> createState() => _CopyDayDialogState();
}

class _CopyDayDialogState extends State<CopyDayDialog> {
  final ValueNotifier<Set<int>> _selected = ValueNotifier<Set<int>>({});

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sourceName = AppDateUtils.weekdayName(widget.sourceWeekday);
    final otherDays = widget.allDays
        .where((d) => d.dayOfWeek != widget.sourceWeekday)
        .toList();

    return ValueListenableBuilder<Set<int>>(
      valueListenable: _selected,
      builder: (context, selected, _) {
        return AlertDialog(
          title: Text('Copy $sourceName to…'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: otherDays.length,
              itemBuilder: (_, index) {
                final day = otherDays[index];
                final weekdayName = AppDateUtils.weekdayName(day.dayOfWeek);
                final count = widget.dayExerciseCounts[day.id] ?? 0;
                final checked = selected.contains(day.dayOfWeek);

                return CheckboxListTile(
                  value: checked,
                  activeColor: scheme.primary,
                  checkColor: scheme.onPrimary,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    weekdayName,
                    style: AppTextStyles.body(scheme.onSurface),
                  ),
                  subtitle: count > 0
                      ? Text(
                          '(replaces $count ${count == 1 ? 'exercise' : 'exercises'})',
                          style: AppTextStyles.numberSmall(
                            scheme.onSurfaceVariant,
                          ),
                        )
                      : null,
                  onChanged: (val) {
                    final next = Set<int>.from(selected);
                    if (val ?? false) {
                      next.add(day.dayOfWeek);
                    } else {
                      next.remove(day.dayOfWeek);
                    }
                    _selected.value = next;
                  },
                );
              },
            ),
          ),
          actions: [
            AppButtonText(
              label: 'Cancel',
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButtonPrimary(
              label: 'Copy',
              expand: false,
              onPressed: selected.isEmpty
                  ? null
                  : () {
                      final sorted = selected.toList()..sort();
                      Navigator.of(context).pop(sorted);
                    },
            ),
          ],
        );
      },
    );
  }
}
