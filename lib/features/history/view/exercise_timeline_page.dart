import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/history/bloc/exercise_timeline_cubit.dart';
import 'package:ultimateworkouttracker/features/history/view/day_detail_page.dart';
import 'package:ultimateworkouttracker/features/history/widgets/timeline_chart_card.dart';
import 'package:ultimateworkouttracker/features/history/widgets/timeline_session_tile.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class ExerciseTimelinePage extends StatelessWidget {
  const ExerciseTimelinePage({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExerciseTimelineCubit>(
      create: (_) => getIt<ExerciseTimelineCubit>()..load(exerciseId),
      child: const _ExerciseTimelineView(),
    );
  }
}

class _ExerciseTimelineView extends StatelessWidget {
  const _ExerciseTimelineView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ExerciseTimelineCubit, ExerciseTimelineState>(
      builder: (context, state) {
        final loaded = state is ExerciseTimelineLoaded ? state : null;
        return Scaffold(
          appBar: AppBar(
            title: Text(loaded?.exercise.name ?? 'Exercise timeline'),
          ),
          body: AppStateSwitcher(
            child: switch (state) {
              ExerciseTimelineLoading() => const KeyedSubtree(
                key: ValueKey('timeline_loading'),
                child: AppScreenSkeleton(layout: AppSkeletonLayout.detail),
              ),
              ExerciseTimelineError(:final message) => KeyedSubtree(
                key: const ValueKey('timeline_error'),
                child: AppEmptyState(
                  icon: Icons.error_outline,
                  title: 'Exercise not found',
                  subtitle: message,
                ),
              ),
              ExerciseTimelineLoaded() => KeyedSubtree(
                key: const ValueKey('timeline_loaded'),
                child: _buildLoaded(context, state, l10n),
              ),
            },
          ),
        );
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    ExerciseTimelineLoaded state,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    final cubit = context.read<ExerciseTimelineCubit>();

    final horizontal = sc.setWidth(AppSpacing.pageMargin);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        horizontal,
        sc.setHeight(AppSpacing.pageMargin),
        horizontal,
        sc.setHeight(AppSpacing.xxl) + bottomInset,
      ),
      children: [
        TimelineChartCard(
          points: state.points,
          availableMetrics: state.availableMetrics,
          selectedMetric: state.metric,
          selectedRange: state.range,
          onMetricChanged: cubit.changeMetric,
          onRangeChanged: cubit.changeRange,
        ),
        AppSizedBox.h16,
        _buildSessionsCard(context, state, sc, l10n),
      ],
    );
  }

  Widget _buildSessionsCard(
    BuildContext context,
    ExerciseTimelineLoaded state,
    SizeConfig sc,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.lg),
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.sm),
            ),
            child: Text(
              l10n.historySessionsTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (state.sessions.isEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                sc.setWidth(AppSpacing.lg),
                sc.setHeight(AppSpacing.sm),
                sc.setWidth(AppSpacing.lg),
                sc.setHeight(AppSpacing.lg),
              ),
              child: Text(
                'No sessions logged yet.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (var i = 0; i < state.sessions.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              TimelineSessionTile(
                session: state.sessions[i],
                onTap: () => Navigator.of(context).push(
                  AppPageRoute<bool>(
                    builder: (_) =>
                        DayDetailPage(sessionId: state.sessions[i].sessionId),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }
}
