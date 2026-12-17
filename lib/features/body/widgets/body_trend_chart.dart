import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';

class BodyTrendChart extends StatelessWidget {
  const BodyTrendChart({
    super.key,
    required this.selectedMetric,
    required this.availableMetrics,
    required this.selectedRange,
    required this.series,
    required this.onMetricChanged,
    required this.onRangeChanged,
  });

  final BodyMetric selectedMetric;
  final List<BodyMetric> availableMetrics;
  final ProgressRange selectedRange;
  final List<({DateTime date, double value})> series;
  final ValueChanged<BodyMetric> onMetricChanged;
  final ValueChanged<ProgressRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppDimens.space16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppDimens.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Trend', style: AppTextStyles.title(scheme.onSurface)),
              const Spacer(),
              DropdownButton<BodyMetric>(
                value: availableMetrics.contains(selectedMetric)
                    ? selectedMetric
                    : (availableMetrics.isNotEmpty
                          ? availableMetrics.first
                          : BodyMetric.weight),
                underline: const SizedBox.shrink(),
                dropdownColor: scheme.surfaceContainerHigh,
                style: AppTextStyles.smallBody(scheme.primary),
                items: [
                  for (final m in availableMetrics)
                    DropdownMenuItem(value: m, child: Text(m.label)),
                ],
                onChanged: (m) {
                  if (m != null) onMetricChanged(m);
                },
              ),
            ],
          ),
          const SizedBox(height: AppDimens.space8),
          Wrap(
            spacing: AppDimens.space8,
            runSpacing: AppDimens.space8,
            children: [
              for (final r in ProgressRange.values)
                Material(
                  color: r == selectedRange
                      ? scheme.primary
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    onTap: () => onRangeChanged(r),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.space12,
                        vertical: 6,
                      ),
                      child: Text(
                        r.label,
                        style: AppTextStyles.label(
                          r == selectedRange
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimens.space16),
          if (series.length < 2)
            SizedBox(
              height: 150,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'No data for this value yet',
                      style: AppTextStyles.body(scheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add another entry to see a trend',
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: scheme.outlineVariant, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        getTitlesWidget: (v, _) => Text(
                          v.toStringAsFixed(1),
                          style: AppTextStyles.numberSmall(
                            scheme.onSurfaceVariant,
                          ).copyWith(fontSize: 11),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: (series.length / 3).ceilToDouble(),
                        getTitlesWidget: (v, _) {
                          final idx = v.toInt();
                          if (idx < 0 || idx >= series.length) {
                            return const SizedBox.shrink();
                          }
                          final isLast = idx == series.length - 1;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              AppDateUtils.formatShortDate(series[idx].date)
                                  .split(',')
                                  .last
                                  .trim(),
                              style: AppTextStyles.numberSmall(
                                isLast
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ).copyWith(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < series.length; i++)
                          FlSpot(i.toDouble(), series[i].value),
                      ],
                      isCurved: false,
                      color: scheme.primary,
                      barWidth: 2.5,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
