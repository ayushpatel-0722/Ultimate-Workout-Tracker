import 'package:equatable/equatable.dart';

/// Individual set logged within an [ExerciseLog]. Weight is stored in kg.
/// Optional cardio/timed fields are carried in memory and persisted via
/// `exercise_logs.notes` metadata so the `set_logs` schema stays unchanged.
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
    this.durationSec,
    this.distanceM,
    this.speedKmh,
    this.inclinePct,
    this.caloriesKcal,
    this.level,
    this.floors,
  });

  final String id;
  final String exerciseLogId;
  final int setNumber;
  final double weightKg;
  final int reps;
  final bool isWarmup;
  final bool isCompleted;
  final DateTime? completedAt;

  final int? durationSec;
  final double? distanceM;
  final double? speedKmh;
  final double? inclinePct;
  final int? caloriesKcal;
  final int? level;
  final int? floors;

  int get effectiveDurationSec => durationSec ?? reps;

  double get effectiveDistanceKm =>
      distanceM != null ? distanceM! / 1000.0 : weightKg;

  bool get isEmpty =>
      weightKg <= 0 &&
      reps <= 0 &&
      (durationSec == null || durationSec! <= 0) &&
      (distanceM == null || distanceM! <= 0);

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

  Map<String, dynamic> toExtraMeta() {
    return {
      if (durationSec != null) 'duration_sec': durationSec,
      if (distanceM != null) 'distance_m': distanceM,
      if (speedKmh != null) 'speed_kmh': speedKmh,
      if (inclinePct != null) 'incline_pct': inclinePct,
      if (caloriesKcal != null) 'calories_kcal': caloriesKcal,
      if (level != null) 'level': level,
      if (floors != null) 'floors': floors,
    };
  }

  SetLog withExtraMeta(Map<String, dynamic>? meta) {
    if (meta == null) return this;
    return copyWith(
      durationSec: meta['duration_sec'] as int?,
      distanceM: (meta['distance_m'] as num?)?.toDouble(),
      speedKmh: (meta['speed_kmh'] as num?)?.toDouble(),
      inclinePct: (meta['incline_pct'] as num?)?.toDouble(),
      caloriesKcal: meta['calories_kcal'] as int?,
      level: meta['level'] as int?,
      floors: meta['floors'] as int?,
    );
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
    int? durationSec,
    double? distanceM,
    double? speedKmh,
    double? inclinePct,
    int? caloriesKcal,
    int? level,
    int? floors,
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
      durationSec: durationSec ?? this.durationSec,
      distanceM: distanceM ?? this.distanceM,
      speedKmh: speedKmh ?? this.speedKmh,
      inclinePct: inclinePct ?? this.inclinePct,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      level: level ?? this.level,
      floors: floors ?? this.floors,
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
    durationSec,
    distanceM,
    speedKmh,
    inclinePct,
    caloriesKcal,
    level,
    floors,
  ];
}
