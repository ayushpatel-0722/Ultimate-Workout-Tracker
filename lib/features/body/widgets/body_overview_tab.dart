import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_bloc.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_event.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_state.dart';
import 'package:ultimateworkouttracker/features/body/widgets/body_trend_chart.dart';
import 'package:ultimateworkouttracker/features/body/widgets/latest_summary_card.dart';
import 'package:ultimateworkouttracker/features/body/widgets/left_right_panel.dart';
import 'package:ultimateworkouttracker/features/body/widgets/ratio_tiles.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Overview tab inside [BodyScreen].
class BodyOverviewTab extends StatelessWidget {
  const BodyOverviewTab({
    super.key,
    required this.state,
    required this.settings,
  });

  final BodyLoaded state;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final bloc = context.read<BodyBloc>();
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        sc.setWidth(AppSpacing.pageMargin),
        sc.setHeight(AppSpacing.sm),
        sc.setWidth(AppSpacing.pageMargin),
        sc.setHeight(AppSpacing.fabClearance),
      ),
      children: [
        AppStaggeredReveal(
          index: 0,
          child: LatestSummaryCard(
            latest: state.latest,
            previous: state.previous,
            fallbackHeightCm: state.fallbackHeightCm,
            settings: settings,
          ),
        ),
        if (state.leftRightRows.isNotEmpty) ...[
          AppSizedBox.h12,
          AppStaggeredReveal(
            index: 1,
            child: LeftRightPanel(
              rows: state.leftRightRows,
              weightUnit: settings.weightUnit,
              heightUnit: settings.heightUnit,
            ),
          ),
        ],
        AppSizedBox.h12,
        AppStaggeredReveal(
          index: 2,
          child: BodyTrendChart(
            selectedMetric: state.chartMetric,
            availableMetrics: state.availableChartMetrics,
            selectedRange: state.chartRange,
            series: state.series,
            onMetricChanged: (m) => bloc.add(ChangeChartMetric(m)),
            onRangeChanged: (r) => bloc.add(ChangeChartRange(r)),
          ),
        ),
        if (!state.ratios.isEmpty) ...[
          AppSizedBox.h12,
          AppStaggeredReveal(
            index: 3,
            child: RatioTiles(
              ratios: state.ratios,
              weightUnit: settings.weightUnit,
            ),
          ),
        ],
        AppSizedBox.h16,
        Center(
          child: Text(
            l10n.bodyFootnote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
