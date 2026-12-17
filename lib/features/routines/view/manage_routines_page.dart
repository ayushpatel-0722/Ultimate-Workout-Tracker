import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_bloc.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_event.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_state.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/add_exercise_sheet.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/category_group_card.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/copy_day_dialog.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/day_selector.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/day_title_row.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/rest_day_tile.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/template_picker_sheet.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

enum _RoutineMenuAction { copyDay, clearDay, loadTemplate }

class ManageRoutinesPage extends StatelessWidget {
  const ManageRoutinesPage({super.key, this.initialWeekday});

  final int? initialWeekday;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RoutinesBloc>(
      create: (_) =>
          getIt<RoutinesBloc>()
            ..add(LoadRoutines(initialWeekday: initialWeekday)),
      child: const _ManageRoutinesView(),
    );
  }
}

class _ManageRoutinesView extends StatelessWidget {
  const _ManageRoutinesView();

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
      child: BlocConsumer<RoutinesBloc, RoutinesState>(
        listenWhen: _shouldListen,
        listener: _onStateChanged,
        builder: (context, state) {
          final loaded = state is RoutinesLoaded ? state : null;
          return Scaffold(
            appBar: _buildAppBar(context, loaded, l10n),
            drawer: const AppDrawer(currentRoute: AppRoutes.routines),
            floatingActionButton: _buildFab(context, loaded, l10n),
            body: _buildBody(context, state, l10n),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    RoutinesLoaded? loaded,
    AppLocalizations l10n,
  ) {
    return AppAppBar(
      title: l10n.routinesTitle,
      actions: [
        if (loaded != null)
          PopupMenuButton<_RoutineMenuAction>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert_outlined),
            onSelected: (action) => _handleMenuAction(context, action, loaded),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _RoutineMenuAction.copyDay,
                child: Text(l10n.routinesCopyDayMenu),
              ),
              PopupMenuItem(
                value: _RoutineMenuAction.clearDay,
                child: Text(l10n.routinesClearDayMenu),
              ),
              PopupMenuItem(
                value: _RoutineMenuAction.loadTemplate,
                child: Text(l10n.routinesLoadTemplateMenu),
              ),
            ],
          ),
      ],
    );
  }

  Widget? _buildFab(
    BuildContext context,
    RoutinesLoaded? loaded,
    AppLocalizations l10n,
  ) {
    if (loaded == null || loaded.day.isRestDay) return null;
    final sc = SizeConfig.instance;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: sc.setHeight(AppSpacing.largeButtonHeight),
      child: FloatingActionButton.extended(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(sc.radius(AppSpacing.cardRadius)),
        ),
        onPressed: () => _openAddSheet(context, loaded),
        icon: const Icon(Icons.add_outlined),
        label: Text(l10n.routinesAddExercise),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    RoutinesState state,
    AppLocalizations l10n,
  ) {
    final child = switch (state) {
      RoutinesLoading() => const KeyedSubtree(
        key: ValueKey('routines_loading'),
        child: AppScreenSkeleton(layout: AppSkeletonLayout.routines),
      ),
      RoutinesError(:final message) => KeyedSubtree(
        key: const ValueKey('routines_error'),
        child: AppEmptyState(
          icon: Icons.error_outline,
          title: l10n.routinesCouldNotLoad,
          subtitle: message,
          actionLabel: l10n.commonRetry,
          onAction: () => context.read<RoutinesBloc>().add(const LoadRoutines()),
        ),
      ),
      RoutinesLoaded() => KeyedSubtree(
        key: const ValueKey('routines_loaded'),
        child: _buildLoadedBody(context, state, l10n),
      ),
    };
    return AppStateSwitcher(child: child);
  }

  Widget _buildLoadedBody(
    BuildContext context,
    RoutinesLoaded state,
    AppLocalizations l10n,
  ) {
    final sc = SizeConfig.instance;
    final bloc = context.read<RoutinesBloc>();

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
          child: DaySelector(
            selectedWeekday: state.selectedWeekday,
            todayWeekday: state.today,
            restDayWeekdays: state.restDayWeekdays,
            onSelectDay: (weekday) => bloc.add(SelectDay(weekday)),
          ),
        ),
        AppSizedBox.h16,
        AppStaggeredReveal(
          index: 1,
          child: DayTitleRow(
            weekday: state.selectedWeekday,
            subtitle: state.day.name,
            exerciseCount: state.exerciseCount,
            categoryCount: state.categoryCount,
            onRename: (text) => bloc.add(RenameDay(text)),
          ),
        ),
        AppSizedBox.h12,
        AppStaggeredReveal(
          index: 2,
          child: RestDayTile(
            weekday: state.selectedWeekday,
            isRestDay: state.day.isRestDay,
            exerciseCount: state.exerciseCount,
            onToggle: (val) => bloc.add(ToggleRestDay(val)),
          ),
        ),
        AppSizedBox.h16,
        if (state.groups.isEmpty && !state.day.isRestDay)
          AppStaggeredReveal(
            index: 3,
            child: _buildEmptyState(context, state, l10n),
          )
        else if (state.groups.isNotEmpty)
          _buildGroupsList(context, state, bloc),
      ],
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    RoutinesLoaded state,
    AppLocalizations l10n,
  ) {
    final dayName = AppDateUtils.weekdayName(state.selectedWeekday);
    return Column(
      children: [
        AppEmptyState(
          icon: Icons.assignment_outlined,
          title: l10n.routinesEmptyTitle(dayName),
          subtitle: l10n.routinesEmptySubtitle,
          actionLabel: '+ ${l10n.routinesAddExercise}',
          onAction: () => _openAddSheet(context, state),
        ),
        AppButtonText(
          label: l10n.routinesLoadTemplate,
          onPressed: () => _openTemplatePicker(context),
        ),
      ],
    );
  }

  Widget _buildGroupsList(
    BuildContext context,
    RoutinesLoaded state,
    RoutinesBloc bloc,
  ) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 100),
      opacity: state.day.isRestDay ? 0.45 : 1.0,
      child: IgnorePointer(
        ignoring: state.day.isRestDay,
        child: Column(
          children: [
            for (var i = 0; i < state.groups.length; i++) ...[
              AppStaggeredReveal(
                index: i + 3,
                child: CategoryGroupCard(
                  group: state.groups[i],
                  onReorder: (oldIndex, newIndex) => bloc.add(
                    ReorderExercise(
                      categoryId: state.groups[i].categoryId,
                      oldIndex: oldIndex,
                      newIndex: newIndex,
                    ),
                  ),
                  onChangeSets: (id, sets) =>
                      bloc.add(ChangeTargetSets(id: id, sets: sets)),
                  onRemove: (id) => bloc.add(RemoveExercise(id)),
                ),
              ),
              if (i < state.groups.length - 1) AppSizedBox.h8,
            ],
          ],
        ),
      ),
    );
  }

  bool _shouldListen(RoutinesState prev, RoutinesState curr) {
    if (curr is! RoutinesLoaded) return false;
    final prevRemoved = prev is RoutinesLoaded ? prev.lastRemoved : null;
    final removedChanged =
        curr.lastRemoved != null && curr.lastRemoved != prevRemoved;
    final notice =
        curr.showActiveWorkoutNotice &&
        (prev is! RoutinesLoaded || !prev.showActiveWorkoutNotice);
    return removedChanged || notice;
  }

  void _onStateChanged(BuildContext context, RoutinesState state) {
    if (state is! RoutinesLoaded) return;
    final messenger = ScaffoldMessenger.of(context);
    final bloc = context.read<RoutinesBloc>();
    final l10n = AppLocalizations.of(context);

    if (state.lastRemoved != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${state.lastRemoved!.exerciseName} removed'),
            action: SnackBarAction(
              label: l10n.commonUndo,
              onPressed: () => bloc.add(const UndoRemove()),
            ),
          ),
        );
    } else if (state.showActiveWorkoutNotice) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.routinesChangesNextWorkout)),
        );
    }
  }

  Future<void> _openAddSheet(BuildContext context, RoutinesLoaded state) async {
    final existingIds = {
      for (final g in state.groups)
        for (final ex in g.exercises) ex.exerciseId,
    };
    final result = await AddExerciseSheet.show(
      context,
      weekday: state.selectedWeekday,
      existingExerciseIds: existingIds,
    );
    if (result == null || result.isEmpty || !context.mounted) return;

    context.read<RoutinesBloc>().add(AddExercises(result));
    final dayName = AppDateUtils.weekdayName(state.selectedWeekday);
    final count = result.length;
    final exWord = count == 1 ? 'exercise' : 'exercises';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$count $exWord added to $dayName')),
      );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    _RoutineMenuAction action,
    RoutinesLoaded state,
  ) async {
    final bloc = context.read<RoutinesBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final dayName = AppDateUtils.weekdayName(state.selectedWeekday);
    final l10n = AppLocalizations.of(context);

    switch (action) {
      case _RoutineMenuAction.copyDay:
        final targets = await CopyDayDialog.show(
          context,
          sourceWeekday: state.selectedWeekday,
          allDays: state.allDays,
          dayExerciseCounts: state.dayExerciseCounts,
        );
        if (targets == null || targets.isEmpty || !context.mounted) return;
        bloc.add(CopyDayTo(targets));
        final names = targets.map(AppDateUtils.weekdayName).join(', ');
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('$dayName copied to $names')));

      case _RoutineMenuAction.clearDay:
        if (state.exerciseCount == 0) return;
        final confirmed = await AppConfirmDialog.show(
          context,
          title: 'Clear $dayName?',
          message: 'Remove all ${state.exerciseCount} exercises from $dayName?',
          confirmLabel: l10n.commonClear,
          isDestructive: true,
        );
        if (!confirmed || !context.mounted) return;
        bloc.add(const ClearDay());
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('All exercises removed from $dayName'),
              action: SnackBarAction(
                label: l10n.commonUndo,
                onPressed: () => bloc.add(const UndoRemove()),
              ),
            ),
          );

      case _RoutineMenuAction.loadTemplate:
        await _openTemplatePicker(context);
    }
  }

  Future<void> _openTemplatePicker(BuildContext context) async {
    final templateId = await TemplatePickerSheet.show(context);
    if (templateId == null || !context.mounted) return;
    context.read<RoutinesBloc>().add(ApplyTemplate(templateId));
  }
}
