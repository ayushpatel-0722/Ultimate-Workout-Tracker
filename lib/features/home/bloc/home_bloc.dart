import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/workout_repository.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_event.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';
import 'package:uuid/uuid.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    RoutineRepository? routineRepository,
    ExerciseRepository? exerciseRepository,
    CategoryRepository? categoryRepository,
    WorkoutRepository? workoutRepository,
    SettingsRepository? settingsRepository,
    HistoryRepository? historyRepository,
    DateTime Function()? clock,
  })  : _routineRepo = routineRepository,
        _exerciseRepo = exerciseRepository,
        _categoryRepo = categoryRepository,
        _workoutRepo = workoutRepository,
        _settingsRepo = settingsRepository,
        _historyRepo = historyRepository,
        _clock = clock ?? DateTime.now,
        super(const HomeState()) {
    on<HomeEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed) add(const TickWorkoutTimer());
    });
  }

  Future<void> _onEvent(HomeEvent event, Emitter<HomeState> emit) async {
    switch (event) {
      case LoadHomeWorkout():
        await _onLoad(event, emit);
      case ToggleWorkoutTimer():
        await _onToggleTimer(event, emit);
      case StartNewWorkout():
        await _onStartNewWorkout(event, emit);
      case StartQuickWorkout():
        await _onStartQuickWorkout(event, emit);
      case LogAnywayOnRestDay():
        await _onLogAnyway(event, emit);
      case TickWorkoutTimer():
        _onTick(event, emit);
      case ToggleExerciseAccordion():
        _onToggleAccordion(event, emit);
      case ToggleDoneExerciseView():
        _onToggleDoneView(event, emit);
      case ToggleSetDone():
        await _onToggleSetDone(event, emit);
      case ToggleSetTimer():
        await _onToggleSetTimer(event, emit);
      case UpdateSetValues():
        await _onUpdateSetValues(event, emit);
      case AddSetToExercise():
        await _onAddSet(event, emit);
      case RemoveSetFromExercise():
        await _onRemoveSet(event, emit);
      case MarkExerciseDone():
        await _onMarkDone(event, emit);
      case AddExtraExercise():
        await _onAddExtra(event, emit);
      case RemoveExtraExercise():
        await _onRemoveExtra(event, emit);
      case AddRestSeconds():
        _onAddRest(event, emit);
      case SkipRestTimer():
        _onSkipRest(event, emit);
      case SelectHomeCategoryFilter():
        _onSelectCategoryFilter(event, emit);
      case DismissAllDonePrompt():
        _onDismissAllDonePrompt(event, emit);
      case DismissStreakCelebration():
        _onDismissStreakCelebration(event, emit);
    }
  }

  final RoutineRepository? _routineRepo;
  final ExerciseRepository? _exerciseRepo;
  final CategoryRepository? _categoryRepo;
  final WorkoutRepository? _workoutRepo;
  final SettingsRepository? _settingsRepo;
  final HistoryRepository? _historyRepo;
  final DateTime Function() _clock;
  final Uuid _uuid = const Uuid();
  Timer? _timer;
  DateTime? _allDoneSince;
  bool _allDonePromptShownForCycle = false;

  void _syncAllDoneTracker({
    required HomeStatus status,
    required List<HomeExerciseItem> exercises,
  }) {
    if (status == HomeStatus.running &&
        exercises.isNotEmpty &&
        exercises.every((e) => e.isDone)) {
      _allDoneSince ??= _clock();
    } else {
      _allDoneSince = null;
      _allDonePromptShownForCycle = false;
    }
  }

  static final DateFormat _timeFormat = DateFormat('h:mm a');

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  int _defaultRestSec() =>
      _settingsRepo?.load().defaultRestSeconds ??
      AppConstants.defaultRestSeconds;

  String _formatSessionLabel(WorkoutSession s) {
    final end = s.completedAt ?? _clock();
    final dur = end.difference(s.startedAt);
    return '${_timeFormat.format(s.startedAt)} – ${_timeFormat.format(end)} · '
        '${DurationFormat.formatWorkoutDuration(dur)}';
  }

  SetLog _toSetLog(HomeExerciseItem ex, HomeSetEntry s, DateTime now) {
    final isTimedOrCardio = ex.trackingType == TrackingType.setsTime ||
        ex.trackingType == TrackingType.time ||
        ex.trackingType.isCardio;
    final repsValue =
        isTimedOrCardio ? (s.durationSec ?? s.reps ?? 0) : (s.reps ?? 0);
    final weightValue = ex.trackingType.usesWeight
        ? (s.weightKg ?? 0)
        : ((s.distanceM ?? 0) / 1000.0);
    return SetLog(
      id: s.setLogId!,
      exerciseLogId: ex.exerciseLogId!,
      setNumber: s.setNumber,
      weightKg: weightValue,
      reps: repsValue,
      isCompleted: s.isCompleted,
      completedAt: s.isCompleted ? now : null,
      durationSec: s.durationSec,
      distanceM: s.distanceM,
      speedKmh: s.speedKmh,
      inclinePct: s.inclinePct,
      caloriesKcal: s.caloriesKcal,
      level: s.level,
      floors: s.floors,
    );
  }

  Future<void> _persistSetLog(HomeExerciseItem ex, HomeSetEntry s) async {
    if (s.setLogId == null || ex.exerciseLogId == null) return;
    await _workoutRepo?.updateSetLog(_toSetLog(ex, s, _clock()));
  }

  String _formatTimerBadge(HomeSetEntry s) {
    return '▶ ${DurationFormat.formatCompactSeconds(s.elapsedTimerSec)}';
  }

  Future<void> _onLoad(LoadHomeWorkout event, Emitter<HomeState> emit) async {
    final now = _clock();
    final weekday = now.weekday;
    final dayTitle = DateFormat.EEEE().format(now);
    final dayStart = _startOfDay(now);

    if (_routineRepo == null) {
      emit(
        state.copyWith(
          status: HomeStatus.noRoutine,
          weekday: weekday,
          dayTitle: dayTitle,
          routineName: '',
          exercises: const [],
          clearExpanded: true,
        ),
      );
      return;
    }

    final routineDay = await _routineRepo.getDay(weekday);
    final rawRoutineName = routineDay?.name.trim() ?? '';
    final routineName =
        rawRoutineName.toLowerCase() == dayTitle.toLowerCase()
            ? ''
            : rawRoutineName;

    final routineItems = routineDay == null
        ? const []
        : (await _routineRepo.getDayExercises(routineDay.id))
            .where((e) => !e.isArchived)
            .toList();

    final allSessions =
        await _workoutRepo?.getAllSessions() ?? const <WorkoutSession>[];
    final todaySessions = allSessions
        .where((s) => _isSameDay(s.startedAt, now))
        .toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

    final activeSession =
        todaySessions.where((s) => !s.isCompleted).firstOrNull;
    final latestFinished =
        todaySessions.where((s) => s.isCompleted).firstOrNull;
    final completedToday = todaySessions
        .where((s) => s.isCompleted && s.completedAt != null)
        .toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final earlierSessions = activeSession != null
        ? completedToday
        : (latestFinished != null
            ? completedToday.where((s) => s.id != latestFinished.id).toList()
            : const <WorkoutSession>[]);
    final earlierLabels = [
      for (final s in earlierSessions) _formatSessionLabel(s),
    ];

    final allExercises = await _exerciseRepo?.getAllExercises() ?? const [];
    final allCategories =
        await _categoryRepo?.getAllCategories() ?? const [];
    final sortedCategories = List.of(allCategories)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final availableExercises = allExercises
        .where((e) => !e.isArchived)
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final catNames = {for (final c in sortedCategories) c.id: c.name};
    final exById = {for (final e in allExercises) e.id: e};

    final items = <HomeExerciseItem>[];

    final routineTargetByExId = {
      for (final r in routineItems) r.exerciseId: r.targetSets,
    };

    if (activeSession != null || latestFinished != null) {
      final session = activeSession ?? latestFinished!;
      final logs = await _workoutRepo!.getExerciseLogs(session.id);
      final loggedIds = <String>{};
      for (final log in logs) {
        final ex = exById[log.exerciseId];
        if (ex == null) continue;
        loggedIds.add(ex.id);
        final savedSets = await _workoutRepo.getSetLogs(log.id);
        final plannedSets =
            routineTargetByExId[log.exerciseId] ?? ex.defaultSets;
        items.add(
          await _buildExerciseItem(
            ex: ex,
            categoryName: catNames[ex.categoryId] ?? '',
            targetSets: plannedSets,
            targetReps: ex.defaultReps,
            beforeDate: dayStart,
            exerciseLogId: log.id,
            isDone: log.isCompleted,
            isExtra: !routineTargetByExId.containsKey(log.exerciseId),
            savedSets: savedSets,
          ),
        );
      }
      for (final earlier in earlierSessions.reversed) {
        final earlierLogs = await _workoutRepo.getExerciseLogs(earlier.id);
        for (final log in earlierLogs) {
          if (loggedIds.contains(log.exerciseId)) continue;
          final ex = exById[log.exerciseId];
          if (ex == null) continue;
          loggedIds.add(ex.id);
          final savedSets = await _workoutRepo.getSetLogs(log.id);
          final plannedSets =
              routineTargetByExId[log.exerciseId] ?? ex.defaultSets;
          items.add(
            await _buildExerciseItem(
              ex: ex,
              categoryName: catNames[ex.categoryId] ?? '',
              targetSets: plannedSets,
              targetReps: ex.defaultReps,
              beforeDate: dayStart,
              exerciseLogId: log.id,
              isDone: log.isCompleted,
              isExtra: !routineTargetByExId.containsKey(log.exerciseId),
              fromEarlierSession: true,
              savedSets: savedSets,
            ),
          );
        }
      }
      for (final rItem in routineItems) {
        if (loggedIds.contains(rItem.exerciseId)) continue;
        final ex = exById[rItem.exerciseId];
        if (ex == null) continue;
        var built = await _buildExerciseItem(
          ex: ex,
          categoryName: rItem.categoryName,
          targetSets: rItem.targetSets,
          targetReps: ex.defaultReps,
          beforeDate: dayStart,
        );
        if (activeSession != null) {
          final exLogId = _uuid.v4();
          await _workoutRepo.addExerciseLog(
            ExerciseLog(
              id: exLogId,
              sessionId: activeSession.id,
              exerciseId: ex.id,
              sortOrder: items.length,
            ),
          );
          final tempItem = built.copyWith(exerciseLogId: exLogId);
          final persistedSets = <HomeSetEntry>[];
          for (final s in built.sets) {
            final setId = _uuid.v4();
            final persisted = s.copyWith(setLogId: setId);
            await _workoutRepo.addSetLog(
              _toSetLog(tempItem, persisted, now),
            );
            persistedSets.add(persisted);
          }
          built = built.copyWith(exerciseLogId: exLogId, sets: persistedSets);
        }
        items.add(built);
      }
    } else {
      for (final rItem in routineItems) {
        final ex = exById[rItem.exerciseId];
        if (ex == null) continue;
        items.add(
          await _buildExerciseItem(
            ex: ex,
            categoryName: rItem.categoryName,
            targetSets: rItem.targetSets,
            targetReps: ex.defaultReps,
            beforeDate: dayStart,
          ),
        );
      }
    }

    final streakInfo = await _historyRepo?.getStreak(todayOverride: now);
    final currentStreak = streakInfo?.currentStreak ?? 0;
    final longestStreak = streakInfo?.longestStreak ?? 0;

    final keepCategory = state.selectedCategory != null &&
        items.any((e) => e.category == state.selectedCategory);
    final keepExpanded = state.expandedExerciseId != null &&
        items.any((e) => e.id == state.expandedExerciseId && !e.isDone);

    if (activeSession != null) {
      final elapsed = now.difference(activeSession.startedAt).inSeconds;
      _syncAllDoneTracker(status: HomeStatus.running, exercises: items);
      emit(
        state.copyWith(
          status: HomeStatus.running,
          weekday: weekday,
          dayTitle: dayTitle,
          routineName: routineName,
          activeSessionId: activeSession.id,
          startedAt: activeSession.startedAt,
          elapsedSeconds: elapsed < 0 ? 0 : elapsed,
          startedAtLabel:
              'Started ${_timeFormat.format(activeSession.startedAt)}',
          finishedSummaryLabel: '',
          earlierSessionsLabels: earlierLabels,
          exercises: items,
          availableCategories: sortedCategories,
          availableExercises: availableExercises,
          clearSelectedCategory: !keepCategory,
          clearExpanded: !keepExpanded,
          showAllDonePrompt: false,
          currentStreak: currentStreak,
          longestStreak: longestStreak,
          clearAutoStartedNotice: true,
        ),
      );
      return;
    }

    if (latestFinished != null) {
      final dur = latestFinished.completedAt!.difference(latestFinished.startedAt);
      final summary =
          '${_timeFormat.format(latestFinished.startedAt)} – '
          '${_timeFormat.format(latestFinished.completedAt!)} · '
          '${DurationFormat.formatWorkoutDuration(dur)}';
      emit(
        state.copyWith(
          status: HomeStatus.finished,
          weekday: weekday,
          dayTitle: dayTitle,
          routineName: routineName,
          clearActiveSession: true,
          clearStartedAt: true,
          elapsedSeconds: 0,
          startedAtLabel: '',
          finishedSummaryLabel: summary,
          earlierSessionsLabels: earlierLabels,
          exercises: items,
          availableCategories: sortedCategories,
          availableExercises: availableExercises,
          clearExpanded: true,
          currentStreak: currentStreak,
          longestStreak: longestStreak,
          clearAutoStartedNotice: true,
        ),
      );
      return;
    }

    if (routineDay?.isRestDay == true && !state.isQuickWorkout) {
      emit(
        state.copyWith(
          status: HomeStatus.restDay,
          weekday: weekday,
          dayTitle: dayTitle,
          routineName: routineName,
          clearActiveSession: true,
          clearStartedAt: true,
          elapsedSeconds: 0,
          startedAtLabel: '',
          finishedSummaryLabel: '',
          earlierSessionsLabels: earlierLabels,
          exercises: items,
          availableCategories: sortedCategories,
          availableExercises: availableExercises,
          clearExpanded: true,
          currentStreak: currentStreak,
          longestStreak: longestStreak,
          clearAutoStartedNotice: true,
        ),
      );
      return;
    }

    if (items.isEmpty && !state.isQuickWorkout) {
      emit(
        state.copyWith(
          status: HomeStatus.noRoutine,
          weekday: weekday,
          dayTitle: dayTitle,
          routineName: routineName,
          clearActiveSession: true,
          clearStartedAt: true,
          elapsedSeconds: 0,
          startedAtLabel: '',
          finishedSummaryLabel: '',
          earlierSessionsLabels: earlierLabels,
          exercises: const [],
          availableCategories: sortedCategories,
          availableExercises: availableExercises,
          clearExpanded: true,
          currentStreak: currentStreak,
          longestStreak: longestStreak,
          clearAutoStartedNotice: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: HomeStatus.notStarted,
        weekday: weekday,
        dayTitle: dayTitle,
        routineName: routineName,
        clearActiveSession: true,
        clearStartedAt: true,
        elapsedSeconds: 0,
        startedAtLabel: '',
        finishedSummaryLabel: '',
        earlierSessionsLabels: earlierLabels,
        exercises: items,
        availableCategories: sortedCategories,
        availableExercises: availableExercises,
        clearExpanded: true,
        currentStreak: currentStreak,
        longestStreak: longestStreak,
        clearAutoStartedNotice: true,
      ),
    );
  }

  Future<HomeExerciseItem> _buildExerciseItem({
    required Exercise ex,
    required String categoryName,
    required int targetSets,
    required int? targetReps,
    required DateTime beforeDate,
    String? exerciseLogId,
    bool isDone = false,
    bool isExtra = false,
    bool fromEarlierSession = false,
    List<SetLog> savedSets = const [],
  }) async {
    final lastSets = _workoutRepo == null
        ? const <SetLog>[]
        : await _workoutRepo.getLastExerciseSets(ex.id, before: beforeDate);

    var lastSummary = 'Last: —';
    String? hintPill;

    if (lastSets.isNotEmpty) {
      final summary = formatLoggedExercise(ex.trackingType, lastSets);
      lastSummary = summary == '—' ? 'Last: —' : 'Last: $summary';
      if (ex.trackingType.usesWeight &&
          targetReps != null &&
          targetReps > 0 &&
          lastSets.every((s) => s.reps >= targetReps)) {
        hintPill = '+2.5 kg today';
      }
    }

    final effectivePlanned = targetSets < 1 ? 1 : targetSets;
    final setCount =
        savedSets.isNotEmpty ? savedSets.length : effectivePlanned;
    final isTimedOrCardio = ex.trackingType == TrackingType.setsTime ||
        ex.trackingType == TrackingType.time ||
        ex.trackingType.isCardio;
    final entries = <HomeSetEntry>[];
    for (var i = 0; i < setCount; i++) {
      final setNum = i + 1;
      final last = i < lastSets.length
          ? lastSets[i]
          : (lastSets.isNotEmpty ? lastSets.last : null);
      final saved = i < savedSets.length ? savedSets[i] : null;
      final lastDur = last != null && last.effectiveDurationSec > 0
          ? last.effectiveDurationSec
          : null;
      final lastDist = last != null
          ? (last.distanceM ??
              (!ex.trackingType.usesWeight && last.weightKg > 0
                  ? last.weightKg * 1000.0
                  : null))
          : null;
      final savedDur = saved == null
          ? null
          : (saved.durationSec ??
              (isTimedOrCardio && saved.reps > 0 ? saved.reps : null));
      final savedDist = saved == null
          ? null
          : (saved.distanceM ??
              (!ex.trackingType.usesWeight && saved.weightKg > 0
                  ? saved.weightKg * 1000.0
                  : null));

      entries.add(
        HomeSetEntry(
          setNumber: setNum,
          setLogId: saved?.id,
          lastReps: last?.reps,
          lastWeightKg: last?.weightKg,
          lastDurationSec: lastDur,
          lastDistanceM: lastDist,
          reps: !isTimedOrCardio && saved != null && saved.reps > 0
              ? saved.reps
              : null,
          weightKg: ex.trackingType.usesWeight &&
                  saved != null &&
                  saved.weightKg > 0
              ? saved.weightKg
              : null,
          durationSec: savedDur,
          distanceM: savedDist,
          speedKmh: saved?.speedKmh,
          inclinePct: saved?.inclinePct,
          caloriesKcal: saved?.caloriesKcal,
          level: saved?.level,
          floors: saved?.floors,
          isCompleted: saved?.isCompleted ?? false,
          isExtra: setNum > effectivePlanned,
        ),
      );
    }

    return HomeExerciseItem(
      id: ex.id,
      exerciseLogId: exerciseLogId,
      name: ex.name,
      category: categoryName,
      equipment: ex.equipment,
      trackingType: ex.trackingType,
      defaultDurationSec: ex.defaultDurationSec,
      defaultDistanceM: ex.defaultDistanceM,
      targetText: ex.targetText,
      lastSummary: lastSummary,
      hintPill: hintPill,
      isDone: isDone,
      isExtra: isExtra,
      fromEarlierSession: fromEarlierSession,
      sets: entries,
    );
  }

  Future<void> _closeAllActiveSessions(DateTime now) async {
    final all = await _workoutRepo?.getAllSessions() ?? const <WorkoutSession>[];
    for (final s in all) {
      if (!s.isCompleted) {
        final dur = now.difference(s.startedAt);
        await _workoutRepo?.updateSession(
          s.copyWith(
            completedAt: now,
            durationSeconds: dur.inSeconds < 0 ? 0 : dur.inSeconds,
          ),
        );
      }
    }
  }

  Future<({String sessionId, DateTime startedAt, List<HomeExerciseItem> items})>
      _createActiveSession(List<HomeExerciseItem> currentItems) async {
    final now = _clock();
    await _closeAllActiveSessions(now);
    final sessionId = _uuid.v4();
    final sessionName =
        state.routineName.isNotEmpty ? state.routineName : state.dayTitle;
    final session = WorkoutSession(
      id: sessionId,
      routineDayId: 'day_${now.weekday}',
      name: sessionName,
      startedAt: now,
    );
    await _workoutRepo?.createSession(session);

    final updatedItems = <HomeExerciseItem>[];
    var sortOrder = 0;
    for (final item in currentItems) {
      if (item.fromEarlierSession) {
        updatedItems.add(item);
        continue;
      }
      final exLogId = _uuid.v4();
      await _workoutRepo?.addExerciseLog(
        ExerciseLog(
          id: exLogId,
          sessionId: sessionId,
          exerciseId: item.id,
          sortOrder: sortOrder++,
          isCompleted: item.isDone,
        ),
      );
      final updatedSets = <HomeSetEntry>[];
      final tempItem = item.copyWith(exerciseLogId: exLogId);
      for (final s in item.sets) {
        final setId = _uuid.v4();
        final persistedEntry = s.copyWith(setLogId: setId);
        await _workoutRepo?.addSetLog(
          _toSetLog(tempItem, persistedEntry, now),
        );
        updatedSets.add(persistedEntry);
      }
      updatedItems.add(item.copyWith(exerciseLogId: exLogId, sets: updatedSets));
    }

    return (sessionId: sessionId, startedAt: now, items: updatedItems);
  }

  Future<List<HomeExerciseItem>> _finalizeRunningSetTimers(
    List<HomeExerciseItem> items, {
    String? onlyExerciseId,
  }) async {
    final result = <HomeExerciseItem>[];
    for (final ex in items) {
      final matches = onlyExerciseId == null || ex.id == onlyExerciseId;
      if (!matches || !ex.sets.any((s) => s.isTimerRunning)) {
        result.add(ex);
        continue;
      }
      final nextSets = <HomeSetEntry>[];
      for (final s in ex.sets) {
        if (s.isTimerRunning) {
          final finalizedSet = s.copyWith(
            isTimerRunning: false,
            durationSec:
                s.elapsedTimerSec > 0 ? s.elapsedTimerSec : s.durationSec,
          );
          await _persistSetLog(ex, finalizedSet);
          nextSets.add(finalizedSet);
        } else {
          nextSets.add(s);
        }
      }
      result.add(ex.copyWith(sets: nextSets, clearActiveTimerLabel: true));
    }
    return result;
  }

  Future<void> _onToggleTimer(
    ToggleWorkoutTimer event,
    Emitter<HomeState> emit,
  ) async {
    final now = _clock();
    if (state.status == HomeStatus.running && state.activeSessionId != null) {
      final beforeStreak = await _historyRepo?.getStreak(todayOverride: now);
      final finalizedExercises = await _finalizeRunningSetTimers(
        state.exercises,
      );
      final existing =
          await _workoutRepo?.getSessionById(state.activeSessionId!);
      final startedAt = existing?.startedAt ?? state.startedAt ?? now;
      final duration = now.difference(startedAt);
      if (existing != null) {
        await _workoutRepo?.updateSession(
          existing.copyWith(
            completedAt: now,
            durationSeconds: duration.inSeconds < 0 ? 0 : duration.inSeconds,
          ),
        );
      }
      await _closeAllActiveSessions(now);
      final afterStreak = await _historyRepo?.getStreak(todayOverride: now);
      final weekDays =
          await _historyRepo?.getStreakWeekDays(todayOverride: now) ??
              const <StreakWeekDay>[];
      final prevStreak = beforeStreak?.currentStreak ?? state.currentStreak;
      final nextStreak = afterStreak?.currentStreak ?? prevStreak;
      final bestStreak = afterStreak?.longestStreak ?? state.longestStreak;
      final prevLongest = beforeStreak?.longestStreak ?? state.longestStreak;
      final totalVolumeKg = finalizedExercises
          .where((e) => e.trackingType.usesWeight)
          .fold<double>(
            0,
            (sum, e) =>
                sum +
                e.sets
                    .where((s) => s.isCompleted)
                    .fold<double>(
                      0,
                      (sSum, s) => sSum + (s.reps ?? 0) * (s.weightKg ?? 0),
                    ),
          );
      final celebration = _historyRepo == null
          ? null
          : StreakCelebrationData(
              previousStreak: prevStreak,
              currentStreak: nextStreak,
              longestStreak: bestStreak,
              isNewRecord: nextStreak > prevLongest && nextStreak > 0,
              duration: duration.isNegative ? Duration.zero : duration,
              doneExercises: finalizedExercises.where((e) => e.isDone).length,
              totalExercises: finalizedExercises.length,
              completedSets: finalizedExercises.fold<int>(
                0,
                (sum, e) => sum + e.sets.where((s) => s.isCompleted).length,
              ),
              totalVolumeKg: totalVolumeKg,
              weekDays: weekDays,
            );
      final summary =
          '${_timeFormat.format(startedAt)} – ${_timeFormat.format(now)} · '
          '${DurationFormat.formatWorkoutDuration(duration)}';
      _syncAllDoneTracker(
        status: HomeStatus.finished,
        exercises: finalizedExercises,
      );
      emit(
        state.copyWith(
          status: HomeStatus.finished,
          clearActiveSession: true,
          clearStartedAt: true,
          elapsedSeconds: 0,
          startedAtLabel: '',
          finishedSummaryLabel: summary,
          exercises: finalizedExercises,
          showRestStrip: false,
          showAllDonePrompt: false,
          currentStreak: nextStreak,
          longestStreak: bestStreak,
          streakCelebration: celebration,
          clearAutoStartedNotice: true,
        ),
      );
      return;
    }

    final created = await _createActiveSession(state.exercises);
    _syncAllDoneTracker(
      status: HomeStatus.running,
      exercises: created.items,
    );
    emit(
      state.copyWith(
        status: HomeStatus.running,
        activeSessionId: created.sessionId,
        startedAt: created.startedAt,
        elapsedSeconds: 0,
        startedAtLabel: 'Started ${_timeFormat.format(created.startedAt)}',
        finishedSummaryLabel: '',
        exercises: created.items,
        showAllDonePrompt: false,
        clearAutoStartedNotice: true,
      ),
    );
  }

  Future<void> _onStartNewWorkout(
    StartNewWorkout event,
    Emitter<HomeState> emit,
  ) async {
    final nextEarlier = List<String>.from(state.earlierSessionsLabels);
    if (state.finishedSummaryLabel.isNotEmpty &&
        !nextEarlier.contains(state.finishedSummaryLabel)) {
      nextEarlier.add(state.finishedSummaryLabel);
    }

    final preservedAndPending = <HomeExerciseItem>[
      for (final ex in state.exercises)
        if (ex.isDone || ex.fromEarlierSession)
          ex.copyWith(isDone: true, fromEarlierSession: true)
        else
          HomeExerciseItem(
            id: ex.id,
            name: ex.name,
            category: ex.category,
            equipment: ex.equipment,
            lastSummary: ex.lastSummary,
            hintPill: ex.hintPill,
            activeTimerLabel: ex.activeTimerLabel,
            isDone: false,
            isExtra: ex.isExtra,
            sets: [
              for (final s in ex.sets)
                HomeSetEntry(
                  setNumber: s.setNumber,
                  lastReps: s.lastReps,
                  lastWeightKg: s.lastWeightKg,
                  isExtra: s.isExtra,
                ),
            ],
          ),
    ];

    String? expandId = preservedAndPending
        .where((e) => !e.isDone)
        .firstOrNull
        ?.id;

    if (event.newExerciseId != null) {
      final alreadyExists = preservedAndPending.any(
        (e) => e.id == event.newExerciseId,
      );
      if (!alreadyExists) {
        var newEx = state.availableExercises
            .where((e) => e.id == event.newExerciseId)
            .firstOrNull;
        newEx ??= await _exerciseRepo?.getExerciseById(event.newExerciseId!);
        if (newEx != null && !newEx.isArchived) {
          final categories = state.availableCategories.isNotEmpty
              ? state.availableCategories
              : (await _categoryRepo?.getAllCategories() ?? const []);
          final catName = categories
                  .where((c) => c.id == newEx!.categoryId)
                  .firstOrNull
                  ?.name ??
              'Exercises';
          final newItem = await _buildExerciseItem(
            ex: newEx,
            categoryName: catName,
            targetSets: newEx.defaultSets,
            targetReps: newEx.defaultReps,
            beforeDate: _startOfDay(_clock()),
            isExtra: true,
          );
          preservedAndPending.add(newItem);
          expandId = newEx.id;
        }
      }
    }

    final created = await _createActiveSession(preservedAndPending);
    _syncAllDoneTracker(
      status: HomeStatus.running,
      exercises: created.items,
    );
    emit(
      state.copyWith(
        status: HomeStatus.running,
        activeSessionId: created.sessionId,
        startedAt: created.startedAt,
        elapsedSeconds: 0,
        startedAtLabel: 'Started ${_timeFormat.format(created.startedAt)}',
        finishedSummaryLabel: '',
        earlierSessionsLabels: nextEarlier,
        exercises: created.items,
        expandedExerciseId: expandId,
        clearExpanded: expandId == null,
        showAllDonePrompt: false,
        clearAutoStartedNotice: true,
      ),
    );
  }

  Future<void> _onStartQuickWorkout(
    StartQuickWorkout event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        isQuickWorkout: true,
        status: HomeStatus.notStarted,
        clearExpanded: true,
        clearAutoStartedNotice: true,
      ),
    );
  }

  Future<void> _onLogAnyway(
    LogAnywayOnRestDay event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        isQuickWorkout: true,
        status: HomeStatus.notStarted,
        clearExpanded: true,
        clearAutoStartedNotice: true,
      ),
    );
  }

  void _onTick(TickWorkoutTimer event, Emitter<HomeState> emit) {
    var nextElapsed = state.elapsedSeconds;
    if (state.status == HomeStatus.running && state.startedAt != null) {
      final diff = _clock().difference(state.startedAt!).inSeconds;
      nextElapsed = diff < 0 ? 0 : diff;
    }

    var nextRest = state.restRemainingSeconds;
    var showRest = state.showRestStrip;
    if (showRest && nextRest > 0) {
      nextRest -= 1;
      if (nextRest == 0) showRest = false;
    }

    var triggerAllDonePrompt = false;
    if (state.status == HomeStatus.running &&
        state.totalCount > 0 &&
        state.doneCount == state.totalCount) {
      _allDoneSince ??= _clock();
      if (!_allDonePromptShownForCycle &&
          _clock().difference(_allDoneSince!).inSeconds >=
              AppConstants.allDoneCheckDelaySeconds) {
        _allDonePromptShownForCycle = true;
        triggerAllDonePrompt = true;
      }
    } else {
      _allDoneSince = null;
      _allDonePromptShownForCycle = false;
    }

    var hasRunningSetTimer = false;
    final tickedExercises = [
      for (final ex in state.exercises)
        if (ex.sets.any((s) => s.isTimerRunning))
          () {
            hasRunningSetTimer = true;
            HomeSetEntry? activeSet;
            final updatedSets = [
              for (final s in ex.sets)
                if (s.isTimerRunning)
                  () {
                    final nextSec = s.elapsedTimerSec + 1;
                    final updated = s.copyWith(
                      elapsedTimerSec: nextSec,
                      durationSec: nextSec,
                    );
                    activeSet = updated;
                    return updated;
                  }()
                else
                  s,
            ];
            return ex.copyWith(
              sets: updatedSets,
              activeTimerLabel: activeSet != null
                  ? _formatTimerBadge(activeSet!)
                  : ex.activeTimerLabel,
            );
          }()
        else
          ex,
    ];

    if (nextElapsed != state.elapsedSeconds ||
        nextRest != state.restRemainingSeconds ||
        showRest != state.showRestStrip ||
        hasRunningSetTimer ||
        triggerAllDonePrompt) {
      emit(
        state.copyWith(
          elapsedSeconds: nextElapsed,
          restRemainingSeconds: nextRest,
          showRestStrip: showRest,
          exercises: hasRunningSetTimer ? tickedExercises : state.exercises,
          showAllDonePrompt:
              triggerAllDonePrompt ? true : state.showAllDonePrompt,
          clearAutoStartedNotice: true,
        ),
      );
    }
  }

  void _onToggleAccordion(
    ToggleExerciseAccordion event,
    Emitter<HomeState> emit,
  ) {
    final target =
        state.exercises.where((e) => e.id == event.exerciseId).firstOrNull;
    // Completed exercises stay locked and never open the editable card.
    if (target == null || target.isDone) return;

    if (state.expandedExerciseId == event.exerciseId) {
      emit(state.copyWith(clearExpanded: true, clearAutoStartedNotice: true));
    } else {
      emit(
        state.copyWith(
          expandedExerciseId: event.exerciseId,
          clearAutoStartedNotice: true,
        ),
      );
    }
  }

  void _onToggleDoneView(
    ToggleDoneExerciseView event,
    Emitter<HomeState> emit,
  ) {
    final target =
        state.exercises.where((e) => e.id == event.exerciseId).firstOrNull;
    if (target == null || !target.isDone) return;
    final next = Set<String>.from(state.expandedDoneIds);
    if (!next.add(event.exerciseId)) {
      next.remove(event.exerciseId);
    }
    emit(state.copyWith(expandedDoneIds: next, clearAutoStartedNotice: true));
  }

  bool _canInteractWithSet(List<HomeSetEntry> sets, int setNumber) {
    final target = sets.where((s) => s.setNumber == setNumber).firstOrNull;
    if (target == null || target.isCompleted) return false;
    final currentStep = sets.where((s) => !s.isCompleted).firstOrNull?.setNumber;
    return setNumber == currentStep;
  }

  Future<void> _onToggleSetTimer(
    ToggleSetTimer event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status != HomeStatus.running || state.activeSessionId == null) {
      return;
    }
    final workingItems = state.exercises;

    final targetEx =
        workingItems.where((e) => e.id == event.exerciseId).firstOrNull;
    if (targetEx == null ||
        targetEx.isDone ||
        targetEx.fromEarlierSession ||
        !_canInteractWithSet(targetEx.sets, event.setNumber)) {
      return;
    }
    final targetSet =
        targetEx.sets.where((s) => s.setNumber == event.setNumber).firstOrNull;
    if (targetSet == null) return;
    final willRun = !targetSet.isTimerRunning;

    final updated = [
      for (final ex in workingItems)
        if (ex.id == event.exerciseId)
          () {
            HomeSetEntry? runningSet;
            final nextSets = [
              for (final s in ex.sets)
                if (s.setNumber == event.setNumber)
                  () {
                    final next = s.copyWith(
                      isTimerRunning: willRun,
                      durationSec: (!willRun && s.elapsedTimerSec > 0)
                          ? s.elapsedTimerSec
                          : s.durationSec,
                    );
                    if (willRun) runningSet = next;
                    return next;
                  }()
                else
                  s.copyWith(isTimerRunning: false),
            ];
            return ex.copyWith(
              sets: nextSets,
              activeTimerLabel:
                  runningSet != null ? _formatTimerBadge(runningSet!) : null,
              clearActiveTimerLabel: runningSet == null,
            );
          }()
        else if (willRun && ex.sets.any((s) => s.isTimerRunning))
          ex.copyWith(
            sets: [for (final s in ex.sets) s.copyWith(isTimerRunning: false)],
            clearActiveTimerLabel: true,
          )
        else
          ex,
    ];

    if (!willRun) {
      final ex = updated.firstWhere((e) => e.id == event.exerciseId);
      final s = ex.sets.firstWhere((e) => e.setNumber == event.setNumber);
      await _persistSetLog(ex, s);
    }

    emit(
      state.copyWith(
        exercises: updated,
        clearAutoStartedNotice: true,
      ),
    );
  }

  Future<void> _onToggleSetDone(
    ToggleSetDone event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status != HomeStatus.running || state.activeSessionId == null) {
      return;
    }
    final workingItems = state.exercises;

    final targetEx =
        workingItems.where((e) => e.id == event.exerciseId).firstOrNull;
    if (targetEx == null ||
        targetEx.isDone ||
        targetEx.fromEarlierSession ||
        !_canInteractWithSet(targetEx.sets, event.setNumber)) {
      return;
    }
    final targetSet =
        targetEx.sets.where((s) => s.setNumber == event.setNumber).firstOrNull;
    final willComplete = !(targetSet?.isCompleted ?? false);

    final updated = [
      for (final ex in workingItems)
        if (ex.id == event.exerciseId)
          ex.copyWith(
            clearActiveTimerLabel: willComplete,
            sets: [
              for (final s in ex.sets)
                if (s.setNumber == event.setNumber)
                  s.copyWith(
                    isCompleted: !s.isCompleted,
                    isTimerRunning: willComplete ? false : s.isTimerRunning,
                    reps: willComplete ? (s.reps ?? s.lastReps) : s.reps,
                    weightKg: willComplete
                        ? (s.weightKg ?? s.lastWeightKg)
                        : s.weightKg,
                    durationSec: willComplete
                        ? (s.durationSec ??
                            (s.elapsedTimerSec > 0 ? s.elapsedTimerSec : null) ??
                            s.lastDurationSec ??
                            ex.defaultDurationSec)
                        : s.durationSec,
                    distanceM: willComplete
                        ? (s.distanceM ??
                            s.lastDistanceM ??
                            ex.defaultDistanceM?.toDouble())
                        : s.distanceM,
                  )
                else
                  s,
            ],
          )
        else
          ex,
    ];

    final ex = updated.firstWhere((e) => e.id == event.exerciseId);
    final s = ex.sets.firstWhere((e) => e.setNumber == event.setNumber);
    await _persistSetLog(ex, s);

    emit(
      state.copyWith(
        exercises: updated,
        showRestStrip: willComplete ? true : state.showRestStrip,
        restRemainingSeconds:
            willComplete ? _defaultRestSec() : state.restRemainingSeconds,
        clearAutoStartedNotice: true,
      ),
    );
  }

  Future<void> _onUpdateSetValues(
    UpdateSetValues event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status != HomeStatus.running || state.activeSessionId == null) {
      return;
    }
    final targetEx =
        state.exercises.where((e) => e.id == event.exerciseId).firstOrNull;
    if (targetEx == null ||
        targetEx.isDone ||
        targetEx.fromEarlierSession ||
        !_canInteractWithSet(targetEx.sets, event.setNumber)) {
      return;
    }

    final updated = [
      for (final ex in state.exercises)
        if (ex.id == event.exerciseId)
          ex.copyWith(
            sets: [
              for (final s in ex.sets)
                if (s.setNumber == event.setNumber)
                  s.copyWith(
                    reps: event.reps,
                    clearReps: event.clearReps,
                    weightKg: event.weightKg,
                    clearWeightKg: event.clearWeightKg,
                    durationSec: event.durationSec,
                    clearDurationSec: event.clearDurationSec,
                    elapsedTimerSec:
                        ((event.durationSec != null || event.clearDurationSec) &&
                                !s.isTimerRunning)
                            ? 0
                            : s.elapsedTimerSec,
                    distanceM: event.distanceM,
                    clearDistanceM: event.clearDistanceM,
                    speedKmh: event.speedKmh,
                    clearSpeedKmh: event.clearSpeedKmh,
                    inclinePct: event.inclinePct,
                    clearInclinePct: event.clearInclinePct,
                    caloriesKcal: event.caloriesKcal,
                    clearCaloriesKcal: event.clearCaloriesKcal,
                    level: event.level,
                    clearLevel: event.clearLevel,
                    floors: event.floors,
                    clearFloors: event.clearFloors,
                  )
                else
                  s,
            ],
          )
        else
          ex,
    ];

    final ex = updated.firstWhere((e) => e.id == event.exerciseId);
    final s = ex.sets.firstWhere((e) => e.setNumber == event.setNumber);
    await _persistSetLog(ex, s);

    emit(state.copyWith(exercises: updated, clearAutoStartedNotice: true));
  }

  Future<void> _onAddSet(
    AddSetToExercise event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status != HomeStatus.running || state.activeSessionId == null) {
      return;
    }
    final updated = <HomeExerciseItem>[];
    for (final ex in state.exercises) {
      if (ex.id != event.exerciseId || ex.isDone || ex.fromEarlierSession) {
        updated.add(ex);
        continue;
      }
      final nextNum = ex.sets.length + 1;
      final last = ex.sets.isNotEmpty ? ex.sets.last : null;
      final newSetId = _uuid.v4();
      if (ex.exerciseLogId != null) {
        await _workoutRepo?.addSetLog(
          SetLog(
            id: newSetId,
            exerciseLogId: ex.exerciseLogId!,
            setNumber: nextNum,
            weightKg: 0,
            reps: 0,
          ),
        );
      }
      updated.add(
        ex.copyWith(
          sets: [
            ...ex.sets,
            HomeSetEntry(
              setNumber: nextNum,
              setLogId: newSetId,
              lastReps: last?.lastReps,
              lastWeightKg: last?.lastWeightKg,
              lastDurationSec: last?.lastDurationSec,
              lastDistanceM: last?.lastDistanceM,
              isExtra: true,
            ),
          ],
        ),
      );
    }
    emit(state.copyWith(exercises: updated, clearAutoStartedNotice: true));
  }

  Future<void> _onRemoveSet(
    RemoveSetFromExercise event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status != HomeStatus.running || state.activeSessionId == null) {
      return;
    }
    final updated = <HomeExerciseItem>[];
    for (final ex in state.exercises) {
      if (ex.id != event.exerciseId || ex.isDone || ex.fromEarlierSession) {
        updated.add(ex);
        continue;
      }
      final target = ex.sets
          .where((s) => s.setNumber == event.setNumber)
          .firstOrNull;
      if (target == null ||
          !target.isExtra ||
          target.isCompleted ||
          ex.sets.length <= 1) {
        updated.add(ex);
        continue;
      }
      if (target.setLogId != null) {
        await _workoutRepo?.deleteSetLog(target.setLogId!);
      }
      final remaining = ex.sets
          .where((s) => s.setNumber != event.setNumber)
          .toList();
      final renumbered = <HomeSetEntry>[];
      for (var i = 0; i < remaining.length; i++) {
        final s = remaining[i];
        final newNum = i + 1;
        final shifted = s.copyWith(setNumber: newNum);
        if (s.setNumber != newNum) {
          await _persistSetLog(ex, shifted);
        }
        renumbered.add(shifted);
      }
      updated.add(ex.copyWith(sets: renumbered));
    }
    emit(state.copyWith(exercises: updated, clearAutoStartedNotice: true));
  }

  Future<void> _onMarkDone(
    MarkExerciseDone event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status != HomeStatus.running || state.activeSessionId == null) {
      return;
    }
    final target =
        state.exercises.where((e) => e.id == event.exerciseId).firstOrNull;
    if (target == null || target.isDone || target.fromEarlierSession) return;
    final allSetsDone =
        target.sets.isNotEmpty && target.sets.every((s) => s.isCompleted);
    if (!allSetsDone) return;

    final finalized = await _finalizeRunningSetTimers(
      state.exercises,
      onlyExerciseId: event.exerciseId,
    );

    final updated = [
      for (final ex in finalized)
        if (ex.id == event.exerciseId)
          ex.copyWith(isDone: true, clearActiveTimerLabel: true)
        else
          ex,
    ];
    final ex = updated.firstWhere((e) => e.id == event.exerciseId);
    if (ex.exerciseLogId != null) {
      await _workoutRepo?.updateExerciseLog(
        ExerciseLog(
          id: ex.exerciseLogId!,
          sessionId: state.activeSessionId!,
          exerciseId: ex.id,
          sortOrder: updated.indexOf(ex),
          isCompleted: true,
        ),
      );
    }
    final nextUndone = updated.where((e) => !e.isDone).firstOrNull;
    _syncAllDoneTracker(status: state.status, exercises: updated);
    emit(
      state.copyWith(
        exercises: updated,
        expandedExerciseId: nextUndone?.id,
        clearExpanded: nextUndone == null,
        showRestStrip: false,
        showAllDonePrompt: false,
        clearAutoStartedNotice: true,
      ),
    );
  }

  Future<void> _onAddExtra(
    AddExtraExercise event,
    Emitter<HomeState> emit,
  ) async {
    final alreadyAdded =
        state.exercises.any((e) => e.id == event.exerciseId);
    if (alreadyAdded) {
      emit(
        state.copyWith(
          expandedExerciseId: event.exerciseId,
          clearAutoStartedNotice: true,
        ),
      );
      return;
    }

    var ex = state.availableExercises
        .where((e) => e.id == event.exerciseId)
        .firstOrNull;
    ex ??= await _exerciseRepo?.getExerciseById(event.exerciseId);
    if (ex == null || ex.isArchived) return;

    final categories = state.availableCategories.isNotEmpty
        ? state.availableCategories
        : (await _categoryRepo?.getAllCategories() ?? const []);
    final categoryName = categories
            .where((c) => c.id == ex!.categoryId)
            .firstOrNull
            ?.name ??
        'Exercises';

    String? exLogId;
    if (state.activeSessionId != null) {
      exLogId = _uuid.v4();
      await _workoutRepo?.addExerciseLog(
        ExerciseLog(
          id: exLogId,
          sessionId: state.activeSessionId!,
          exerciseId: ex.id,
          sortOrder: state.exercises.length,
        ),
      );
    }

    var newItem = await _buildExerciseItem(
      ex: ex,
      categoryName: categoryName,
      targetSets: ex.defaultSets,
      targetReps: ex.defaultReps,
      beforeDate: _startOfDay(_clock()),
      exerciseLogId: exLogId,
      isExtra: true,
    );

    if (exLogId != null) {
      final persistedSets = <HomeSetEntry>[];
      for (final s in newItem.sets) {
        final setId = _uuid.v4();
        await _workoutRepo?.addSetLog(
          SetLog(
            id: setId,
            exerciseLogId: exLogId,
            setNumber: s.setNumber,
            weightKg: 0,
            reps: 0,
          ),
        );
        persistedSets.add(s.copyWith(setLogId: setId));
      }
      newItem = newItem.copyWith(sets: persistedSets);
    }

    final nextStatus =
        state.status == HomeStatus.noRoutine ||
                state.status == HomeStatus.restDay
            ? HomeStatus.notStarted
            : state.status;
    final nextExercises = [...state.exercises, newItem];
    _syncAllDoneTracker(status: nextStatus, exercises: nextExercises);

    emit(
      state.copyWith(
        status: nextStatus,
        isQuickWorkout: true,
        exercises: nextExercises,
        expandedExerciseId: ex.id,
        showAllDonePrompt: false,
        clearAutoStartedNotice: true,
      ),
    );
  }

  Future<void> _onRemoveExtra(
    RemoveExtraExercise event,
    Emitter<HomeState> emit,
  ) async {
    final target =
        state.exercises.where((e) => e.id == event.exerciseId).firstOrNull;
    if (target == null || !target.canRemoveExtra) return;

    if (target.exerciseLogId != null) {
      await _workoutRepo?.deleteExerciseLog(target.exerciseLogId!);
    }

    final remaining =
        state.exercises.where((e) => e.id != event.exerciseId).toList();

    if (remaining.isEmpty &&
        state.activeSessionId == null &&
        !state.isWorkoutRunning) {
      emit(
        state.copyWith(
          isQuickWorkout: false,
          exercises: const [],
          clearExpanded: true,
          clearSelectedCategory: true,
          clearAutoStartedNotice: true,
        ),
      );
      add(const LoadHomeWorkout());
      return;
    }

    final keepCategory = state.selectedCategory != null &&
        remaining.any((e) => e.category == state.selectedCategory);
    final noPendingWhileRunning = state.isWorkoutRunning &&
        (remaining.isEmpty || remaining.every((e) => e.isDone));

    if (noPendingWhileRunning) {
      _allDoneSince = _clock();
      _allDonePromptShownForCycle = true;
    } else {
      _syncAllDoneTracker(status: state.status, exercises: remaining);
    }

    emit(
      state.copyWith(
        exercises: remaining,
        clearExpanded: state.expandedExerciseId == event.exerciseId,
        clearSelectedCategory: !keepCategory,
        showAllDonePrompt: noPendingWhileRunning,
        clearAutoStartedNotice: true,
      ),
    );
  }

  void _onDismissAllDonePrompt(
    DismissAllDonePrompt event,
    Emitter<HomeState> emit,
  ) {
    emit(
      state.copyWith(
        showAllDonePrompt: false,
        clearAutoStartedNotice: true,
      ),
    );
  }

  void _onDismissStreakCelebration(
    DismissStreakCelebration event,
    Emitter<HomeState> emit,
  ) {
    emit(
      state.copyWith(
        clearStreakCelebration: true,
        clearAutoStartedNotice: true,
      ),
    );
  }

  void _onAddRest(AddRestSeconds event, Emitter<HomeState> emit) {
    emit(
      state.copyWith(
        restRemainingSeconds: state.restRemainingSeconds + event.seconds,
        clearAutoStartedNotice: true,
      ),
    );
  }

  void _onSkipRest(SkipRestTimer event, Emitter<HomeState> emit) {
    emit(
      state.copyWith(
        showRestStrip: false,
        restRemainingSeconds: 0,
        clearAutoStartedNotice: true,
      ),
    );
  }

  void _onSelectCategoryFilter(
    SelectHomeCategoryFilter event,
    Emitter<HomeState> emit,
  ) {
    if (event.category == null) {
      emit(
        state.copyWith(
          clearSelectedCategory: true,
          clearAutoStartedNotice: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          selectedCategory: event.category,
          clearAutoStartedNotice: true,
        ),
      );
    }
  }
}
