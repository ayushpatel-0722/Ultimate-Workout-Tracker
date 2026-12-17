import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_event.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercises_state.dart';

class ExercisesBloc extends Bloc<ExercisesEvent, ExercisesState> {
  ExercisesBloc({
    required ExerciseRepository exerciseRepository,
    required CategoryRepository categoryRepository,
  }) : _exerciseRepository = exerciseRepository,
       _categoryRepository = categoryRepository,
       super(const ExercisesLoading()) {
    on<LoadExercises>(_onLoad);
    on<RefreshExercises>(_onLoad);
    on<SearchExercises>(_onSearch);
    on<FilterByCategory>(_onFilterByCategory);
    on<ToggleShowArchived>(_onToggleShowArchived);
  }

  final ExerciseRepository _exerciseRepository;
  final CategoryRepository _categoryRepository;

  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _showArchived = false;
  Timer? _searchDebounce;

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  Future<void> _onLoad(
    ExercisesEvent event,
    Emitter<ExercisesState> emit,
  ) async {
    await _emitLoaded(emit);
  }

  Future<void> _onSearch(
    SearchExercises event,
    Emitter<ExercisesState> emit,
  ) async {
    _searchQuery = event.query;
    _searchDebounce?.cancel();
    final completer = Completer<void>();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future;
    if (!isClosed) {
      await _emitLoaded(emit);
    }
  }

  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<ExercisesState> emit,
  ) async {
    _selectedCategoryId = event.categoryId;
    await _emitLoaded(emit);
  }

  Future<void> _onToggleShowArchived(
    ToggleShowArchived event,
    Emitter<ExercisesState> emit,
  ) async {
    _showArchived = event.showArchived;
    await _emitLoaded(emit);
  }

  Future<void> _emitLoaded(Emitter<ExercisesState> emit) async {
    try {
      final categories = await _categoryRepository.getAllCategories();
      final allNonArchived = await _exerciseRepository.getAllItems();
      final filtered = await _exerciseRepository.getAllItems(
        categoryId: _selectedCategoryId,
        query: _searchQuery,
        includeArchived: _showArchived,
      );

      final grouped = <String, List<ExerciseListItem>>{};
      final order = <String>[];
      for (final item in filtered) {
        final catId = item.exercise.categoryId;
        if (!grouped.containsKey(catId)) {
          grouped[catId] = [];
          order.add(catId);
        }
        grouped[catId]!.add(item);
      }

      final sections = [
        for (final catId in order)
          ExerciseCategorySection(
            categoryId: catId,
            categoryName: grouped[catId]!.first.categoryName,
            items: grouped[catId]!,
          ),
      ];

      emit(
        ExercisesLoaded(
          categories: categories,
          sections: sections,
          totalNonArchivedCount: allNonArchived.length,
          selectedCategoryId: _selectedCategoryId,
          searchQuery: _searchQuery,
          showArchived: _showArchived,
        ),
      );
    } catch (e) {
      emit(ExercisesError(e.toString()));
    }
  }
}
