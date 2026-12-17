import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';

/// Trend chart card built on the shared [AppLineChartCard] widget.
class HealthChartCard extends StatelessWidget {
  const HealthChartCard({
    super.key,
    required this.title,
    required this.spots,
    required this.xLabels,
    required this.tooltips,
    required this.emptyTitle,
    this.headerTrailing,
  });

  final String title;
  final List<FlSpot> spots;
  final List<String> xLabels;
  final List<String> tooltips;
  final String emptyTitle;
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    return AppLineChartCard(
      title: title,
      headerTrailing: headerTrailing,
      spots: spots,
      xLabels: xLabels,
      tooltips: tooltips,
      emptyTitle: emptyTitle,
    );
  }
}
