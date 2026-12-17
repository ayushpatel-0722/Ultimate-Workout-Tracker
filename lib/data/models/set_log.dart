import 'package:equatable/equatable.dart';

/// Individual set logged within an [ExerciseLog]. Weight is stored in kg.
class SetLog extends Equatable {
  const SetLog({
    required this.id,
    required this.exerciseLogId,
    required this.setNumber,
    required this.weightKg,
    required this.reps,
    this.isWarmup = false,
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  final String exerciseLogId;
  final int setNumber;
  final double weightKg;
  final int reps;
  final bool isWarmup;
  final bool isCompleted;
  final DateTime? completedAt;

  factory SetLog.fromMap(Map<String, Object?> map) {
    final completedMs = map['completed_at'] as int?;
    return SetLog(
      id: map['id']! as String,
      exerciseLogId: map['exercise_log_id']! as String,
      setNumber: map['set_number']! as int,
      weightKg: (map['weight_kg']! as num).toDouble(),
      reps: map['reps']! as int,
      isWarmup: (map['is_warmup']! as int) == 1,
      isCompleted: (map['is_completed']! as int) == 1,
      completedAt: completedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(completedMs)
          : null,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'exercise_log_id': exerciseLogId,
      'set_number': setNumber,
      'weight_kg': weightKg,
      'reps': reps,
      'is_warmup': isWarmup ? 1 : 0,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.millisecondsSinceEpoch,
    };
  }

  SetLog copyWith({
    String? id,
    String? exerciseLogId,
    int? setNumber,
    double? weightKg,
    int? reps,
    bool? isWarmup,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return SetLog(
      id: id ?? this.id,
      exerciseLogId: exerciseLogId ?? this.exerciseLogId,
      setNumber: setNumber ?? this.setNumber,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      isWarmup: isWarmup ?? this.isWarmup,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        exerciseLogId,
        setNumber,
        weightKg,
        reps,
        isWarmup,
        isCompleted,
        completedAt,
      ];
}
