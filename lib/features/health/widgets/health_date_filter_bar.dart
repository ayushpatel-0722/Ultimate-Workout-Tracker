import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';

/// Date filter chip strip + resolved window display.
class HealthDateFilterBar extends StatelessWidget {
  const HealthDateFilterBar({
    super.key,
    required this.selectedPreset,
    required this.dateRange,
    required this.onSelectPreset,
    required this.onPickCustomRange,
  });

  final HealthDateFilterPreset selectedPreset;
  final HealthDateRange? dateRange;
  final ValueChanged<HealthDateFilterPreset> onSelectPreset;
  final VoidCallback onPickCustomRange;

  static final DateFormat _shortDate = DateFormat('d MMM');

  String _rangeSubtitle() {
    final range = dateRange;
    if (range == null) return '';
    final sameDay =
        range.start.year == range.end.year &&
        range.start.month == range.end.month &&
        range.start.day == range.end.day;
    if (sameDay) {
      return DateFormat('EEE, d MMM yyyy').format(range.start);
    }
    return '${_shortDate.format(range.start)} – ${_shortDate.format(range.end)} (${range.dayCount} days)';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < HealthDateFilterPreset.values.length; i++) ...[
                if (i > 0) AppSizedBox.w8,
                AppChip(
                  label: HealthDateFilterPreset.values[i].label,
                  isSelected:
                      HealthDateFilterPreset.values[i] == selectedPreset,
                  onTap: () {
                    final preset = HealthDateFilterPreset.values[i];
                    if (preset == HealthDateFilterPreset.custom) {
                      onPickCustomRange();
                    } else {
                      onSelectPreset(preset);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
        if (dateRange != null) ...[
          AppSizedBox.h8,
          Text(
            _rangeSubtitle(),
            style: AppTextStyles.numberSmall(scheme.onSurfaceVariant)
                .copyWith(fontSize: sc.setSp(12)),
          ),
        ],
      ],
    );
  }
}
