import 'package:equatable/equatable.dart';

/// Logged gym workout session.
class WorkoutSession extends Equatable {
  const WorkoutSession({
    required this.id,
    this.routineDayId,
    required this.name,
    required this.startedAt,
    this.completedAt,
    this.durationSeconds = 0,
    this.notes,
  });

  final String id;
  final String? routineDayId;
  final String name;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int durationSeconds;
  final String? notes;

  bool get isCompleted => completedAt != null;

  factory WorkoutSession.fromMap(Map<String, Object?> map) {
    final completedMs = map['completed_at'] as int?;
    return WorkoutSession(
      id: map['id']! as String,
      routineDayId: map['routine_day_id'] as String?,
      name: map['name']! as String,
      startedAt: DateTime.fromMillisecondsSinceEpoch(map['started_at']! as int),
      completedAt: completedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(completedMs)
          : null,
      durationSeconds: map['duration_seconds']! as int,
      notes: map['notes'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'routine_day_id': routineDayId,
      'name': name,
      'started_at': startedAt.millisecondsSinceEpoch,
      'completed_at': completedAt?.millisecondsSinceEpoch,
      'duration_seconds': durationSeconds,
      'notes': notes,
    };
  }

  WorkoutSession copyWith({
    String? id,
    String? routineDayId,
    String? name,
    DateTime? startedAt,
    DateTime? completedAt,
    int? durationSeconds,
    String? notes,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      routineDayId: routineDayId ?? this.routineDayId,
      name: name ?? this.name,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        routineDayId,
        name,
        startedAt,
        completedAt,
        durationSeconds,
        notes,
      ];
}
