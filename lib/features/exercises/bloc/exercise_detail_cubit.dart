import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';

sealed class ExerciseDetailState extends Equatable {
  const ExerciseDetailState();

  @override
  List<Object?> get props => [];
}

final class ExerciseDetailLoading extends ExerciseDetailState {
  const ExerciseDetailLoading();
}

final class ExerciseDetailLoaded extends ExerciseDetailState {
  const ExerciseDetailLoaded({
    required this.exercise,
    required this.categoryName,
    required this.stats,
    required this.progressPoints,
    required this.recentSessions,
    required this.metric,
    required this.range,
    required this.canDelete,
  });

  final Exercise exercise;
  final String categoryName;
  final ExerciseStats stats;
  final List<ProgressPoint> progressPoints;
  final List<ExerciseSessionSummary> recentSessions;
  final ProgressMetric metric;
  final ProgressRange range;
  final bool canDelete;

  @override
  List<Object?> get props => [
    exercise,
    categoryName,
    stats,
    progressPoints,
    recentSessions,
    metric,
    range,
    canDelete,
  ];
}

final class ExerciseDetailError extends ExerciseDetailState {
  const ExerciseDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ExerciseDetailCubit extends Cubit<ExerciseDetailState> {
  ExerciseDetailCubit({
    required ExerciseRepository exerciseRepository,
    required CategoryRepository categoryRepository,
    this.weightUnit = WeightUnit.kg,
  }) : _exerciseRepository = exerciseRepository,
       _categoryRepository = categoryRepository,
       super(const ExerciseDetailLoading());

  final ExerciseRepository _exerciseRepository;
  final CategoryRepository _categoryRepository;
  final WeightUnit weightUnit;

  String? _exerciseId;
  ProgressMetric _metric = ProgressMetric.maxWeight;
  ProgressRange _range = ProgressRange.m3;

  Future<void> load(String exerciseId) async {
    _exerciseId = exerciseId;
    emit(const ExerciseDetailLoading());
    try {
      final ex = await _exerciseRepository.getExerciseById(exerciseId);
      if (ex == null) {
        emit(const ExerciseDetailError('Exercise not found'));
        return;
      }

      if (ex.trackingType.usesWeight) {
        if (_metric == ProgressMetric.duration ||
            _metric == ProgressMetric.distance) {
          _metric = ProgressMetric.maxWeight;
        }
      } else {
        if (_metric != ProgressMetric.duration &&
            _metric != ProgressMetric.distance) {
          _metric = ProgressMetric.duration;
        }
      }

      await _reloadLoaded(ex);
    } catch (e) {
      emit(ExerciseDetailError(e.toString()));
    }
  }

  Future<void> changeMetric(ProgressMetric metric) async {
    final current = state;
    if (current is! ExerciseDetailLoaded) return;
    _metric = metric;
    await _reloadLoaded(current.exercise);
  }

  Future<void> changeRange(ProgressRange range) async {
    final current = state;
    if (current is! ExerciseDetailLoaded) return;
    _range = range;
    await _reloadLoaded(current.exercise);
  }

  Future<void> archive() async {
    final id = _exerciseId;
    if (id == null) return;
    await _exerciseRepository.archiveExercise(id);
    await load(id);
  }

  Future<void> unarchive() async {
    final id = _exerciseId;
    if (id == null) return;
    await _exerciseRepository.unarchiveExercise(id);
    await load(id);
  }

  Future<bool> delete() async {
    final id = _exerciseId;
    if (id == null) return false;
    return _exerciseRepository.deleteIfUnused(id);
  }

  Future<void> _reloadLoaded(Exercise ex) async {
    final category = await _categoryRepository.getCategoryById(ex.categoryId);
    final stats = await _exerciseRepository.getStats(ex, weightUnit);
    final points = await _exerciseRepository.getProgress(
      ex,
      _metric,
      _range,
      weightUnit,
    );
    final sessions = await _exerciseRepository.getRecentSessions(
      ex,
      weightUnit,
    );
    final hasHistory = await _exerciseRepository.hasHistory(ex.id);
    final inRoutine = await _exerciseRepository.isInAnyRoutine(ex.id);

    emit(
      ExerciseDetailLoaded(
        exercise: ex,
        categoryName: category?.name ?? 'Workout',
        stats: stats,
        progressPoints: points,
        recentSessions: sessions,
        metric: _metric,
        range: _range,
        canDelete: ex.isCustom && !hasHistory && !inRoutine,
      ),
    );
  }
}
