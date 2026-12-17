import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';

class AddExerciseSheetState extends Equatable {
  const AddExerciseSheetState({
    this.isLoading = true,
    this.step = 1,
    this.categories = const [],
    this.categoryCounts = const {},
    this.selectedCategoryId,
    this.exercisesInCategory = const [],
    this.searchQuery = '',
    this.existingExerciseIds = const {},
    this.selectedSetsByExerciseId = const {},
    this.selectedExercisesById = const {},
  });

  final bool isLoading;
  final int step;
  final List<Category> categories;
  final Map<String, int> categoryCounts;
  final String? selectedCategoryId;
  final List<Exercise> exercisesInCategory;
  final String searchQuery;
  final Set<String> existingExerciseIds;
  final Map<String, int> selectedSetsByExerciseId;
  final Map<String, Exercise> selectedExercisesById;

  int get selectedCount => selectedSetsByExerciseId.length;

  Category? get selectedCategory {
    if (selectedCategoryId == null) return null;
    for (final c in categories) {
      if (c.id == selectedCategoryId) return c;
    }
    return null;
  }

  List<Exercise> get filteredExercises {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return exercisesInCategory;
    return exercisesInCategory
        .where((e) => e.name.toLowerCase().contains(q))
        .toList();
  }

  AddExerciseSheetState copyWith({
    bool? isLoading,
    int? step,
    List<Category>? categories,
    Map<String, int>? categoryCounts,
    String? selectedCategoryId,
    List<Exercise>? exercisesInCategory,
    String? searchQuery,
    Set<String>? existingExerciseIds,
    Map<String, int>? selectedSetsByExerciseId,
    Map<String, Exercise>? selectedExercisesById,
  }) {
    return AddExerciseSheetState(
      isLoading: isLoading ?? this.isLoading,
      step: step ?? this.step,
      categories: categories ?? this.categories,
      categoryCounts: categoryCounts ?? this.categoryCounts,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      exercisesInCategory: exercisesInCategory ?? this.exercisesInCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      existingExerciseIds: existingExerciseIds ?? this.existingExerciseIds,
      selectedSetsByExerciseId:
          selectedSetsByExerciseId ?? this.selectedSetsByExerciseId,
      selectedExercisesById:
          selectedExercisesById ?? this.selectedExercisesById,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    step,
    categories,
    categoryCounts,
    selectedCategoryId,
    exercisesInCategory,
    searchQuery,
    existingExerciseIds,
    selectedSetsByExerciseId,
    selectedExercisesById,
  ];
}

class AddExerciseCubit extends Cubit<AddExerciseSheetState> {
  AddExerciseCubit({
    required CategoryRepository categoryRepository,
    required ExerciseRepository exerciseRepository,
    required RoutineRepository routineRepository,
    required Set<String> existingExerciseIds,
  }) : _categoryRepository = categoryRepository,
       _exerciseRepository = exerciseRepository,
       _routineRepository = routineRepository,
       super(AddExerciseSheetState(existingExerciseIds: existingExerciseIds));

  final CategoryRepository _categoryRepository;
  final ExerciseRepository _exerciseRepository;
  final RoutineRepository _routineRepository;

  Timer? _searchDebounce;

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  Future<void> loadCategories() async {
    emit(state.copyWith(isLoading: true));
    final categories = await _categoryRepository.getAllCategories();
    final counts = await _routineRepository.getCategoryExerciseCounts();
    emit(
      state.copyWith(
        isLoading: false,
        categories: categories,
        categoryCounts: counts,
      ),
    );
  }

  Future<void> selectCategory(String categoryId) async {
    emit(
      state.copyWith(
        isLoading: true,
        selectedCategoryId: categoryId,
        step: 2,
        searchQuery: '',
      ),
    );
    final all = await _exerciseRepository.getExercisesByCategory(categoryId);
    final nonArchived = all
        .where((e) => !(e.notes?.toLowerCase().contains('[archived]') ?? false))
        .toList();
    emit(state.copyWith(isLoading: false, exercisesInCategory: nonArchived));
  }

  void goToStep(int step) {
    emit(state.copyWith(step: step));
  }

  void updateSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!isClosed) {
        emit(state.copyWith(searchQuery: query));
      }
    });
  }

  void toggleExercise(Exercise exercise) {
    if (state.existingExerciseIds.contains(exercise.id)) return;

    final nextSets = Map<String, int>.from(state.selectedSetsByExerciseId);
    final nextExercises = Map<String, Exercise>.from(
      state.selectedExercisesById,
    );

    if (nextSets.containsKey(exercise.id)) {
      nextSets.remove(exercise.id);
      nextExercises.remove(exercise.id);
    } else {
      final categoryName = state.selectedCategory?.name ?? '';
      nextSets[exercise.id] = RoutineExerciseItem.inferDefaultSets(
        exercise.name,
        categoryName,
      );
      nextExercises[exercise.id] = exercise;
    }

    emit(
      state.copyWith(
        selectedSetsByExerciseId: nextSets,
        selectedExercisesById: nextExercises,
      ),
    );
  }

  void setExerciseSets(String exerciseId, int sets) {
    if (!state.selectedSetsByExerciseId.containsKey(exerciseId)) return;
    final nextSets = Map<String, int>.from(state.selectedSetsByExerciseId);
    nextSets[exerciseId] = sets.clamp(1, 10);
    emit(state.copyWith(selectedSetsByExerciseId: nextSets));
  }

  Future<void> onExerciseCreated(Exercise exercise) async {
    final categoryId = state.selectedCategoryId;
    if (categoryId != null) {
      final all = await _exerciseRepository.getExercisesByCategory(categoryId);
      final nonArchived = all
          .where(
            (e) => !(e.notes?.toLowerCase().contains('[archived]') ?? false),
          )
          .toList();
      final counts = await _routineRepository.getCategoryExerciseCounts();
      final nextSets = Map<String, int>.from(state.selectedSetsByExerciseId);
      final nextExercises = Map<String, Exercise>.from(
        state.selectedExercisesById,
      );
      nextSets[exercise.id] = RoutineExerciseItem.inferDefaultSets(
        exercise.name,
        state.selectedCategory?.name ?? '',
      );
      nextExercises[exercise.id] = exercise;

      emit(
        state.copyWith(
          exercisesInCategory: nonArchived,
          categoryCounts: counts,
          selectedSetsByExerciseId: nextSets,
          selectedExercisesById: nextExercises,
        ),
      );
    }
  }

  List<({String exerciseId, int sets})> buildResult() {
    return [
      for (final entry in state.selectedSetsByExerciseId.entries)
        (exerciseId: entry.key, sets: entry.value),
    ];
  }
}
