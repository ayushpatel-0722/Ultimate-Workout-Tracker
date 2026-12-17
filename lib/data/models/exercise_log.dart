import 'package:equatable/equatable.dart';

/// Exercise entry inside a [WorkoutSession].
class ExerciseLog extends Equatable {
  const ExerciseLog({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.sortOrder,
    this.notes,
    this.isCompleted = false,
  });

  final String id;
  final String sessionId;
  final String exerciseId;
  final int sortOrder;
  final String? notes;
  final bool isCompleted;

  factory ExerciseLog.fromMap(Map<String, Object?> map) {
    return ExerciseLog(
      id: map['id']! as String,
      sessionId: map['session_id']! as String,
      exerciseId: map['exercise_id']! as String,
      sortOrder: map['sort_order']! as int,
      notes: map['notes'] as String?,
      isCompleted: (map['is_completed']! as int) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'exercise_id': exerciseId,
      'sort_order': sortOrder,
      'notes': notes,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  ExerciseLog copyWith({
    String? id,
    String? sessionId,
    String? exerciseId,
    int? sortOrder,
    String? notes,
    bool? isCompleted,
  }) {
    return ExerciseLog(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        sessionId,
        exerciseId,
        sortOrder,
        notes,
        isCompleted,
      ];
}
