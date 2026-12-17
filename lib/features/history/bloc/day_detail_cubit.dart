import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';

sealed class DayDetailState extends Equatable {
  const DayDetailState();

  @override
  List<Object?> get props => [];
}

final class DayDetailLoading extends DayDetailState {
  const DayDetailLoading();
}

final class DayDetailLoaded extends DayDetailState {
  const DayDetailLoaded({
    required this.detail,
    this.sessions = const [],
    this.isEditing = false,
    required this.editedStartedAt,
    required this.editedCompletedAt,
    required this.editedNotes,
    required this.editedExercises,
    this.deletedSetIds = const {},
    this.timeError,
    this.isDirty = false,
    this.isSaving = false,
    this.hasMutations = false,
  });

  final SessionDetail detail;
  final List<SessionDetail> sessions;
  final bool isEditing;
  final DateTime editedStartedAt;
  final DateTime editedCompletedAt;
  final String editedNotes;
  final List<LoggedExercise> editedExercises;
  final Set<String> deletedSetIds;
  final String? timeError;
  final bool isDirty;
  final bool isSaving;
  final bool hasMutations;

  bool get canSave => timeError == null && !isSaving;
  bool get isMultiSession => sessions.length > 1;
  Duration get dayTotalDuration => sessions.fold(
    Duration.zero,
    (sum, s) => sum + s.duration,
  );
  int get dayTotalExercises =>
      sessions.fold<int>(0, (sum, s) => sum + s.exercises.length);
  int get dayTotalSets =>
      sessions.fold<int>(0, (sum, s) => sum + s.totalSets);
  double get dayTotalVolumeKg =>
      sessions.fold<double>(0, (sum, s) => sum + s.totalVolumeKg);
  int get dayTotalCalories =>
      sessions.fold<int>(0, (sum, s) => sum + s.totalCalories);
  int get dayTotalPrCount => sessions.fold<int>(
    0,
    (sum, s) =>
        sum +
        s.exercises.expand((e) => e.sets).where((st) => st.isPr).length,
  );

  DayDetailLoaded copyWith({
    SessionDetail? detail,
    List<SessionDetail>? sessions,
    bool? isEditing,
    DateTime? editedStartedAt,
    DateTime? editedCompletedAt,
    String? editedNotes,
    List<LoggedExercise>? editedExercises,
    Set<String>? deletedSetIds,
    String? timeError,
    bool clearTimeError = false,
    bool? isDirty,
    bool? isSaving,
    bool? hasMutations,
  }) {
    return DayDetailLoaded(
      detail: detail ?? this.detail,
      sessions: sessions ?? this.sessions,
      isEditing: isEditing ?? this.isEditing,
      editedStartedAt: editedStartedAt ?? this.editedStartedAt,
      editedCompletedAt: editedCompletedAt ?? this.editedCompletedAt,
      editedNotes: editedNotes ?? this.editedNotes,
      editedExercises: editedExercises ?? this.editedExercises,
      deletedSetIds: deletedSetIds ?? this.deletedSetIds,
      timeError: clearTimeError ? null : (timeError ?? this.timeError),
      isDirty: isDirty ?? this.isDirty,
      isSaving: isSaving ?? this.isSaving,
      hasMutations: hasMutations ?? this.hasMutations,
    );
  }

  @override
  List<Object?> get props => [
    detail,
    sessions,
    isEditing,
    editedStartedAt,
    editedCompletedAt,
    editedNotes,
    editedExercises,
    deletedSetIds,
    timeError,
    isDirty,
    isSaving,
    hasMutations,
  ];
}

final class DayDetailError extends DayDetailState {
  const DayDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class DayDetailCubit extends Cubit<DayDetailState> {
  DayDetailCubit({required HistoryRepository historyRepository})
    : _historyRepository = historyRepository,
      super(const DayDetailLoading());

  final HistoryRepository _historyRepository;
  String? _sessionId;

  Future<List<SessionDetail>> _loadSiblingSessions(
    SessionDetail primary,
  ) async {
    try {
      final daySummaries = await _historyRepository.getSessionsForDate(
        primary.startedAt,
      );
      if (daySummaries.length <= 1) return [primary];
      final sortedSummaries = List.of(daySummaries)
        ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
      final details = <SessionDetail>[];
      for (final s in sortedSummaries) {
        if (s.id == primary.id) {
          details.add(primary);
        } else {
          final d = await _historyRepository.getSessionDetail(s.id);
          if (d != null) details.add(d);
        }
      }
      if (!details.any((d) => d.id == primary.id)) {
        details.add(primary);
        details.sort((a, b) => a.startedAt.compareTo(b.startedAt));
      }
      return details;
    } catch (_) {
      return [primary];
    }
  }

  Future<void> load(String sessionId, {bool preserveMutations = false}) async {
    final prevMutations = state is DayDetailLoaded
        ? (state as DayDetailLoaded).hasMutations
        : false;
    _sessionId = sessionId;
    emit(const DayDetailLoading());
    try {
      final detail = await _historyRepository.getSessionDetail(sessionId);
      if (detail == null) {
        emit(const DayDetailError('Workout not found'));
        return;
      }
      final allSessions = await _loadSiblingSessions(detail);
      emit(
        DayDetailLoaded(
          detail: detail,
          sessions: allSessions,
          editedStartedAt: detail.startedAt,
          editedCompletedAt: detail.completedAt,
          editedNotes: detail.notes ?? '',
          editedExercises: detail.exercises,
          hasMutations: preserveMutations && prevMutations,
        ),
      );
    } catch (e) {
      emit(DayDetailError(e.toString()));
    }
  }

  Future<void> loadForDate(DateTime date, {String? initialSessionId}) async {
    emit(const DayDetailLoading());
    try {
      final daySummaries = await _historyRepository.getSessionsForDate(date);
      if (daySummaries.isEmpty) {
        emit(const DayDetailError('No workouts found for this date'));
        return;
      }
      final sorted = List.of(daySummaries)
        ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
      final details = <SessionDetail>[];
      for (final s in sorted) {
        final d = await _historyRepository.getSessionDetail(s.id);
        if (d != null) details.add(d);
      }
      if (details.isEmpty) {
        emit(const DayDetailError('Workout not found'));
        return;
      }
      final selected = initialSessionId != null
          ? (details.where((d) => d.id == initialSessionId).firstOrNull ??
                details.first)
          : details.last;
      _sessionId = selected.id;
      emit(
        DayDetailLoaded(
          detail: selected,
          sessions: details,
          editedStartedAt: selected.startedAt,
          editedCompletedAt: selected.completedAt,
          editedNotes: selected.notes ?? '',
          editedExercises: selected.exercises,
        ),
      );
    } catch (e) {
      emit(DayDetailError(e.toString()));
    }
  }

  void selectSession(String sessionId) {
    final current = state;
    if (current is! DayDetailLoaded || current.isEditing) return;
    final match =
        current.sessions.where((s) => s.id == sessionId).firstOrNull;
    if (match == null || match.id == current.detail.id) return;
    _sessionId = match.id;
    emit(
      current.copyWith(
        detail: match,
        isEditing: false,
        editedStartedAt: match.startedAt,
        editedCompletedAt: match.completedAt,
        editedNotes: match.notes ?? '',
        editedExercises: match.exercises,
        deletedSetIds: const {},
        clearTimeError: true,
        isDirty: false,
      ),
    );
  }

  void enterEditMode() {
    final current = state;
    if (current is! DayDetailLoaded) return;
    emit(
      current.copyWith(
        isEditing: true,
        editedStartedAt: current.detail.startedAt,
        editedCompletedAt: current.detail.completedAt,
        editedNotes: current.detail.notes ?? '',
        editedExercises: current.detail.exercises,
        deletedSetIds: const {},
        clearTimeError: true,
        isDirty: false,
      ),
    );
  }

  void cancelEditMode() {
    final current = state;
    if (current is! DayDetailLoaded) return;
    emit(
      current.copyWith(
        isEditing: false,
        editedStartedAt: current.detail.startedAt,
        editedCompletedAt: current.detail.completedAt,
        editedNotes: current.detail.notes ?? '',
        editedExercises: current.detail.exercises,
        deletedSetIds: const {},
        clearTimeError: true,
        isDirty: false,
      ),
    );
  }

  void updateTimes({DateTime? startedAt, DateTime? completedAt}) {
    final current = state;
    if (current is! DayDetailLoaded) return;
    final nextStart = startedAt ?? current.editedStartedAt;
    final nextEnd = completedAt ?? current.editedCompletedAt;
    final invalid = !nextEnd.isAfter(nextStart);
    emit(
      current.copyWith(
        editedStartedAt: nextStart,
        editedCompletedAt: nextEnd,
        timeError: invalid ? 'End time must be after start time' : null,
        clearTimeError: !invalid,
        isDirty: true,
      ),
    );
  }

  void updateNotes(String notes) {
    final current = state;
    if (current is! DayDetailLoaded) return;
    emit(current.copyWith(editedNotes: notes, isDirty: true));
  }

  void updateSet(String exerciseLogId, SetLog updatedSet) {
    final current = state;
    if (current is! DayDetailLoaded) return;
    final nextExercises = [
      for (final ex in current.editedExercises)
        if (ex.exerciseLogId == exerciseLogId)
          LoggedExercise(
            exerciseLogId: ex.exerciseLogId,
            exerciseId: ex.exerciseId,
            exerciseName: ex.exerciseName,
            trackingType: ex.trackingType,
            sortOrder: ex.sortOrder,
            sets: [
              for (final s in ex.sets)
                if (s.setLog.id == updatedSet.id)
                  LoggedSetDetail(setLog: updatedSet, isPr: s.isPr)
                else
                  s,
            ],
          )
        else
          ex,
    ];
    emit(current.copyWith(editedExercises: nextExercises, isDirty: true));
  }

  void deleteSet(String setId) {
    final current = state;
    if (current is! DayDetailLoaded) return;
    final nextDeleted = Set<String>.from(current.deletedSetIds)..add(setId);
    final nextExercises = [
      for (final ex in current.editedExercises)
        LoggedExercise(
          exerciseLogId: ex.exerciseLogId,
          exerciseId: ex.exerciseId,
          exerciseName: ex.exerciseName,
          trackingType: ex.trackingType,
          sortOrder: ex.sortOrder,
          sets: ex.sets.where((s) => s.setLog.id != setId).toList(),
        ),
    ];
    emit(
      current.copyWith(
        editedExercises: nextExercises,
        deletedSetIds: nextDeleted,
        isDirty: true,
      ),
    );
  }

  Future<bool> saveEdits() async {
    final current = state;
    if (current is! DayDetailLoaded) return false;
    if (!current.editedCompletedAt.isAfter(current.editedStartedAt)) {
      emit(current.copyWith(timeError: 'End time must be after start time'));
      return false;
    }

    emit(current.copyWith(isSaving: true));
    await _historyRepository.saveSessionEdits(
      sessionId: current.detail.id,
      startedAt: current.editedStartedAt,
      completedAt: current.editedCompletedAt,
      notes: current.editedNotes,
      exercises: current.editedExercises,
      deletedSetIds: current.deletedSetIds,
    );
    await load(current.detail.id, preserveMutations: true);
    await _historyRepository.getStreak();
    if (state is DayDetailLoaded) {
      emit((state as DayDetailLoaded).copyWith(hasMutations: true));
    }
    return true;
  }

  Future<bool> deleteSession() async {
    final id = _sessionId;
    if (id == null) return false;
    final current = state;
    final remaining = current is DayDetailLoaded
        ? current.sessions.where((s) => s.id != id).toList()
        : const <SessionDetail>[];
    final count = await _historyRepository.deleteSession(id);
    if (count <= 0) return false;
    await _historyRepository.getStreak();
    if (remaining.isNotEmpty) {
      final next = remaining.first;
      _sessionId = next.id;
      emit(
        DayDetailLoaded(
          detail: next,
          sessions: remaining,
          editedStartedAt: next.startedAt,
          editedCompletedAt: next.completedAt,
          editedNotes: next.notes ?? '',
          editedExercises: next.exercises,
          hasMutations: true,
        ),
      );
    }
    return true;
  }
}
