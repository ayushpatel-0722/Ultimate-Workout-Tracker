import 'package:equatable/equatable.dart';

/// Exercise assigned to a [RoutineDay] with target sets/reps.
class RoutineExercise extends Equatable {
  const RoutineExercise({
    required this.id,
    required this.routineDayId,
    required this.exerciseId,
    required this.sortOrder,
    this.targetSets = 3,
    this.targetReps = 10,
    this.restSeconds,
  });

  final String id;
  final String routineDayId;
  final String exerciseId;
  final int sortOrder;
  final int targetSets;
  final int targetReps;
  final int? restSeconds;

  factory RoutineExercise.fromMap(Map<String, Object?> map) {
    return RoutineExercise(
      id: map['id']! as String,
      routineDayId: map['routine_day_id']! as String,
      exerciseId: map['exercise_id']! as String,
      sortOrder: map['sort_order']! as int,
      targetSets: map['target_sets']! as int,
      targetReps: map['target_reps']! as int,
      restSeconds: map['rest_seconds'] as int?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'routine_day_id': routineDayId,
      'exercise_id': exerciseId,
      'sort_order': sortOrder,
      'target_sets': targetSets,
      'target_reps': targetReps,
      'rest_seconds': restSeconds,
    };
  }

  RoutineExercise copyWith({
    String? id,
    String? routineDayId,
    String? exerciseId,
    int? sortOrder,
    int? targetSets,
    int? targetReps,
    int? restSeconds,
  }) {
    return RoutineExercise(
      id: id ?? this.id,
      routineDayId: routineDayId ?? this.routineDayId,
      exerciseId: exerciseId ?? this.exerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      restSeconds: restSeconds ?? this.restSeconds,
    );
  }

  @override
  List<Object?> get props => [
        id,
        routineDayId,
        exerciseId,
        sortOrder,
        targetSets,
        targetReps,
        restSeconds,
      ];
}
