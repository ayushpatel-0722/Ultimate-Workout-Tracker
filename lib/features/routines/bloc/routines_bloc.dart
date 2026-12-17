import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/seed/routine_templates.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/workout_repository.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_event.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/routines_state.dart';

class RoutinesBloc extends Bloc<RoutinesEvent, RoutinesState> {
  RoutinesBloc({
    required RoutineRepository routineRepository,
    WorkoutRepository? workoutRepository,
    HistoryRepository? historyRepository,
    int Function()? todayProvider,
  }) : _routineRepository = routineRepository,
       _workoutRepository = workoutRepository,
       _historyRepository = historyRepository,
       _todayProvider = todayProvider ?? (() => DateTime.now().weekday),
       super(const RoutinesLoading()) {
    on<LoadRoutines>(_onLoadRoutines);
    on<SelectDay>(_onSelectDay);
    on<RenameDay>(_onRenameDay);
    on<ToggleRestDay>(_onToggleRestDay);
    on<ReorderExercise>(_onReorderExercise);
    on<RemoveExercise>(_onRemoveExercise);
    on<UndoRemove>(_onUndoRemove);
    on<ChangeTargetSets>(_onChangeTargetSets);
    on<AddExercises>(_onAddExercises);
    on<CopyDayTo>(_onCopyDayTo);
    on<ClearDay>(_onClearDay);
    on<ApplyTemplate>(_onApplyTemplate);
  }

  final RoutineRepository _routineRepository;
  final WorkoutRepository? _workoutRepository;
  final HistoryRepository? _historyRepository;
  final int Function() _todayProvider;

  RoutineExerciseItem? _lastRemoved;
  List<RoutineExerciseItem> _lastClearedItems = const [];
  String? _lastClearedDayId;
  bool _hasShownActiveWorkoutNotice = false;

  Future<void> _onLoadRoutines(
    LoadRoutines event,
    Emitter<RoutinesState> emit,
  ) async {
    try {
      final today = _todayProvider();
      final selectedWeekday = event.initialWeekday ?? today;
      await _emitLoaded(emit, selectedWeekday: selectedWeekday, today: today);
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onSelectDay(
    SelectDay event,
    Emitter<RoutinesState> emit,
  ) async {
    try {
      final today = _todayProvider();
      _lastRemoved = null;
      await _emitLoaded(emit, selectedWeekday: event.weekday, today: today);
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onRenameDay(
    RenameDay event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      final trimmed = event.text.trim();
      final subtitle = trimmed.isEmpty
          ? AppDateUtils.weekdayName(current.selectedWeekday)
          : trimmed;
      await _routineRepository.updateSubtitle(current.day.id, subtitle);
      final notice = await _checkActiveWorkoutNotice(current.selectedWeekday);
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onToggleRestDay(
    ToggleRestDay event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      await _routineRepository.setRestDay(current.day.id, event.isRestDay);
      await _historyRepository?.getStreak();
      final notice = await _checkActiveWorkoutNotice(current.selectedWeekday);
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onReorderExercise(
    ReorderExercise event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      final updatedGroups = <CategoryGroup>[];
      for (final group in current.groups) {
        if (group.categoryId != event.categoryId) {
          updatedGroups.add(group);
          continue;
        }
        final list = List<RoutineExerciseItem>.from(group.exercises);
        var newIndex = event.newIndex;
        if (newIndex > event.oldIndex) newIndex -= 1;
        if (event.oldIndex < 0 ||
            event.oldIndex >= list.length ||
            newIndex < 0 ||
            newIndex >= list.length) {
          updatedGroups.add(group);
          continue;
        }
        final moved = list.removeAt(event.oldIndex);
        list.insert(newIndex, moved);
        updatedGroups.add(
          CategoryGroup(
            categoryId: group.categoryId,
            categoryName: group.categoryName,
            categoryIconName: group.categoryIconName,
            exercises: list,
          ),
        );
      }

      final orderedIds = [
        for (final group in updatedGroups)
          for (final ex in group.exercises) ex.id,
      ];
      await _routineRepository.reorder(current.day.id, orderedIds);
      final notice = await _checkActiveWorkoutNotice(current.selectedWeekday);
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onRemoveExercise(
    RemoveExercise event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      RoutineExerciseItem? removed;
      for (final group in current.groups) {
        for (final ex in group.exercises) {
          if (ex.id == event.id) {
            removed = ex;
            break;
          }
        }
      }
      _lastRemoved = removed;
      _lastClearedItems = const [];
      _lastClearedDayId = null;

      await _routineRepository.removeExerciseFromDay(event.id);
      final notice = await _checkActiveWorkoutNotice(current.selectedWeekday);
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        lastRemoved: removed,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onUndoRemove(
    UndoRemove event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      if (_lastRemoved != null) {
        final item = _lastRemoved!;
        await _routineRepository.restoreExercise(
          RoutineExercise(
            id: item.id,
            routineDayId: item.routineDayId,
            exerciseId: item.exerciseId,
            sortOrder: item.sortOrder,
            targetSets: item.targetSets,
            targetReps: item.targetReps,
            restSeconds: item.restSeconds,
          ),
        );
        _lastRemoved = null;
      } else if (_lastClearedItems.isNotEmpty &&
          _lastClearedDayId == current.day.id) {
        for (final item in _lastClearedItems) {
          await _routineRepository.restoreExercise(
            RoutineExercise(
              id: item.id,
              routineDayId: item.routineDayId,
              exerciseId: item.exerciseId,
              sortOrder: item.sortOrder,
              targetSets: item.targetSets,
              targetReps: item.targetReps,
              restSeconds: item.restSeconds,
            ),
          );
        }
        _lastClearedItems = const [];
        _lastClearedDayId = null;
      }

      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onChangeTargetSets(
    ChangeTargetSets event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      await _routineRepository.updateTargetSets(event.id, event.sets);
      final notice = await _checkActiveWorkoutNotice(current.selectedWeekday);
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onAddExercises(
    AddExercises event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      await _routineRepository.addExercises(current.day.id, event.items);
      final notice = await _checkActiveWorkoutNotice(current.selectedWeekday);
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onCopyDayTo(
    CopyDayTo event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      final targetDayIds = [
        for (final weekday in event.weekdays)
          ...current.allDays
              .where((d) => d.dayOfWeek == weekday)
              .map((d) => d.id),
      ];
      await _routineRepository.copyDay(current.day.id, targetDayIds);
      await _historyRepository?.getStreak();
      final notice = event.weekdays.contains(current.today)
          ? await _checkActiveWorkoutNotice(current.today)
          : false;
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onClearDay(ClearDay event, Emitter<RoutinesState> emit) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      _lastRemoved = null;
      _lastClearedDayId = current.day.id;
      _lastClearedItems = [for (final g in current.groups) ...g.exercises];
      await _routineRepository.clearDay(current.day.id);
      final notice = await _checkActiveWorkoutNotice(current.selectedWeekday);
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<void> _onApplyTemplate(
    ApplyTemplate event,
    Emitter<RoutinesState> emit,
  ) async {
    final current = state;
    if (current is! RoutinesLoaded) return;

    try {
      final template = RoutineTemplates.byId(event.templateId);
      if (template == null) return;
      await _routineRepository.applyTemplate(template);
      await _historyRepository?.getStreak();
      final notice = await _checkActiveWorkoutNotice(current.today);
      await _emitLoaded(
        emit,
        selectedWeekday: current.selectedWeekday,
        today: current.today,
        showActiveWorkoutNotice: notice,
      );
    } catch (e) {
      emit(RoutinesError(e.toString()));
    }
  }

  Future<bool> _checkActiveWorkoutNotice(int editedWeekday) async {
    if (_hasShownActiveWorkoutNotice) return false;
    if (editedWeekday != _todayProvider()) return false;
    final repo = _workoutRepository;
    if (repo == null) return false;
    try {
      final sessions = await repo.getAllSessions();
      final hasRunning = sessions.any((s) => !s.isCompleted);
      if (hasRunning) {
        _hasShownActiveWorkoutNotice = true;
        return true;
      }
    } catch (_) {
      // Ignore if workout table is unavailable.
    }
    return false;
  }

  Future<void> _emitLoaded(
    Emitter<RoutinesState> emit, {
    required int selectedWeekday,
    required int today,
    RoutineExerciseItem? lastRemoved,
    bool showActiveWorkoutNotice = false,
  }) async {
    final allDays = await _routineRepository.getAllRoutineDays();
    final day = allDays.firstWhere(
      (d) => d.dayOfWeek == selectedWeekday,
      orElse: () => allDays.first,
    );
    final items = await _routineRepository.getDayExercises(day.id);
    final dayCounts = await _routineRepository.getDayExerciseCounts();

    // Group exercises by category, preserving lowest sortOrder per category.
    final groupedMap = <String, List<RoutineExerciseItem>>{};
    final groupOrder = <String>[];
    for (final item in items) {
      if (!groupedMap.containsKey(item.categoryId)) {
        groupedMap[item.categoryId] = [];
        groupOrder.add(item.categoryId);
      }
      groupedMap[item.categoryId]!.add(item);
    }

    final groups = <CategoryGroup>[
      for (final catId in groupOrder)
        CategoryGroup(
          categoryId: catId,
          categoryName: groupedMap[catId]!.first.categoryName,
          categoryIconName: groupedMap[catId]!.first.categoryIconName,
          exercises: groupedMap[catId]!,
        ),
    ];

    final restDayWeekdays = {
      for (final d in allDays)
        if (d.isRestDay) d.dayOfWeek,
    };

    emit(
      RoutinesLoaded(
        selectedWeekday: selectedWeekday,
        today: today,
        day: day,
        allDays: allDays,
        dayExerciseCounts: dayCounts,
        groups: groups,
        exerciseCount: items.length,
        categoryCount: groups.length,
        restDayWeekdays: restDayWeekdays,
        lastRemoved: lastRemoved,
        showActiveWorkoutNotice: showActiveWorkoutNotice,
      ),
    );
  }
}
