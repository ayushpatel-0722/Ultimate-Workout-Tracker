import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';

class HistoryFilterState extends Equatable {
  const HistoryFilterState({
    this.applied = const HistoryFilter(),
    this.draft = const HistoryFilter(),
    this.categories = const [],
    this.matchingCount = 0,
    this.suggestions = const [],
  });

  final HistoryFilter applied;
  final HistoryFilter draft;
  final List<Category> categories;
  final int matchingCount;
  final List<({String id, String name, String categoryName})> suggestions;

  HistoryFilterState copyWith({
    HistoryFilter? applied,
    HistoryFilter? draft,
    List<Category>? categories,
    int? matchingCount,
    List<({String id, String name, String categoryName})>? suggestions,
  }) {
    return HistoryFilterState(
      applied: applied ?? this.applied,
      draft: draft ?? this.draft,
      categories: categories ?? this.categories,
      matchingCount: matchingCount ?? this.matchingCount,
      suggestions: suggestions ?? this.suggestions,
    );
  }

  @override
  List<Object?> get props => [
    applied,
    draft,
    categories,
    matchingCount,
    suggestions,
  ];
}

/// Persists active History filters while the app is open; resets on restart.
class HistoryFilterCubit extends Cubit<HistoryFilterState> {
  HistoryFilterCubit({
    required HistoryRepository historyRepository,
    required CategoryRepository categoryRepository,
  }) : _historyRepository = historyRepository,
       _categoryRepository = categoryRepository,
       super(const HistoryFilterState());

  final HistoryRepository _historyRepository;
  final CategoryRepository _categoryRepository;

  Timer? _countDebounce;

  @override
  Future<void> close() {
    _countDebounce?.cancel();
    return super.close();
  }

  Future<void> openSheet() async {
    final categories = state.categories.isEmpty
        ? await _categoryRepository.getAllCategories()
        : state.categories;
    emit(state.copyWith(draft: state.applied, categories: categories));
    await _refreshCountNow();
  }

  void setDatePreset(HistoryDatePreset? preset) {
    final next = preset == state.draft.datePreset
        ? state.draft.copyWith(
            clearDatePreset: true,
            clearFromDate: true,
            clearToDate: true,
          )
        : state.draft.copyWith(
            datePreset: preset,
            clearFromDate: preset != HistoryDatePreset.custom,
            clearToDate: preset != HistoryDatePreset.custom,
          );
    emit(state.copyWith(draft: next));
    _scheduleCount();
  }

  void setCustomRange(DateTime from, DateTime to) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          datePreset: HistoryDatePreset.custom,
          fromDate: from,
          toDate: to,
        ),
      ),
    );
    _scheduleCount();
  }

  Future<void> searchExerciseAutocomplete(String query) async {
    if (query.trim().isEmpty) {
      emit(
        state.copyWith(
          suggestions: const [],
          draft: state.draft.copyWith(
            clearExerciseId: true,
            clearExerciseName: true,
          ),
        ),
      );
      _scheduleCount();
      return;
    }
    final results = await _historyRepository.searchExerciseNames(query);
    if (!isClosed) {
      emit(state.copyWith(suggestions: results));
    }
  }

  void selectExercise(String id, String name) {
    emit(
      state.copyWith(
        suggestions: const [],
        draft: state.draft.copyWith(exerciseId: id, exerciseName: name),
      ),
    );
    _scheduleCount();
  }

  void toggleCategory(String categoryId) {
    final next = Set<String>.from(state.draft.categoryIds);
    if (next.contains(categoryId)) {
      next.remove(categoryId);
    } else {
      next.add(categoryId);
    }
    emit(state.copyWith(draft: state.draft.copyWith(categoryIds: next)));
    _scheduleCount();
  }

  void toggleTimeOfDay(TimeOfDayFilter tod) {
    final next = Set<TimeOfDayFilter>.from(state.draft.timesOfDay);
    if (next.contains(tod)) {
      next.remove(tod);
    } else {
      next.add(tod);
    }
    emit(state.copyWith(draft: state.draft.copyWith(timesOfDay: next)));
    _scheduleCount();
  }

  void resetDraft() {
    emit(
      state.copyWith(
        draft: HistoryFilter(searchQuery: state.applied.searchQuery),
        suggestions: const [],
      ),
    );
    _scheduleCount();
  }

  HistoryFilter applyDraft() {
    emit(state.copyWith(applied: state.draft));
    return state.draft;
  }

  HistoryFilter clearApplied() {
    final cleared = HistoryFilter(searchQuery: state.applied.searchQuery);
    emit(state.copyWith(applied: cleared, draft: cleared));
    return cleared;
  }

  HistoryFilter removeChip({
    bool date = false,
    bool exercise = false,
    String? categoryId,
    TimeOfDayFilter? tod,
  }) {
    var next = state.applied;
    if (date) {
      next = next.copyWith(
        clearDatePreset: true,
        clearFromDate: true,
        clearToDate: true,
      );
    }
    if (exercise) {
      next = next.copyWith(clearExerciseId: true, clearExerciseName: true);
    }
    if (categoryId != null) {
      final cats = Set<String>.from(next.categoryIds)..remove(categoryId);
      next = next.copyWith(categoryIds: cats);
    }
    if (tod != null) {
      final tods = Set<TimeOfDayFilter>.from(next.timesOfDay)..remove(tod);
      next = next.copyWith(timesOfDay: tods);
    }
    emit(state.copyWith(applied: next, draft: next));
    return next;
  }

  void _scheduleCount() {
    _countDebounce?.cancel();
    _countDebounce = Timer(const Duration(milliseconds: 200), () {
      if (!isClosed) _refreshCountNow();
    });
  }

  Future<void> _refreshCountNow() async {
    final count = await _historyRepository.countSessions(state.draft);
    if (!isClosed) {
      emit(state.copyWith(matchingCount: count));
    }
  }
}
