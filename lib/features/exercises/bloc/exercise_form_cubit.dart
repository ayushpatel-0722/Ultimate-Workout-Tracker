import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:uuid/uuid.dart';

class ExerciseFormState extends Equatable {
  const ExerciseFormState({
    this.isLoading = true,
    this.isEdit = false,
    this.existingExercise,
    this.categories = const [],
    this.name = '',
    this.categoryId,
    this.equipment = 'Barbell',
    this.trackingType = TrackingType.weightReps,
    this.defaultSets = 3,
    this.defaultRepsText = '',
    this.description = '',
    this.nameError,
    this.hasHistory = false,
    this.initialTrackingType,
    this.isDirty = false,
    this.isSaving = false,
  });

  final bool isLoading;
  final bool isEdit;
  final Exercise? existingExercise;
  final List<Category> categories;
  final String name;
  final String? categoryId;
  final String equipment;
  final TrackingType trackingType;
  final int defaultSets;
  final String defaultRepsText;
  final String description;
  final String? nameError;
  final bool hasHistory;
  final TrackingType? initialTrackingType;
  final bool isDirty;
  final bool isSaving;

  bool get isValid {
    final trimmed = name.trim();
    return trimmed.length >= 2 &&
        trimmed.length <= 50 &&
        categoryId != null &&
        nameError == null &&
        !isSaving;
  }

  bool get showTrackingTypeWarning =>
      isEdit &&
      hasHistory &&
      initialTrackingType != null &&
      initialTrackingType != trackingType;

  String get selectedCategoryName {
    for (final c in categories) {
      if (c.id == categoryId) return c.name;
    }
    return '';
  }

  ExerciseFormState copyWith({
    bool? isLoading,
    bool? isEdit,
    Exercise? existingExercise,
    List<Category>? categories,
    String? name,
    String? categoryId,
    String? equipment,
    TrackingType? trackingType,
    int? defaultSets,
    String? defaultRepsText,
    String? description,
    String? nameError,
    bool clearNameError = false,
    bool? hasHistory,
    TrackingType? initialTrackingType,
    bool? isDirty,
    bool? isSaving,
  }) {
    return ExerciseFormState(
      isLoading: isLoading ?? this.isLoading,
      isEdit: isEdit ?? this.isEdit,
      existingExercise: existingExercise ?? this.existingExercise,
      categories: categories ?? this.categories,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      equipment: equipment ?? this.equipment,
      trackingType: trackingType ?? this.trackingType,
      defaultSets: defaultSets ?? this.defaultSets,
      defaultRepsText: defaultRepsText ?? this.defaultRepsText,
      description: description ?? this.description,
      nameError: clearNameError ? null : (nameError ?? this.nameError),
      hasHistory: hasHistory ?? this.hasHistory,
      initialTrackingType: initialTrackingType ?? this.initialTrackingType,
      isDirty: isDirty ?? this.isDirty,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isEdit,
    existingExercise,
    categories,
    name,
    categoryId,
    equipment,
    trackingType,
    defaultSets,
    defaultRepsText,
    description,
    nameError,
    hasHistory,
    initialTrackingType,
    isDirty,
    isSaving,
  ];
}

class ExerciseFormCubit extends Cubit<ExerciseFormState> {
  ExerciseFormCubit({
    required ExerciseRepository exerciseRepository,
    required CategoryRepository categoryRepository,
  }) : _exerciseRepository = exerciseRepository,
       _categoryRepository = categoryRepository,
       super(const ExerciseFormState());

  final ExerciseRepository _exerciseRepository;
  final CategoryRepository _categoryRepository;

  Timer? _nameDebounce;

  @override
  Future<void> close() {
    _nameDebounce?.cancel();
    return super.close();
  }

  Future<void> init({
    String? exerciseId,
    String? initialCategoryId,
    String? initialName,
  }) async {
    emit(state.copyWith(isLoading: true));
    final categories = await _categoryRepository.getAllCategories();

    if (exerciseId != null) {
      final ex = await _exerciseRepository.getExerciseById(exerciseId);
      if (ex != null) {
        final hasHistory = await _exerciseRepository.hasHistory(ex.id);
        emit(
          ExerciseFormState(
            isLoading: false,
            isEdit: true,
            existingExercise: ex,
            categories: categories,
            name: ex.name,
            categoryId: ex.categoryId,
            equipment: ex.equipment,
            trackingType: ex.trackingType,
            defaultSets: ex.defaultSets,
            defaultRepsText: ex.defaultReps?.toString() ?? '',
            description: ex.description ?? '',
            hasHistory: hasHistory,
            initialTrackingType: ex.trackingType,
          ),
        );
        return;
      }
    }

    final defaultCatId =
        initialCategoryId ??
        (categories.isNotEmpty ? categories.first.id : null);
    emit(
      ExerciseFormState(
        isLoading: false,
        categories: categories,
        name: initialName ?? '',
        categoryId: defaultCatId,
      ),
    );
    if (initialName != null && initialName.trim().isNotEmpty) {
      await _validateName(initialName);
    }
  }

  void updateName(String value) {
    emit(state.copyWith(name: value, isDirty: true, clearNameError: true));
    _nameDebounce?.cancel();
    _nameDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!isClosed) {
        _validateName(value);
      }
    });
  }

  Future<void> _validateName(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(nameError: 'Exercise name is required'));
      return;
    }
    if (trimmed.length < 2) {
      emit(state.copyWith(nameError: '2–50 characters'));
      return;
    }
    final catId = state.categoryId;
    if (catId == null) return;

    final exists = await _exerciseRepository.existsByName(
      trimmed,
      catId,
      excludeId: state.existingExercise?.id,
    );
    if (isClosed) return;

    if (exists) {
      emit(
        state.copyWith(
          nameError: 'Name already exists in ${state.selectedCategoryName}',
        ),
      );
    } else {
      emit(state.copyWith(clearNameError: true));
    }
  }

  Future<void> updateCategory(String categoryId) async {
    emit(
      state.copyWith(
        categoryId: categoryId,
        isDirty: true,
        clearNameError: true,
      ),
    );
    if (state.name.trim().isNotEmpty) {
      await _validateName(state.name);
    }
  }

  void updateEquipment(String equipment) {
    emit(state.copyWith(equipment: equipment, isDirty: true));
  }

  void updateTrackingType(TrackingType trackingType) {
    emit(
      state.copyWith(
        trackingType: trackingType,
        defaultSets: trackingType.isSingleBlock ? 1 : state.defaultSets,
        isDirty: true,
      ),
    );
  }

  void updateDefaultSets(int sets) {
    emit(state.copyWith(defaultSets: sets.clamp(1, 10), isDirty: true));
  }

  void updateDefaultReps(String text) {
    emit(state.copyWith(defaultRepsText: text, isDirty: true));
  }

  void updateDescription(String text) {
    emit(state.copyWith(description: text, isDirty: true));
  }

  Future<String?> save() async {
    await _validateName(state.name);
    if (!state.isValid) return null;

    emit(state.copyWith(isSaving: true));
    final now = DateTime.now();
    final parsedReps = int.tryParse(state.defaultRepsText.trim());
    final sets = state.trackingType.isSingleBlock ? 1 : state.defaultSets;

    if (state.isEdit && state.existingExercise != null) {
      final updated = state.existingExercise!.copyWith(
        name: state.name.trim(),
        categoryId: state.categoryId,
        equipment: state.equipment,
        trackingType: state.trackingType,
        defaultSets: sets,
        defaultReps: parsedReps,
        clearDefaultReps: parsedReps == null,
        description: state.description.trim(),
        clearDescription: state.description.trim().isEmpty,
        updatedAt: now,
      );
      await _exerciseRepository.updateExercise(updated);
      emit(state.copyWith(isSaving: false, isDirty: false));
      return updated.id;
    } else {
      final newId = 'ex_${const Uuid().v4()}';
      final created = Exercise(
        id: newId,
        name: state.name.trim(),
        categoryId: state.categoryId!,
        equipment: state.equipment,
        trackingType: state.trackingType,
        defaultSets: sets,
        defaultReps: parsedReps,
        description: state.description.trim().isEmpty
            ? null
            : state.description.trim(),
        isCustom: true,
        createdAt: now,
        updatedAt: now,
      );
      await _exerciseRepository.createExercise(created);
      emit(state.copyWith(isSaving: false, isDirty: false));
      return created.id;
    }
  }

  Future<void> archive() async {
    final id = state.existingExercise?.id;
    if (id == null) return;
    await _exerciseRepository.archiveExercise(id);
  }
}
