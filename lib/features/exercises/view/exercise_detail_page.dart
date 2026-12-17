import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercise_detail_cubit.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercise_form_page.dart';
import 'package:ultimateworkouttracker/features/exercises/widgets/progress_chart_card.dart';
import 'package:ultimateworkouttracker/features/exercises/widgets/recent_sessions_list.dart';
import 'package:ultimateworkouttracker/features/exercises/widgets/stat_tile.dart';
import 'package:ultimateworkouttracker/features/history/view/day_detail_page.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class ExerciseDetailPage extends StatelessWidget {
  const ExerciseDetailPage({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExerciseDetailCubit>(
      create: (_) => getIt<ExerciseDetailCubit>()..load(exerciseId),
      child: const _ExerciseDetailView(),
    );
  }
}

class _ExerciseDetailView extends StatelessWidget {
  const _ExerciseDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ExerciseDetailCubit, ExerciseDetailState>(
      builder: (context, state) {
        final loaded = state is ExerciseDetailLoaded ? state : null;
        return Scaffold(
          appBar: _buildAppBar(context, loaded, l10n),
          body: _buildBodyState(context, state, l10n),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    ExerciseDetailLoaded? loaded,
    AppLocalizations l10n,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<ExerciseDetailCubit>();
    return AppBar(
      actions: [
        if (loaded != null) ...[
          AppIconButton(
            icon: Icons.edit_outlined,
            tooltip: l10n.exercisesEditTitle,
            onPressed: () async {
              final savedId = await Navigator.of(context).push<String>(
                AppPageRoute<String>(
                  builder: (_) =>
                      ExerciseFormPage(exerciseId: loaded.exercise.id),
                ),
              );
              if (savedId != null && context.mounted) {
                cubit.load(savedId);
              }
            },
          ),
          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert_outlined),
            onSelected: (value) => _handleMenu(context, value, cubit, l10n),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: loaded.exercise.isArchived ? 'restore' : 'archive',
                child: Text(loaded.exercise.isArchived ? 'Restore' : 'Archive'),
              ),
              if (loaded.canDelete)
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    l10n.commonDelete,
                    style: TextStyle(color: scheme.error),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _handleMenu(
    BuildContext context,
    String value,
    ExerciseDetailCubit cubit,
    AppLocalizations l10n,
  ) async {
    if (value == 'archive') {
      final ok = await AppConfirmDialog.show(
        context,
        title: 'Archive exercise?',
        message: l10n.exercisesArchiveHelper,
        confirmLabel: 'Archive',
        isDestructive: true,
      );
      if (ok) await cubit.archive();
    } else if (value == 'restore') {
      await cubit.unarchive();
    } else if (value == 'delete') {
      final ok = await AppConfirmDialog.show(
        context,
        title: 'Delete exercise?',
        message: 'This custom exercise has no history or routines.',
        confirmLabel: l10n.commonDelete,
        isDestructive: true,
      );
      if (ok && context.mounted) {
        final deleted = await cubit.delete();
        if (deleted && context.mounted) {
          Navigator.of(context).pop();
        }
      }
    }
  }

  Widget _buildBodyState(
    BuildContext context,
    ExerciseDetailState state,
    AppLocalizations l10n,
  ) {
    final child = switch (state) {
      ExerciseDetailLoading() => const KeyedSubtree(
        key: ValueKey('ex_detail_loading'),
        child: AppScreenSkeleton(layout: AppSkeletonLayout.detail),
      ),
      ExerciseDetailError(:final message) => KeyedSubtree(
        key: const ValueKey('ex_detail_error'),
        child: AppEmptyState(
          icon: Icons.error_outline,
          title: 'Exercise not found',
          subtitle: message,
        ),
      ),
      ExerciseDetailLoaded() => KeyedSubtree(
        key: const ValueKey('ex_detail_loaded'),
        child: _buildBody(context, state, l10n),
      ),
    };
    return AppStateSwitcher(child: child);
  }

  Widget _buildBody(
    BuildContext context,
    ExerciseDetailLoaded state,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    final cubit = context.read<ExerciseDetailCubit>();
    final ex = state.exercise;
    final availableMetrics = ex.trackingType.usesWeight
        ? const [
            ProgressMetric.maxWeight,
            ProgressMetric.est1Rm,
            ProgressMetric.volume,
          ]
        : const [ProgressMetric.duration, ProgressMetric.distance];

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
        AppStaggeredReveal(
          index: 0,
          child: _buildHeader(context, state, sc, l10n),
        ),
        AppSizedBox.h16,
        AppStaggeredReveal(index: 1, child: _buildStatsRow(state)),
        AppSizedBox.h16,
        AppStaggeredReveal(
          index: 2,
          child: ProgressChartCard(
            points: state.progressPoints,
            selectedMetric: state.metric,
            selectedRange: state.range,
            availableMetrics: availableMetrics,
            onMetricChanged: cubit.changeMetric,
            onRangeChanged: cubit.changeRange,
          ),
        ),
        AppSizedBox.h16,
        AppStaggeredReveal(
          index: 3,
          child: RecentSessionsList(
            sessions: state.recentSessions,
            onSessionTap: (sessionId) => Navigator.of(context).push(
              AppPageRoute<bool>(
                builder: (_) => DayDetailPage(sessionId: sessionId),
              ),
            ),
          ),
        ),
        if (ex.description != null && ex.description!.trim().isNotEmpty) ...[
          AppSizedBox.h16,
          AppStaggeredReveal(
            index: 4,
            child: _buildHowToPerform(context, ex.description!, l10n),
          ),
        ],
      ],
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ExerciseDetailLoaded state,
    SizeConfig sc,
    AppLocalizations l10n,
  ) {
    final ex = state.exercise;
    final defaultLabel = ex.defaultReps != null
        ? 'Default ${ex.defaultSets} sets · ${ex.defaultReps} reps'
        : 'Default ${ex.defaultSets} ${ex.defaultSets == 1 ? 'set' : 'sets'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ex.name,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            fontSize: sc.setSp(28),
          ),
        ),
        AppSizedBox.h12,
        Wrap(
          spacing: sc.setWidth(AppSpacing.sm),
          runSpacing: sc.setHeight(AppSpacing.sm),
          children: [
            AppChip(label: state.categoryName),
            AppChip(label: ex.equipment),
            AppChip(label: ex.trackingType.label),
            AppChip(label: defaultLabel, useSecondaryContainer: true),
            if (ex.isArchived) AppChip(label: l10n.exercisesArchivedBadge),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsRow(ExerciseDetailLoaded state) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: StatTile(
              label: 'Best set',
              value: state.stats.bestSetValue,
              showTrophy: state.stats.hasHistory,
            ),
          ),
          AppSizedBox.w8,
          Expanded(
            child: StatTile(
              label: state.stats.secondStatLabel,
              value: state.stats.secondStatValue,
            ),
          ),
          AppSizedBox.w8,
          Expanded(
            child: StatTile(
              label: 'Last done',
              value: state.stats.lastDoneValue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHowToPerform(
    BuildContext context,
    String description,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exercisesHowToPerform,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSizedBox.h8,
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
