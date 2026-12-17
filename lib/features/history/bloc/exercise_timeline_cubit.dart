import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';

sealed class ExerciseTimelineState extends Equatable {
  const ExerciseTimelineState();

  @override
  List<Object?> get props => [];
}

final class ExerciseTimelineLoading extends ExerciseTimelineState {
  const ExerciseTimelineLoading();
}

final class ExerciseTimelineLoaded extends ExerciseTimelineState {
  const ExerciseTimelineLoaded({
    required this.exercise,
    required this.metric,
    required this.range,
    required this.availableMetrics,
    required this.points,
    required this.sessions,
  });

  final Exercise exercise;
  final TimelineMetric metric;
  final ProgressRange range;
  final List<TimelineMetric> availableMetrics;
  final List<TimelinePoint> points;
  final List<TimelineSession> sessions;

  @override
  List<Object?> get props => [
    exercise,
    metric,
    range,
    availableMetrics,
    points,
    sessions,
  ];
}

final class ExerciseTimelineError extends ExerciseTimelineState {
  const ExerciseTimelineError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ExerciseTimelineCubit extends Cubit<ExerciseTimelineState> {
  ExerciseTimelineCubit({
    required ExerciseRepository exerciseRepository,
    required HistoryRepository historyRepository,
    this.weightUnit = WeightUnit.kg,
  }) : _exerciseRepository = exerciseRepository,
       _historyRepository = historyRepository,
       super(const ExerciseTimelineLoading());

  final ExerciseRepository _exerciseRepository;
  final HistoryRepository _historyRepository;
  final WeightUnit weightUnit;

  TimelineMetric? _metric;
  ProgressRange _range = ProgressRange.m1;

  Future<void> load(String exerciseId) async {
    emit(const ExerciseTimelineLoading());
    try {
      final ex = await _exerciseRepository.getExerciseById(exerciseId);
      if (ex == null) {
        emit(const ExerciseTimelineError('Exercise not found'));
        return;
      }

      _metric ??= _defaultMetricFor(ex.trackingType);
      await _reload(ex);
    } catch (e) {
      emit(ExerciseTimelineError(e.toString()));
    }
  }

  Future<void> changeMetric(TimelineMetric metric) async {
    final current = state;
    if (current is! ExerciseTimelineLoaded) return;
    _metric = metric;
    await _reload(current.exercise);
  }

  Future<void> changeRange(ProgressRange range) async {
    final current = state;
    if (current is! ExerciseTimelineLoaded) return;
    _range = range;
    await _reload(current.exercise);
  }

  TimelineMetric _defaultMetricFor(TrackingType type) {
    if (type.usesWeight) return TimelineMetric.maxWeight;
    if (type == TrackingType.repsOnly) return TimelineMetric.maxReps;
    if (type == TrackingType.setsTime) return TimelineMetric.longestSet;
    return TimelineMetric.duration;
  }

  Future<void> _reload(Exercise ex) async {
    final metric = _metric ?? _defaultMetricFor(ex.trackingType);
    final timeline = await _historyRepository.getExerciseTimeline(
      ex,
      metric,
      _range,
      unit: weightUnit,
    );
    final sessions = await _historyRepository.getExerciseSessions(
      ex,
      unit: weightUnit,
    );
    final available = timeline.availableMetrics.toList();
    final activeMetric = available.contains(metric) ? metric : available.first;

    emit(
      ExerciseTimelineLoaded(
        exercise: ex,
        metric: activeMetric,
        range: _range,
        availableMetrics: available,
        points: timeline.points,
        sessions: sessions,
      ),
    );
  }
}
