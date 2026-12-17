import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_bloc.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_event.dart';
import 'package:ultimateworkouttracker/features/health/widgets/today_health_widget.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_bloc.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_event.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';
import 'package:ultimateworkouttracker/features/home/widgets/active_exercise_card.dart';
import 'package:ultimateworkouttracker/features/home/widgets/add_extra_exercise_dialog.dart';
import 'package:ultimateworkouttracker/features/home/widgets/all_done_prompt_dialog.dart';
import 'package:ultimateworkouttracker/features/home/widgets/collapsed_exercise_card.dart';
import 'package:ultimateworkouttracker/features/home/widgets/done_exercise_card.dart';
import 'package:ultimateworkouttracker/features/home/widgets/finish_workout_dialog.dart';
import 'package:ultimateworkouttracker/features/home/widgets/streak_celebration_dialog.dart';
import 'package:ultimateworkouttracker/features/home/widgets/workout_timer_bar.dart';
import 'package:ultimateworkouttracker/features/routines/view/manage_routines_page.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Home ("Today's Workout") screen following the Approved Screen Blueprint.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeBloc>(
      create: (_) => getIt<HomeBloc>()..add(const LoadHomeWorkout()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Timer? _midnightTimer;
  bool _isAllDoneDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadTodayHealthIfAvailable();
    });
  }

  void _loadTodayHealthIfAvailable({bool forceRefresh = false}) {
    try {
      context.read<HealthBloc>().add(
        LoadTodayHealth(forceRefresh: forceRefresh),
      );
    } catch (_) {
      // Optional in isolated widget tests without HealthBloc.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<HomeBloc>().add(const LoadHomeWorkout());
      _loadTodayHealthIfAvailable();
    }
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    _midnightTimer = Timer(nextMidnight.difference(now), () {
      if (!mounted) return;
      context.read<HomeBloc>().add(const LoadHomeWorkout());
      _scheduleMidnightRefresh();
    });
  }

  Future<void> _openManageRoutines(BuildContext context, int weekday) async {
    await Navigator.of(context).push<void>(
      AppPageRoute<void>(
        builder: (_) => ManageRoutinesPage(initialWeekday: weekday),
      ),
    );
    if (context.mounted) {
      context.read<HomeBloc>().add(const LoadHomeWorkout());
    }
  }

  Future<bool> _showAddExerciseDialog(
    BuildContext context, {
    bool startWorkoutAfterAdd = false,
  }) async {
    final bloc = context.read<HomeBloc>();
    final state = bloc.state;

    final selectedExerciseId = await showDialog<String>(
      context: context,
      builder: (_) => AddExtraExerciseDialog(
        categories: state.availableCategories,
        exercises: state.availableExercises,
        existingExerciseIds: state.exercises.map((e) => e.id).toSet(),
        title: startWorkoutAfterAdd ? 'Add exercise to start' : null,
        subtitle: startWorkoutAfterAdd
            ? "Today's exercises are all done. Select a new exercise first to start your next workout timer."
            : null,
        confirmLabel: startWorkoutAfterAdd ? 'Add & start' : null,
      ),
    );
    if (selectedExerciseId != null && selectedExerciseId.isNotEmpty) {
      if (startWorkoutAfterAdd) {
        bloc.add(StartNewWorkout(newExerciseId: selectedExerciseId));
      } else {
        bloc.add(AddExtraExercise(exerciseId: selectedExerciseId));
      }
      return true;
    }
    return false;
  }

  WeightUnit _readWeightUnit(BuildContext context) {
    try {
      return context.read<SettingsCubit>().state.weightUnit;
    } catch (_) {
      // Fallback to kg when SettingsCubit is absent in isolated widget tests.
      return WeightUnit.kg;
    }
  }

  Future<void> _showStopWorkoutDialog(
    BuildContext context,
    HomeState state,
    HomeBloc bloc,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final weightUnit = _readWeightUnit(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => FinishWorkoutDialog(
        state: state,
        weightUnit: weightUnit,
      ),
    );
    if (confirmed == true) {
      bloc.add(const ToggleWorkoutTimer());
    }
  }

  Future<void> _showAllDonePromptDialog(
    BuildContext context,
    HomeState state,
    HomeBloc bloc,
  ) async {
    if (_isAllDoneDialogOpen) return;
    _isAllDoneDialogOpen = true;
    FocusManager.instance.primaryFocus?.unfocus();
    bloc.add(const DismissAllDonePrompt());

    AllDonePromptAction? action;
    try {
      action = await showDialog<AllDonePromptAction>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AllDonePromptDialog(
          state: state,
          weightUnit: _readWeightUnit(context),
        ),
      );
    } finally {
      _isAllDoneDialogOpen = false;
    }

    if (!context.mounted) return;
    if (action == AllDonePromptAction.completeWorkout &&
        bloc.state.isWorkoutRunning) {
      bloc.add(const ToggleWorkoutTimer());
    } else if (action == AllDonePromptAction.addExtra) {
      final added = await _showAddExerciseDialog(context);
      if (!added &&
          context.mounted &&
          bloc.state.isWorkoutRunning &&
          (bloc.state.exercises.isEmpty ||
              bloc.state.doneCount == bloc.state.totalCount)) {
        await _showAllDonePromptDialog(context, bloc.state, bloc);
      }
    }
  }

  Future<void> _showStreakCelebration(
    BuildContext context,
    StreakCelebrationData data,
    HomeBloc bloc,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    bloc.add(const DismissStreakCelebration());
    await StreakCelebrationDialog.show(
      context,
      data: data,
      weightUnit: _readWeightUnit(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentStreak = context.select(
      (HomeBloc bloc) => bloc.state.currentStreak,
    );
    return Scaffold(
      key: _scaffoldKey,
      drawer: AppDrawer(
        currentRoute: AppRoutes.home,
        streakDays: currentStreak,
      ),
      drawerScrimColor:
          Theme.of(context).drawerTheme.scrimColor ??
          scheme.scrim.withValues(alpha: AppConstants.drawerScrimAlpha),
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: BlocConsumer<HomeBloc, HomeState>(
          listenWhen: (prev, curr) =>
              (curr.autoStartedNotice != null &&
                  curr.autoStartedNotice != prev.autoStartedNotice) ||
              (curr.showAllDonePrompt && !prev.showAllDonePrompt) ||
              (curr.streakCelebration != null &&
                  curr.streakCelebration != prev.streakCelebration),
          listener: (context, state) {
            if (state.autoStartedNotice != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(state.autoStartedNotice!)),
                );
            }
            if (state.showAllDonePrompt &&
                !_isAllDoneDialogOpen &&
                (ModalRoute.of(context)?.isCurrent ?? true)) {
              _showAllDonePromptDialog(context, state, context.read<HomeBloc>());
            }
            if (state.streakCelebration != null &&
                (ModalRoute.of(context)?.isCurrent ?? true)) {
              _showStreakCelebration(
                context,
                state.streakCelebration!,
                context.read<HomeBloc>(),
              );
            }
          },
          builder: (context, state) => _buildBody(context, state),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppAppBar(
      automaticallyImplyLeading: false,
      leading: AppIconButton(
        icon: Icons.menu_outlined,
        tooltip: l10n.homeOpenMenuTooltip,
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      actions: [
        AppIconButton(
          icon: Icons.add,
          tooltip: l10n.homeAddExerciseTooltip,
          onPressed: () => _showAddExerciseDialog(context),
        ),
        AppSizedBox.w4,
      ],
    );
  }

  Widget _buildBody(BuildContext context, HomeState state) {
    final sc = SizeConfig.instance;
    final isLoading = state.status == HomeStatus.loading;

    return AppStateSwitcher(
      child: isLoading
          ? const KeyedSubtree(
              key: ValueKey('home_loading'),
              child: AppScreenSkeleton(layout: AppSkeletonLayout.home),
            )
          : KeyedSubtree(
              key: ValueKey('home_${state.status.name}'),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  sc.setWidth(AppSpacing.pageMargin),
                  0,
                  sc.setWidth(AppSpacing.pageMargin),
                  sc.setHeight(AppSpacing.xl),
                ),
                children: [
                  AppStaggeredReveal(
                    index: 0,
                    child: _buildHeader(context, state),
                  ),
                  AppSizedBox.h16,
                  ..._buildStatusContent(context, state),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader(BuildContext context, HomeState state) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final hasExercises = state.exercises.isNotEmpty;
    final hasSubtitle = state.routineName.trim().isNotEmpty;
    final catCount = state.categoryCount;
    final catWord = catCount == 1 ? 'category' : 'categories';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.dayTitle,
                    style: AppTextStyles.display(scheme.onSurface),
                  ),
                  if (hasSubtitle) ...[
                    AppSizedBox.h2,
                    Text(
                      state.routineName,
                      style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            if (hasExercises)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${state.doneCount} / ${state.totalCount} done',
                    style: AppTextStyles.numberSmall(scheme.onSurface),
                  ),
                  if (catCount > 0) ...[
                    AppSizedBox.h2,
                    Text(
                      '$catCount $catWord',
                      style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
          ],
        ),
        if (state.earlierSessionsLabels.isNotEmpty) ...[
          AppSizedBox.h12,
          _buildEarlierSessionsBanner(scheme, appColors, sc, state),
        ],
        if (hasExercises) ...[
          AppSizedBox.h12,
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: state.progress),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => AppProgressBar(value: value),
          ),
        ],
      ],
    );
  }

  Widget _buildEarlierSessionsBanner(
    ColorScheme scheme,
    AppColorsExtension appColors,
    SizeConfig sc,
    HomeState state,
  ) {
    final labels = state.earlierSessionsLabels;
    final headerText =
        labels.length == 1 ? 'EARLIER TODAY' : 'EARLIER SESSIONS TODAY';
    final badgeSize = sc.setWidth(34);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.md),
        vertical: sc.setHeight(AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: appColors.successContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(
                sc.radius(AppSpacing.xs + 4),
              ),
              border: Border.all(
                color: appColors.success.withValues(alpha: 0.6),
                width: AppSpacing.borderWidth,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.history,
              size: sc.setWidth(18),
              color: appColors.success,
            ),
          ),
          AppSizedBox.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headerText,
                  style: AppTextStyles.label(scheme.onSurfaceVariant).copyWith(
                    letterSpacing: 0.6,
                  ),
                ),
                AppSizedBox.h2,
                for (final label in labels)
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.numberSmall(scheme.onSurface),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStatusContent(BuildContext context, HomeState state) {
    final bloc = context.read<HomeBloc>();
    switch (state.status) {
      case HomeStatus.loading:
        return const [];
      case HomeStatus.restDay:
        return [
          AppEmptyState(
            icon: Icons.bedtime_outlined,
            title: 'Rest day',
            subtitle: 'Recovery is part of progress. Want to train anyway?',
            actionLabel: 'Log anyway',
            onAction: () => bloc.add(const LogAnywayOnRestDay()),
          ),
          AppSizedBox.h16,
          const TodayHealthWidget(),
        ];
      case HomeStatus.noRoutine:
        return [
          AppEmptyState(
            icon: Icons.calendar_today_outlined,
            title: 'No exercises planned for ${state.dayTitle}',
            subtitle: 'Plan your weekly split or start a quick workout.',
            actionLabel: 'Plan this day',
            onAction: () => _openManageRoutines(context, state.weekday),
          ),
          Center(
            child: AppButtonText(
              label: 'Quick workout',
              onPressed: () => bloc.add(const StartQuickWorkout()),
            ),
          ),
          AppSizedBox.h16,
          const TodayHealthWidget(),
        ];
      case HomeStatus.finished:
        return [
          _buildFinishedCard(context, state, bloc),
          AppSizedBox.h16,
          const TodayHealthWidget(),
          AppSizedBox.h16,
          ..._buildExerciseList(context, state),
        ];
      case HomeStatus.running:
      case HomeStatus.notStarted:
        return [
          AppStaggeredReveal(
            index: 1,
            child: WorkoutTimerBar(
              isRunning: state.isWorkoutRunning,
              elapsedSeconds: state.elapsedSeconds,
              startedAtLabel: state.startedAtLabel,
              exerciseCount: state.totalCount,
              estimatedMinutes: state.estimatedMinutes,
              onToggle: state.isWorkoutRunning
                  ? () => _showStopWorkoutDialog(context, state, bloc)
                  : () => bloc.add(const ToggleWorkoutTimer()),
            ),
          ),
          AppSizedBox.h16,
          const AppStaggeredReveal(index: 2, child: TodayHealthWidget()),
          AppSizedBox.h16,
          if (state.categoryCount > 1) ...[
            AppStaggeredReveal(
              index: 3,
              child: _buildCategoryChips(context, state, bloc),
            ),
            AppSizedBox.h16,
          ],
          ..._buildExerciseList(context, state),
        ];
    }
  }

  Widget _buildCategoryChips(
    BuildContext context,
    HomeState state,
    HomeBloc bloc,
  ) {
    final sc = SizeConfig.instance;
    final counts = <String, int>{};
    for (final ex in state.exercises) {
      if (ex.category.isNotEmpty) {
        counts[ex.category] = (counts[ex.category] ?? 0) + 1;
      }
    }
    final items = <String>[
      'All ${state.totalCount}',
      for (final entry in counts.entries) '${entry.key} ${entry.value}',
    ];
    final keys = <String?>[null, ...counts.keys];
    final selectedIndex = state.selectedCategory == null
        ? 0
        : keys.indexOf(state.selectedCategory).clamp(0, keys.length - 1);

    return SizedBox(
      height: sc.minTapTarget,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => AppSizedBox.w8,
        itemBuilder: (_, index) => Center(
          child: AppChip(
            label: items[index],
            isSelected: index == selectedIndex,
            onTap: () => bloc.add(SelectHomeCategoryFilter(keys[index])),
          ),
        ),
      ),
    );
  }

  Widget _buildFinishedCard(
    BuildContext context,
    HomeState state,
    HomeBloc bloc,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final badgeSize = sc.setWidth(44);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  color: appColors.successContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(
                    sc.radius(AppSpacing.inputRadius),
                  ),
                  border: Border.all(
                    color: appColors.success,
                    width: AppSpacing.borderWidth,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.check_circle_outline,
                  size: sc.setWidth(AppSpacing.iconSize),
                  color: appColors.success,
                ),
              ),
              AppSizedBox.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Workout complete',
                      style: AppTextStyles.title(scheme.onSurface),
                    ),
                    AppSizedBox.h2,
                    Text(
                      state.finishedSummaryLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (state.currentStreak > 0) ...[
                AppSizedBox.w8,
                AppChip(
                  label: '🔥 ${state.currentStreak}-day streak',
                  useSecondaryContainer: true,
                ),
              ],
            ],
          ),
          AppSizedBox.h16,
          AppButtonOutlined(
            label: 'Start new workout',
            usePrimaryColor: true,
            onPressed: () {
              final allDone =
                  state.exercises.isEmpty || state.doneCount == state.totalCount;
              if (allDone) {
                _showAddExerciseDialog(context, startWorkoutAfterAdd: true);
              } else {
                bloc.add(const StartNewWorkout());
              }
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _buildExerciseList(BuildContext context, HomeState state) {
    final bloc = context.read<HomeBloc>();
    final sc = SizeConfig.instance;
    final scheme = Theme.of(context).colorScheme;

    final filtered = state.selectedCategory == null
        ? state.exercises
        : state.exercises
            .where((e) => e.category == state.selectedCategory)
            .toList();

    final grouped = <String, List<HomeExerciseItem>>{};
    for (final ex in filtered) {
      final key = ex.category.isNotEmpty ? ex.category : 'Exercises';
      grouped.putIfAbsent(key, () => []).add(ex);
    }

    var globalIndex = 0;
    final widgets = <Widget>[];
    for (final entry in grouped.entries) {
      final list = entry.value;
      final countWord = list.length == 1 ? 'exercise' : 'exercises';
      widgets.add(
        Padding(
          padding: EdgeInsets.only(bottom: sc.setHeight(AppSpacing.sm)),
          child: Row(
            children: [
              Container(
                width: sc.setWidth(3),
                height: sc.setHeight(14),
                decoration: BoxDecoration(
                  color: entry.key.toLowerCase().contains('cardio')
                      ? scheme.onSurfaceVariant
                      : scheme.primary,
                  borderRadius: BorderRadius.circular(
                    sc.radius(AppSpacing.pillRadius),
                  ),
                ),
              ),
              AppSizedBox.w8,
              Expanded(
                child: Text(
                  entry.key.toUpperCase(),
                  style: AppTextStyles.label(scheme.onSurfaceVariant).copyWith(
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              AppChip(
                label: '${list.length} $countWord',
                useSecondaryContainer: true,
              ),
            ],
          ),
        ),
      );

      for (final item in list) {
        final idx = globalIndex++;
        final weightUnit = _readWeightUnit(context);
        widgets.add(
          AppStaggeredReveal(
            key: ValueKey('exercise_reveal_${item.id}'),
            index: idx + 3,
            child: AnimatedSize(
              key: ValueKey('exercise_anim_${item.id}'),
              duration: const Duration(milliseconds: 220),
              curve: const Cubic(0.2, 0, 0, 1),
              alignment: Alignment.topCenter,
            child: !item.isDone && item.id == state.expandedExerciseId
                ? ActiveExerciseCard(
                    key: ValueKey('active_${item.id}'),
                    item: item,
                    showRestStrip: state.showRestStrip,
                    restRemainingSeconds: state.restRemainingSeconds,
                    weightUnit: weightUnit,
                    isWorkoutRunning: state.isWorkoutRunning,
                    onStartWorkout: state.status == HomeStatus.notStarted
                        ? () => bloc.add(const ToggleWorkoutTimer())
                        : null,
                    onCollapse: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      bloc.add(ToggleExerciseAccordion(item.id));
                    },
                    onToggleSet: (setNum) => bloc.add(
                      ToggleSetDone(exerciseId: item.id, setNumber: setNum),
                    ),
                    onToggleSetTimer: (setNum) => bloc.add(
                      ToggleSetTimer(exerciseId: item.id, setNumber: setNum),
                    ),
                    onUpdateSet: (
                      setNum, {
                      reps,
                      clearReps = false,
                      weightKg,
                      clearWeightKg = false,
                      durationSec,
                      clearDurationSec = false,
                      distanceM,
                      clearDistanceM = false,
                      speedKmh,
                      clearSpeedKmh = false,
                      inclinePct,
                      clearInclinePct = false,
                      caloriesKcal,
                      clearCaloriesKcal = false,
                      level,
                      clearLevel = false,
                      floors,
                      clearFloors = false,
                    }) =>
                        bloc.add(
                      UpdateSetValues(
                        exerciseId: item.id,
                        setNumber: setNum,
                        reps: reps,
                        clearReps: clearReps,
                        weightKg: weightKg,
                        clearWeightKg: clearWeightKg,
                        durationSec: durationSec,
                        clearDurationSec: clearDurationSec,
                        distanceM: distanceM,
                        clearDistanceM: clearDistanceM,
                        speedKmh: speedKmh,
                        clearSpeedKmh: clearSpeedKmh,
                        inclinePct: inclinePct,
                        clearInclinePct: clearInclinePct,
                        caloriesKcal: caloriesKcal,
                        clearCaloriesKcal: clearCaloriesKcal,
                        level: level,
                        clearLevel: clearLevel,
                        floors: floors,
                        clearFloors: clearFloors,
                      ),
                    ),
                    onAddSet: () => bloc.add(AddSetToExercise(item.id)),
                    onRemoveSet: (setNum) => bloc.add(
                      RemoveSetFromExercise(
                        exerciseId: item.id,
                        setNumber: setNum,
                      ),
                    ),
                    onRemoveExercise: item.canRemoveExtra
                        ? () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            bloc.add(RemoveExtraExercise(item.id));
                          }
                        : null,
                    onDone: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      bloc.add(MarkExerciseDone(item.id));
                    },
                    onAddRest15: () => bloc.add(
                      const AddRestSeconds(AppConstants.restIncrementSeconds),
                    ),
                    onSkipRest: () => bloc.add(const SkipRestTimer()),
                  )
                : item.isDone
                    ? DoneExerciseCard(
                        item: item,
                        isExpanded: state.expandedDoneIds.contains(item.id),
                        weightUnit: weightUnit,
                        onTap: () => bloc.add(ToggleDoneExerciseView(item.id)),
                        onRemove: item.canRemoveExtra
                            ? () => bloc.add(RemoveExtraExercise(item.id))
                            : null,
                      )
                    : CollapsedExerciseCard(
                        item: item,
                        index: idx,
                        onTap: () => bloc.add(ToggleExerciseAccordion(item.id)),
                        onRemove: item.canRemoveExtra
                            ? () => bloc.add(RemoveExtraExercise(item.id))
                            : null,
                      ),
            ),
          ),
        );
        widgets.add(AppSizedBox.h8);
      }
      widgets.add(AppSizedBox.h8);
    }

    return widgets;
  }
}
