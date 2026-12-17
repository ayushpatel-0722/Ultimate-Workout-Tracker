import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/responsive/breakpoints.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_bloc.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_event.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_state.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';

/// Compact "Today's Health Activity" card displayed on the Home screen.
///
/// Consumes the shared [HealthBloc] state without performing direct plugin
/// calls, handles disconnected / missing permission / loading / empty / error
/// states cleanly, and opens [AppRoutes.health] on tap.
class TodayHealthWidget extends StatelessWidget {
  const TodayHealthWidget({super.key});

  static final NumberFormat _intFmt = NumberFormat('#,##0');
  static final DateFormat _dateFmt = DateFormat('EEE, d MMM');
  static final DateFormat _timeFmt = DateFormat('h:mm a');

  void _openHealthService(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.health);
  }

  @override
  Widget build(BuildContext context) {
    HealthBloc? healthBloc;
    try {
      healthBloc = context.read<HealthBloc>();
    } catch (_) {
      healthBloc = null;
    }
    if (healthBloc == null) return const SizedBox.shrink();

    final settings = context.select<SettingsCubit?, AppSettings>(
      (c) => c?.state ?? const AppSettings(),
    );

    return BlocBuilder<HealthBloc, HealthState>(
      builder: (context, state) {
        final (String phaseKey, Widget card) = switch (state) {
          _ when state.phase == HealthSyncPhase.platformUnavailable => (
            'unavailable',
            _buildUnavailableCard(context, state),
          ),
          _
              when state.todayPermissionDenied ||
                  state.phase == HealthSyncPhase.permissionDenied =>
            ('denied', _buildPermissionMissingCard(context)),
          _ when !state.isConnected => (
            'disconnected',
            _buildDisconnectedCard(context, state),
          ),
          _ when state.isSyncingToday && state.todaySummary == null => (
            'loading',
            _buildLoadingCard(context, state),
          ),
          _
              when state.todayErrorMessage != null &&
                  state.todaySummary == null =>
            ('error', _buildErrorCard(context, state, healthBloc!)),
          _
              when state.todaySummary == null ||
                  !state.todaySummary!.hasAnyRecordedMetric =>
            ('empty', _buildEmptyCard(context, state, healthBloc!)),
          _ => (
            'loaded',
            _buildMetricsCard(
              context,
              state: state,
              summary: state.todaySummary!,
              settings: settings,
              bloc: healthBloc!,
            ),
          ),
        };

        return AppStateSwitcher(
          child: KeyedSubtree(key: ValueKey('today_health_$phaseKey'), child: card),
        );
      },
    );
  }

  Widget _buildCardHeader(
    BuildContext context, {
    required HealthState state,
    VoidCallback? onRefresh,
    bool showDetails = true,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final syncTime = state.todaySummary?.syncedAt ?? state.lastSyncedAt;

    return Row(
      children: [
        Container(
          width: sc.setWidth(32),
          height: sc.setWidth(32),
          decoration: BoxDecoration(
            color: state.isConnected
                ? appColors.successContainer.withValues(alpha: 0.45)
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(sc.radius(10)),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.monitor_heart_outlined,
            size: sc.setWidth(18),
            color: state.isConnected ? appColors.success : scheme.primary,
          ),
        ),
        AppSizedBox.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Today's Health Activity",
                style: AppTextStyles.title(scheme.onSurface),
              ),
              Text(
                syncTime != null && state.isConnected
                    ? '${_dateFmt.format(DateTime.now())} · Synced ${_timeFmt.format(syncTime)}'
                    : '${_dateFmt.format(DateTime.now())} · ${state.platform.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.smallBody(scheme.onSurfaceVariant)
                    .copyWith(fontSize: sc.setSp(12)),
              ),
            ],
          ),
        ),
        if (onRefresh != null)
          IconButton(
            tooltip: 'Refresh health activity',
            onPressed: state.isSyncingToday ? null : onRefresh,
            icon: state.isSyncingToday
                ? SizedBox(
                    width: sc.setWidth(16),
                    height: sc.setWidth(16),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.primary,
                    ),
                  )
                : Icon(
                    Icons.refresh_outlined,
                    size: sc.setWidth(20),
                    color: scheme.onSurfaceVariant,
                  ),
          ),
        if (showDetails)
          AppChip(
            label: 'Details',
            isOutlined: true,
            onTap: () => _openHealthService(context),
          ),
      ],
    );
  }

  Widget _buildDisconnectedCard(BuildContext context, HealthState state) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(context, state: state, showDetails: false),
          AppSizedBox.h12,
          Text(
            'Connect Your Health',
            style: AppTextStyles.body(scheme.onSurface)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          AppSizedBox.h4,
          Text(
            "Connect your mobile health platform to view today's activity.",
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
          AppSizedBox.h12,
          AppButtonPrimary(
            label: 'Connect Health',
            icon: Icons.link_outlined,
            onPressed: () => _openHealthService(context),
          ),
        ],
      ),
    );
  }

  Widget _buildUnavailableCard(BuildContext context, HealthState state) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(context, state: state, showDetails: false),
          AppSizedBox.h8,
          Text(
            'Health tracking is unavailable on this device.',
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionMissingCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Today's Health Activity",
            style: AppTextStyles.title(scheme.onSurface),
          ),
          AppSizedBox.h4,
          Text(
            'Health permissions are required to display your activity.',
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
          AppSizedBox.h12,
          AppButtonOutlined(
            label: 'Manage Permissions',
            icon: Icons.tune_outlined,
            usePrimaryColor: true,
            expand: true,
            onPressed: () => _openHealthService(context),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard(BuildContext context, HealthState state) {
    final sc = SizeConfig.instance;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(context, state: state),
          AppSizedBox.h12,
          AppShimmer(
            child: Row(
              children: [
                Expanded(child: AppSkeletonBox(height: sc.setHeight(72))),
                AppSizedBox.w8,
                Expanded(child: AppSkeletonBox(height: sc.setHeight(72))),
              ],
            ),
          ),
          AppSizedBox.h8,
          Text(
            "Syncing today's health data...",
            style: AppTextStyles.smallBody(
              Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(
    BuildContext context,
    HealthState state,
    HealthBloc bloc,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(
            context,
            state: state,
            onRefresh: () =>
                bloc.add(const LoadTodayHealth(forceRefresh: true)),
          ),
          AppSizedBox.h8,
          Text(
            state.todayErrorMessage ??
                "Could not load today's health metrics.",
            style: AppTextStyles.smallBody(scheme.error),
          ),
          AppSizedBox.h12,
          AppButtonOutlined(
            label: 'Retry',
            icon: Icons.refresh_outlined,
            expand: true,
            onPressed: () =>
                bloc.add(const LoadTodayHealth(forceRefresh: true)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(
    BuildContext context,
    HealthState state,
    HealthBloc bloc,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: () => _openHealthService(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            context,
            state: state,
            onRefresh: () =>
                bloc.add(const LoadTodayHealth(forceRefresh: true)),
          ),
          AppSizedBox.h12,
          Text(
            'No health activity recorded yet.',
            style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsCard(
    BuildContext context, {
    required HealthState state,
    required TodayHealthSummary summary,
    required AppSettings settings,
    required HealthBloc bloc,
  }) {
    final sc = SizeConfig.instance;
    final tiles = _buildTiles(context, summary, settings);
    final columns = Breakpoints.isCompact(context) ? 2 : 3;

    return AppCard(
      onTap: () => _openHealthService(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(
            context,
            state: state,
            onRefresh: () =>
                bloc.add(const LoadTodayHealth(forceRefresh: true)),
          ),
          AppSizedBox.h12,
          _ResponsiveMetricGrid(columns: columns, children: tiles),
          if (_hasExtras(summary)) ...[
            AppSizedBox.h12,
            Wrap(
              spacing: sc.setWidth(AppSpacing.sm),
              runSpacing: sc.setHeight(AppSpacing.xs),
              children: [
                if (summary.latestWeightKg != null)
                  AppChip(
                    label:
                        'Weight ${UnitConverter.formatWeight(summary.latestWeightKg!, settings.weightUnit)}',
                    useSecondaryContainer: true,
                  ),
                if (summary.latestSpo2Pct != null)
                  AppChip(
                    label:
                        'SpO2 ${summary.latestSpo2Pct!.toStringAsFixed(0)}%',
                    isOutlined: true,
                  ),
                if (summary.cyclingDistanceMeters != null &&
                    summary.cyclingDistanceMeters! > 0)
                  AppChip(
                    label:
                        'Cycling ${_fmtDistance(summary.cyclingDistanceMeters!, settings.distanceUnit)}',
                    isOutlined: true,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  bool _hasExtras(TodayHealthSummary s) =>
      s.latestWeightKg != null ||
      s.latestSpo2Pct != null ||
      (s.cyclingDistanceMeters ?? 0) > 0;

  List<Widget> _buildTiles(
    BuildContext context,
    TodayHealthSummary summary,
    AppSettings settings,
  ) {
    final tiles = <Widget>[];

    // Row 1: Steps & Distance
    if (summary.steps != null) {
      final pct = ((summary.stepProgress ?? 0) * 100).round();
      tiles.add(
        _MetricBox(
          icon: Icons.directions_walk_outlined,
          label: 'Steps',
          value: _intFmt.format(summary.steps),
          subtitle: '/ ${_intFmt.format(summary.stepGoal)} ($pct%)',
          progress: summary.stepProgress,
        ),
      );
    }

    if (summary.totalDistanceMeters != null) {
      final splitParts = <String>[
        if (summary.walkingDistanceMeters != null)
          'Walk ${_fmtDistance(summary.walkingDistanceMeters!, settings.distanceUnit)}',
        if (summary.runningDistanceMeters != null)
          'Run ${_fmtDistance(summary.runningDistanceMeters!, settings.distanceUnit)}',
      ];
      tiles.add(
        _MetricBox(
          icon: Icons.route_outlined,
          label: 'Distance',
          value: _fmtDistance(
            summary.totalDistanceMeters!,
            settings.distanceUnit,
          ),
          subtitle: splitParts.isEmpty ? null : splitParts.join(' · '),
        ),
      );
    }

    // Row 2: Active Calories & Exercise Duration
    if (summary.activeCaloriesKcal != null) {
      final pct = ((summary.calorieProgress ?? 0) * 100).round();
      final totalNote = summary.totalCaloriesKcal != null
          ? 'Total ${_intFmt.format(summary.totalCaloriesKcal!.round())} kcal'
          : 'Goal ${summary.calorieGoalKcal} kcal ($pct%)';
      tiles.add(
        _MetricBox(
          icon: Icons.local_fire_department_outlined,
          label: 'Active Calories',
          value: '${_intFmt.format(summary.activeCaloriesKcal!.round())} kcal',
          subtitle: totalNote,
          progress: summary.calorieProgress,
        ),
      );
    }

    if (summary.exerciseDurationMinutes != null) {
      tiles.add(
        _MetricBox(
          icon: Icons.fitness_center_outlined,
          label: 'Exercise',
          value: '${summary.exerciseDurationMinutes} min',
          subtitle: summary.exerciseCount > 0
              ? '${summary.exerciseCount} ${summary.exerciseCount == 1 ? 'session' : 'sessions'}'
              : 'Today',
        ),
      );
    }

    // Row 3: Heart Rate & Sleep (only when valid readings exist)
    if (summary.latestHeartRate != null) {
      final hr = summary.latestHeartRate!;
      tiles.add(
        _MetricBox(
          icon: Icons.favorite_outline,
          label: 'Heart Rate',
          value: '${hr.bpm.round()} BPM',
          subtitle: 'at ${_timeFmt.format(hr.timestamp)}',
        ),
      );
    }

    if (summary.lastNightSleep != null) {
      final s = summary.lastNightSleep!;
      final pct = ((summary.sleepProgress ?? 0) * 100).round();
      tiles.add(
        _MetricBox(
          icon: Icons.bedtime_outlined,
          label: 'Sleep',
          value: _fmtDuration(s.durationMinutes),
          subtitle: 'Goal ${_fmtDuration(summary.sleepGoalMinutes)} ($pct%)',
          progress: summary.sleepProgress,
        ),
      );
    }

    return tiles;
  }

  String _fmtDistance(double meters, DistanceUnit unit) {
    final km = meters / 1000.0;
    if (unit == DistanceUnit.mi) {
      return '${(km * 0.621371).toStringAsFixed(2)} mi';
    }
    return '${km.toStringAsFixed(2)} km';
  }

  String _fmtDuration(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}

class _ResponsiveMetricGrid extends StatelessWidget {
  const _ResponsiveMetricGrid({
    required this.columns,
    required this.children,
  });

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final slice = children.sublist(
        i,
        (i + columns) > children.length ? children.length : (i + columns),
      );
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < columns; j++) ...[
                if (j > 0) AppSizedBox.w8,
                if (j < slice.length)
                  Expanded(
                    child: AppStaggeredReveal(
                      index: i + j,
                      child: slice[j],
                    ),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ],
          ),
        ),
      );
      if (i + columns < children.length) {
        rows.add(AppSizedBox.h8);
      }
    }
    return Column(children: rows);
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    this.progress,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return Container(
      padding: EdgeInsets.all(sc.setWidth(AppSpacing.md)),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: sc.setWidth(15), color: scheme.primary),
              AppSizedBox.w4,
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          AppSizedBox.h4,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: AppTextStyles.timerLarge(scheme.onSurface)
                  .copyWith(fontSize: sc.setSp(18)),
            ),
          ),
          if (subtitle != null) ...[
            AppSizedBox.h2,
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.numberSmall(scheme.onSurfaceVariant)
                  .copyWith(fontSize: sc.setSp(11)),
            ),
          ],
          if (progress != null) ...[
            AppSizedBox.h8,
            AppProgressBar(value: progress!, height: 4),
          ],
        ],
      ),
    );
  }
}
