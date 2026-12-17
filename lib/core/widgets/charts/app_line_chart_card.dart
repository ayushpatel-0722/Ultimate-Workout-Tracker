import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';
import 'package:ultimateworkouttracker/core/widgets/cards/app_card.dart';

/// Shared `fl_chart` LineChart card with header, controls, empty state, and tooltips.
///
/// Example:
/// ```dart
/// AppLineChartCard(title: 'Trend', spots: [...], xLabels: [...], emptyTitle: '...')
/// ```
class AppLineChartCard extends StatelessWidget {
  const AppLineChartCard({
    super.key,
    required this.title,
    this.headerTrailing,
    this.controls,
    required this.spots,
    required this.xLabels,
    this.prIndices = const {},
    this.tooltips,
    required this.emptyTitle,
    this.emptySubtitle,
  });

  final String title;
  final Widget? headerTrailing;
  final Widget? controls;
  final List<FlSpot> spots;
  final List<String> xLabels;
  final Set<int> prIndices;
  final List<String>? tooltips;
  final String emptyTitle;
  final String? emptySubtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.title(scheme.onSurface),
                ),
              ),
              if (headerTrailing != null) headerTrailing!,
            ],
          ),
          if (controls != null) ...[AppSizedBox.h12, controls!],
          AppSizedBox.h16,
          if (spots.length < 2)
            SizedBox(
              height: sc.setHeight(150),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      emptyTitle,
                      style: AppTextStyles.body(scheme.onSurface),
                    ),
                    if (emptySubtitle != null) ...[
                      AppSizedBox.h4,
                      Text(
                        emptySubtitle!,
                        style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: sc.setHeight(180),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: scheme.outlineVariant,
                      strokeWidth: AppSpacing.borderWidth,
                    ),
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
                        reservedSize: sc.setWidth(42),
                        getTitlesWidget: (v, _) => Text(
                          v.toStringAsFixed(0),
                          style: AppTextStyles.numberSmall(
                            scheme.onSurfaceVariant,
                          ).copyWith(fontSize: sc.setSp(11)),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: (spots.length / 3).ceilToDouble(),
                        getTitlesWidget: (v, _) {
                          final idx = v.toInt();
                          if (idx < 0 || idx >= xLabels.length) {
                            return const SizedBox.shrink();
                          }
                          final isLast = idx == xLabels.length - 1;
                          return Padding(
                            padding: EdgeInsets.only(top: sc.setHeight(6)),
                            child: Text(
                              xLabels[idx],
                              style: AppTextStyles.numberSmall(
                                isLast
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ).copyWith(fontSize: sc.setSp(11)),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => scheme.surfaceContainerHigh,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final idx = spot.x.toInt();
                          final label =
                              (tooltips != null &&
                                  idx >= 0 &&
                                  idx < tooltips!.length)
                              ? tooltips![idx]
                              : spot.y.toStringAsFixed(1);
                          return LineTooltipItem(
                            label,
                            AppTextStyles.numberSmall(scheme.onSurface),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: false,
                      color: scheme.primary,
                      barWidth: 2.5,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (_, _, _, index) {
                          final isPr = prIndices.contains(index);
                          return FlDotCirclePainter(
                            radius: isPr ? 5 : 3.5,
                            color: isPr ? scheme.primary : scheme.onPrimary,
                            strokeWidth: 2,
                            strokeColor: scheme.primary,
                          );
                        },
                      ),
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
