import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_event.dart';
import 'package:ultimateworkouttracker/features/categories/bloc/categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  CategoriesBloc({
    required CategoryRepository categoryRepository,
    required ExerciseRepository exerciseRepository,
  })  : _categoryRepo = categoryRepository,
        _exerciseRepo = exerciseRepository,
        super(const CategoriesLoading()) {
    on<LoadCategories>(_onLoad);
    on<SearchCategories>(_onSearch);
    on<ExpandCategory>(_onExpand);
    on<CollapseCategory>(_onCollapse);
    on<RefreshCategories>(_onRefresh);
  }

  final CategoryRepository _categoryRepo;
  final ExerciseRepository _exerciseRepo;
  Timer? _searchDebounce;

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  List<CategoryWithCount> _filter(
    List<CategoryWithCount> all,
    String query,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((c) => c.category.name.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _onLoad(
    LoadCategories event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(const CategoriesLoading());
    try {
      final list = await _categoryRepo.getCategoriesWithCount();
      if (list.isEmpty) {
        emit(const CategoriesEmpty());
        return;
      }
      emit(CategoriesLoaded(categories: list, filteredCategories: list));
    } catch (e) {
      emit(CategoriesError(e.toString()));
    }
  }

  Future<void> _onSearch(
    SearchCategories event,
    Emitter<CategoriesState> emit,
  ) async {
    final curr = state;
    if (curr is! CategoriesLoaded) return;

    final completer = Completer<void>();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(AppConstants.searchDebounce, () {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future;
    if (emit.isDone) return;

    final filtered = _filter(curr.categories, event.query);
    final keepExpanded = curr.expandedCategoryId != null &&
        filtered.any((c) => c.category.id == curr.expandedCategoryId);

    emit(
      curr.copyWith(
        query: event.query,
        filteredCategories: filtered,
        clearExpanded: !keepExpanded,
      ),
    );
  }

  Future<void> _onExpand(
    ExpandCategory event,
    Emitter<CategoriesState> emit,
  ) async {
    final curr = state;
    if (curr is! CategoriesLoaded) return;

    if (curr.expandedCategoryId == event.categoryId) {
      emit(curr.copyWith(clearExpanded: true));
      return;
    }

    if (curr.exercisesByCategory.containsKey(event.categoryId)) {
      emit(curr.copyWith(expandedCategoryId: event.categoryId));
      return;
    }

    emit(
      curr.copyWith(
        expandedCategoryId: event.categoryId,
        loadingCategoryId: event.categoryId,
      ),
    );

    try {
      final exercises =
          await _exerciseRepo.getExercisesByCategory(event.categoryId);
      final nextState = state;
      if (nextState is! CategoriesLoaded) return;
      final updatedCache = Map<String, List<Exercise>>.from(
        nextState.exercisesByCategory,
      )..[event.categoryId] = exercises;
      emit(
        nextState.copyWith(
          exercisesByCategory: updatedCache,
          clearLoadingCategory: true,
        ),
      );
    } catch (e) {
      final nextState = state;
      if (nextState is CategoriesLoaded) {
        emit(nextState.copyWith(clearLoadingCategory: true));
      }
    }
  }

  void _onCollapse(
    CollapseCategory event,
    Emitter<CategoriesState> emit,
  ) {
    final curr = state;
    if (curr is CategoriesLoaded) {
      emit(curr.copyWith(clearExpanded: true));
    }
  }

  Future<void> _onRefresh(
    RefreshCategories event,
    Emitter<CategoriesState> emit,
  ) async {
    final curr = state;
    final prevExpanded =
        curr is CategoriesLoaded ? curr.expandedCategoryId : null;
    final prevQuery = curr is CategoriesLoaded ? curr.query : '';

    try {
      final list = await _categoryRepo.getCategoriesWithCount();
      if (list.isEmpty) {
        emit(const CategoriesEmpty());
        return;
      }
      final filtered = _filter(list, prevQuery);
      final expandedStillExists = prevExpanded != null &&
          filtered.any((c) => c.category.id == prevExpanded);

      final cache = <String, List<Exercise>>{};
      if (expandedStillExists) {
        cache[prevExpanded] =
            await _exerciseRepo.getExercisesByCategory(prevExpanded);
      }

      emit(
        CategoriesLoaded(
          categories: list,
          filteredCategories: filtered,
          query: prevQuery,
          expandedCategoryId: expandedStillExists ? prevExpanded : null,
          exercisesByCategory: cache,
        ),
      );
    } catch (e) {
      emit(CategoriesError(e.toString()));
    }
  }
}
