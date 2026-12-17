import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_bloc.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_event.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_state.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/widgets/health_activity_section.dart';
import 'package:ultimateworkouttracker/features/health/widgets/health_body_vitals_sections.dart';
import 'package:ultimateworkouttracker/features/health/widgets/health_connection_card.dart';
import 'package:ultimateworkouttracker/features/health/widgets/health_date_filter_bar.dart';
import 'package:ultimateworkouttracker/features/health/widgets/health_heart_sleep_sections.dart';
import 'package:ultimateworkouttracker/features/health/widgets/health_permission_picker.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';

/// Entry page for Health Connect (Android) & Apple HealthKit (iOS)
/// connection, permission management, and the live Health Dashboard.
class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    HealthBloc? shared;
    try {
      shared = context.read<HealthBloc>();
    } catch (_) {
      shared = null;
    }

    if (shared != null) {
      return const _HealthView(ensureInitialized: true);
    }

    return BlocProvider<HealthBloc>(
      create: (_) => getIt<HealthBloc>()..add(const InitializeHealth()),
      child: const _HealthView(ensureInitialized: false),
    );
  }
}

class _HealthView extends StatefulWidget {
  const _HealthView({required this.ensureInitialized});

  final bool ensureInitialized;

  @override
  State<_HealthView> createState() => _HealthViewState();
}

class _HealthViewState extends State<_HealthView> with WidgetsBindingObserver {
  bool _showPermissionSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.ensureInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final bloc = context.read<HealthBloc>();
        if (bloc.state.phase == HealthSyncPhase.initial ||
            bloc.state.snapshot == null) {
          bloc.add(const InitializeHealth());
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<HealthBloc>().add(const RefreshHealthOnResume());
    }
  }

  Future<void> _pickCustomDateRange(BuildContext context) async {
    final now = DateTime.now();
    final initial = context.read<HealthBloc>().state.dateRange;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      initialDateRange: initial != null
          ? DateTimeRange(start: initial.start, end: initial.end)
          : DateTimeRange(
              start: now.subtract(const Duration(days: 6)),
              end: now,
            ),
    );
    if (picked != null && context.mounted) {
      context.read<HealthBloc>().add(
        SelectDateFilter(HealthDateFilterPreset.custom, customRange: picked),
      );
    }
  }

  Future<void> _confirmDisconnect(
    BuildContext context,
    NativeHealthPlatform platform,
  ) async {
    final ok = await AppConfirmDialog.show(
      context,
      title: 'Disconnect ${platform.label}?',
      message:
          'Gym Tracker will stop reading health metrics. Your existing data in ${platform.label} will not be modified or deleted.',
      confirmLabel: 'Disconnect',
      isDestructive: true,
    );
    if (ok && context.mounted) {
      context.read<HealthBloc>().add(const DisconnectHealth());
    }
  }

  Future<void> _pickStepGoal(BuildContext context, int currentGoal) async {
    const presets = [5000, 7500, 10000, 12000, 15000];
    final fmt = NumberFormat('#,##0');
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetCtx) => AppBottomSheetShell(
        title: 'Daily step goal',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final goal in presets)
              ListTile(
                title: Text('${fmt.format(goal)} steps'),
                trailing: goal == currentGoal
                    ? Icon(
                        Icons.check,
                        color: Theme.of(sheetCtx).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(sheetCtx).pop(goal),
              ),
          ],
        ),
      ),
    );
    if (picked != null && context.mounted) {
      context.read<HealthBloc>().add(UpdateStepGoal(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final settings = context.select<SettingsCubit?, AppSettings>(
      (c) => c?.state ?? const AppSettings(),
    );

    return BlocConsumer<HealthBloc, HealthState>(
      listenWhen: (prev, cur) =>
          prev.statusMessage != cur.statusMessage ||
          prev.errorMessage != cur.errorMessage,
      listener: (context, state) {
        final msg = state.errorMessage ?? state.statusMessage;
        if (msg == null || msg.isEmpty) return;
        if (state.phase == HealthSyncPhase.error && state.snapshot == null) {
          context.read<HealthBloc>().add(const ClearHealthMessage());
          return;
        }
        final scheme = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: scheme.surfaceContainerHigh,
              content: Text(msg, style: TextStyle(color: scheme.onSurface)),
            ),
          );
        context.read<HealthBloc>().add(const ClearHealthMessage());
      },
      builder: (context, state) {
        final bloc = context.read<HealthBloc>();
        final horizontal = sc.setWidth(AppSpacing.pageMargin);
        final bottomInset = MediaQuery.paddingOf(context).bottom;
        final isTopLevelRoute = ModalRoute.of(context)?.isFirst ?? true;

        return PopScope(
          canPop: !isTopLevelRoute,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && isTopLevelRoute) {
              Navigator.of(context).pushReplacementNamed(
                AppRoutes.home,
                arguments: kDrawerReplaceRouteArg,
              );
            }
          },
          child: Scaffold(
            drawer: isTopLevelRoute
                ? const AppDrawer(currentRoute: AppRoutes.health)
                : null,
            appBar: AppBar(
              title: Text(
                state.isConnected ? 'Health Service' : 'Health Service',
              ),
              actions: [
                if (state.isConnected)
                  AppIconButton(
                    icon: _showPermissionSettings
                        ? Icons.close_outlined
                        : Icons.tune_outlined,
                    tooltip: 'Configure categories',
                    onPressed: () {
                      setState(
                        () => _showPermissionSettings = !_showPermissionSettings,
                      );
                    },
                  ),
              ],
            ),
          body: RefreshIndicator(
            onRefresh: () async {
              bloc.add(const SyncHealthNow());
            },
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                sc.setHeight(AppSpacing.pageMargin),
                horizontal,
                sc.setHeight(AppSpacing.xxl) + bottomInset,
              ),
              children: [
                HealthConnectionCard(
                  state: state,
                  onConnect: () => bloc.add(const ConnectHealth()),
                  onSyncNow: () => bloc.add(const SyncHealthNow()),
                  onManagePermissions: () =>
                      bloc.add(const OpenHealthSettings()),
                  onDisconnect: () => _confirmDisconnect(context, state.platform),
                  onInstallHealthConnect: () =>
                      bloc.add(const InstallHealthConnect()),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child:
                      (!state.isConnected || _showPermissionSettings) &&
                              state.availability ==
                                  HealthPlatformAvailability.available
                          ? Padding(
                              padding: EdgeInsets.only(
                                top: sc.setHeight(AppSpacing.lg),
                              ),
                              child: HealthPermissionPicker(
                                platform: state.platform,
                                enabledCategories: state.enabledCategories,
                                permissionReport: state.permissionReport,
                                onToggleCategory: (cat, enabled) => bloc.add(
                                  ToggleHealthCategory(cat, enabled),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                ),
                if (state.isConnected) ...[
                  AppSizedBox.h16,
                  HealthDateFilterBar(
                    selectedPreset: state.selectedFilter,
                    dateRange: state.dateRange,
                    onSelectPreset: (preset) =>
                        bloc.add(SelectDateFilter(preset)),
                    onPickCustomRange: () => _pickCustomDateRange(context),
                  ),
                  AppSizedBox.h16,
                  AppStateSwitcher(
                    child: _buildDashboardContent(context, state, settings),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
      },
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    HealthState state,
    AppSettings settings,
  ) {
    final bloc = context.read<HealthBloc>();

    if (state.phase == HealthSyncPhase.fetchingData && state.snapshot == null) {
      return const KeyedSubtree(
        key: ValueKey('health_fetching'),
        child: AppScreenSkeleton(
          layout: AppSkeletonLayout.health,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
        ),
      );
    }

    if (state.phase == HealthSyncPhase.error && state.snapshot == null) {
      return KeyedSubtree(
        key: const ValueKey('health_error'),
        child: AppEmptyState(
          icon: Icons.error_outline,
          title: 'Synchronization failed',
          subtitle: state.errorMessage ??
              'Could not load health metrics. Check permissions and try again.',
          actionLabel: 'Sync Now',
          onAction: () => bloc.add(const SyncHealthNow()),
        ),
      );
    }

    final snapshot = state.snapshot;
    if (snapshot == null || snapshot.isEmpty) {
      final isIos = state.platform == NativeHealthPlatform.appleHealth;
      return KeyedSubtree(
        key: const ValueKey('health_empty'),
        child: AppEmptyState(
          icon: Icons.insights_outlined,
          title: 'No health records found',
          subtitle: isIos
              ? 'No metrics were found for this date range. If you have data in Apple Health, ensure read access is turned on in the Health app.'
              : 'No health metrics were recorded for this date range.',
          actionLabel: 'Manage Permissions',
          onAction: () => bloc.add(const OpenHealthSettings()),
        ),
      );
    }

    final sections = <Widget>[
      if (snapshot.activity != null && snapshot.activity!.hasAnyData)
        HealthActivitySection(
          summary: snapshot.activity!,
          dayCount: snapshot.range.dayCount,
          distanceUnit: settings.distanceUnit,
          onEditGoal: () => _pickStepGoal(context, state.stepGoal),
        ),
      if (snapshot.heartRates.isNotEmpty)
        HealthHeartRateSection(samples: snapshot.heartRates),
      if (snapshot.sleepSessions.isNotEmpty)
        HealthSleepSection(
          sessions: snapshot.sleepSessions,
          totalMinutes: snapshot.totalSleepMinutes,
        ),
      if (snapshot.body != null && snapshot.body!.hasAnyData)
        HealthBodySection(body: snapshot.body!, settings: settings),
      if (snapshot.vitals.isNotEmpty)
        HealthVitalsSection(vitals: snapshot.vitals),
      if (snapshot.exercises.isNotEmpty)
        HealthExercisesSection(
          exercises: snapshot.exercises,
          distanceUnit: settings.distanceUnit,
        ),
    ];

    return KeyedSubtree(
      key: ValueKey('health_loaded_${state.selectedFilter.name}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < sections.length; i++) ...[
            AppStaggeredReveal(index: i, child: sections[i]),
            if (i < sections.length - 1) AppSizedBox.h16,
          ],
        ],
      ),
    );
  }
}
