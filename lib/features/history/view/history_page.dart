import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_bloc.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_event.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_filter_cubit.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_state.dart';
import 'package:ultimateworkouttracker/features/history/view/day_detail_page.dart';
import 'package:ultimateworkouttracker/features/history/widgets/active_filter_chips.dart';
import 'package:ultimateworkouttracker/features/history/widgets/filter_sheet.dart';
import 'package:ultimateworkouttracker/features/history/widgets/history_calendar.dart';
import 'package:ultimateworkouttracker/features/history/widgets/history_search_bar.dart';
import 'package:ultimateworkouttracker/features/history/widgets/month_section_header.dart';
import 'package:ultimateworkouttracker/features/history/widgets/session_card.dart';
import 'package:ultimateworkouttracker/features/history/widgets/streak_tiles.dart';
import 'package:ultimateworkouttracker/features/history/widgets/view_toggle.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HistoryBloc>(
          create: (_) => getIt<HistoryBloc>()..add(const LoadHistory()),
        ),
        BlocProvider<HistoryFilterCubit>.value(
          value: getIt<HistoryFilterCubit>(),
        ),
      ],
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static final DateFormat _monthHeaderFormat = DateFormat('MMMM yyyy');

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll - _scrollController.position.pixels < 200) {
      context.read<HistoryBloc>().add(const LoadMoreSessions());
    }
  }

  Future<void> _openFilters(BuildContext context) async {
    final filterCubit = context.read<HistoryFilterCubit>();
    final applied = await HistoryFilterSheet.show(context, filterCubit);
    if (applied != null && context.mounted) {
      context.read<HistoryBloc>().add(ApplyHistoryFilter(applied));
    }
  }

  Future<void> _openDayDetail(
    BuildContext context, {
    DateTime? date,
    String? sessionId,
  }) async {
    final l10n = AppLocalizations.of(context);
    final deleted = await Navigator.of(context).push<bool>(
      AppPageRoute<bool>(
        builder: (_) => DayDetailPage(date: date, sessionId: sessionId),
      ),
    );
    if (context.mounted) {
      context.read<HistoryBloc>().add(const LoadHistory());
      if (deleted == true) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.historyWorkoutDeleted)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        }
      },
      child: Scaffold(
        drawer: const AppDrawer(currentRoute: AppRoutes.history),
        appBar: AppBar(title: Text(l10n.historyTitle)),
        body: BlocBuilder<HistoryBloc, HistoryState>(
          builder: (context, state) {
            final child = switch (state) {
              HistoryLoading() => const KeyedSubtree(
                key: ValueKey('history_loading'),
                child: AppScreenSkeleton(layout: AppSkeletonLayout.history),
              ),
              HistoryError(:final message) => KeyedSubtree(
                key: const ValueKey('history_error'),
                child: AppEmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load history',
                  subtitle: message,
                  actionLabel: l10n.commonRetry,
                  onAction: () =>
                      context.read<HistoryBloc>().add(const LoadHistory()),
                ),
              ),
              HistoryLoaded() => KeyedSubtree(
                key: const ValueKey('history_loaded'),
                child: _buildLoaded(context, state, l10n),
              ),
            };
            return AppStateSwitcher(child: child);
          },
        ),
      ),
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    HistoryLoaded state,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    final bloc = context.read<HistoryBloc>();
    final filterState = context.watch<HistoryFilterCubit>().state;
    final weightUnit = context.select<SettingsCubit?, WeightUnit>(
      (cubit) => cubit?.state.weightUnit ?? WeightUnit.kg,
    );

    return RefreshIndicator(
      onRefresh: () async => bloc.add(const LoadHistory()),
      child: ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
        children: [
          HistoryViewToggle(
            mode: state.viewMode,
            onChanged: (mode) => bloc.add(SwitchHistoryView(mode)),
          ),
          AppSizedBox.h12,
          AppStateSwitcher(
            child: state.viewMode == HistoryViewMode.list
                ? KeyedSubtree(
                    key: const ValueKey('history_mode_list'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _buildListBody(
                        context,
                        state,
                        filterState,
                        weightUnit,
                        l10n,
                      ),
                    ),
                  )
                : KeyedSubtree(
                    key: const ValueKey('history_mode_calendar'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _buildCalendarBody(context, state, weightUnit),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildListBody(
    BuildContext context,
    HistoryLoaded state,
    HistoryFilterState filterState,
    WeightUnit weightUnit,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    final bloc = context.read<HistoryBloc>();
    final filterCubit = context.read<HistoryFilterCubit>();

    final widgets = <Widget>[
      HistorySearchBar(
        controller: _searchController,
        hasActiveFilters: state.filter.hasActiveFilters,
        onSearchChanged: (q) => bloc.add(SearchHistory(q)),
        onOpenFilters: () => _openFilters(context),
      ),
    ];

    if (state.filter.hasActiveFilters) {
      widgets.addAll([
        AppSizedBox.h8,
        ActiveFilterChips(
          filter: state.filter,
          categories: filterState.categories,
          onRemoveDate: () =>
              bloc.add(ApplyHistoryFilter(filterCubit.removeChip(date: true))),
          onRemoveExercise: () => bloc.add(
            ApplyHistoryFilter(filterCubit.removeChip(exercise: true)),
          ),
          onRemoveCategory: (catId) => bloc.add(
            ApplyHistoryFilter(filterCubit.removeChip(categoryId: catId)),
          ),
          onRemoveTimeOfDay: (tod) =>
              bloc.add(ApplyHistoryFilter(filterCubit.removeChip(tod: tod))),
        ),
      ]);
    }

    if (!state.hasAnySessionsAtAll) {
      widgets.add(
        Padding(
          padding: EdgeInsets.only(top: sc.setHeight(AppSpacing.xl)),
          child: AppEmptyState(
            icon: Icons.history_outlined,
            title: l10n.historyEmptyTitle,
            subtitle: l10n.historyEmptySubtitle,
            actionLabel: l10n.historyGoToHome,
            onAction: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.home),
          ),
        ),
      );
      return widgets;
    }

    if (state.sessions.isEmpty) {
      widgets.add(
        Padding(
          padding: EdgeInsets.only(top: sc.setHeight(AppSpacing.xl)),
          child: AppEmptyState(
            icon: Icons.filter_alt_off_outlined,
            title: l10n.historyNoFilterMatches,
            subtitle: 'Try clearing some filters or changing your search.',
            actionLabel: l10n.historyClearFilters,
            onAction: () {
              _searchController.clear();
              final cleared = filterCubit.clearApplied();
              bloc.add(ApplyHistoryFilter(cleared.copyWith(searchQuery: '')));
            },
          ),
        ),
      );
      return widgets;
    }

    final groups = HistoryDayGroup.groupByDate(state.sessions);
    String? currentMonthKey;
    var revealIdx = 0;
    for (final group in groups) {
      final monthKey = _monthHeaderFormat.format(group.date);
      if (monthKey != currentMonthKey) {
        currentMonthKey = monthKey;
        widgets.add(
          AppStaggeredReveal(
            index: revealIdx++,
            child: MonthSectionHeader(label: monthKey),
          ),
        );
      }
      widgets.add(
        AppStaggeredReveal(
          index: revealIdx++,
          child: SessionCard(
            dayGroup: group,
            weightUnit: weightUnit,
            onTap: () => _openDayDetail(
              context,
              date: group.date,
              sessionId: group.sessions.last.id,
            ),
          ),
        ),
      );
      widgets.add(AppSizedBox.h8);
    }

    if (state.isLoadingMore) {
      widgets.add(
        Padding(
          padding: EdgeInsets.symmetric(vertical: sc.setHeight(AppSpacing.lg)),
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return widgets;
  }

  List<Widget> _buildCalendarBody(
    BuildContext context,
    HistoryLoaded state,
    WeightUnit weightUnit,
  ) {
    final bloc = context.read<HistoryBloc>();
    final theme = Theme.of(context);
    final selectedLabel = AppDateUtils.formatShortDate(state.selectedDate);

    return [
      HistoryCalendar(
        focusedMonth: state.calendarMonth,
        selectedDate: state.selectedDate,
        workoutDates: state.workoutDatesInMonth,
        onMonthChanged: (m) => bloc.add(ChangeCalendarMonth(m)),
        onDaySelected: (d) => bloc.add(SelectCalendarDate(d)),
      ),
      AppSizedBox.h12,
      StreakTiles(streak: state.streak),
      AppSizedBox.h16,
      if (state.selectedDateSessions.isEmpty)
        AppCard(
          child: Text(
            'No workout on $selectedLabel',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        )
      else
        for (final group in HistoryDayGroup.groupByDate(
          state.selectedDateSessions,
        )) ...[
          SessionCard(
            dayGroup: group,
            weightUnit: weightUnit,
            onTap: () => _openDayDetail(
              context,
              date: group.date,
              sessionId: group.sessions.last.id,
            ),
          ),
          AppSizedBox.h8,
        ],
    ];
  }
}
