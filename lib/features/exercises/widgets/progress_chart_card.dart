import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Progress chart card delegating to [AppLineChartCard].
class ProgressChartCard extends StatelessWidget {
  const ProgressChartCard({
    super.key,
    required this.points,
    required this.selectedMetric,
    required this.selectedRange,
    required this.availableMetrics,
    required this.onMetricChanged,
    required this.onRangeChanged,
  });

  final List<ProgressPoint> points;
  final ProgressMetric selectedMetric;
  final ProgressRange selectedRange;
  final List<ProgressMetric> availableMetrics;
  final ValueChanged<ProgressMetric> onMetricChanged;
  final ValueChanged<ProgressRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sc = SizeConfig.instance;
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].value),
    ];
    final xLabels = [
      for (final p in points)
        AppDateUtils.formatShortDate(p.date).split(',').last.trim(),
    ];
    final prIndices = {
      for (var i = 0; i < points.length; i++)
        if (points[i].isPr) i,
    };
    final tooltips = [for (final p in points) p.tooltipLabel];

    return AppLineChartCard(
      title: l10n.exercisesProgress,
      spots: spots,
      xLabels: xLabels,
      prIndices: prIndices,
      tooltips: tooltips,
      emptyTitle: l10n.exercisesNeedTwoPoints,
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: sc.setWidth(AppSpacing.sm),
            runSpacing: sc.setHeight(AppSpacing.sm),
            children: [
              for (final metric in availableMetrics)
                AppChip(
                  label: metric.label,
                  isSelected: metric == selectedMetric,
                  onTap: () => onMetricChanged(metric),
                ),
            ],
          ),
          AppSizedBox.h8,
          Wrap(
            spacing: sc.setWidth(AppSpacing.sm),
            runSpacing: sc.setHeight(AppSpacing.sm),
            children: [
              for (final range in ProgressRange.values)
                AppChip(
                  label: range.label,
                  isSelected: range == selectedRange,
                  onTap: () => onRangeChanged(range),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
