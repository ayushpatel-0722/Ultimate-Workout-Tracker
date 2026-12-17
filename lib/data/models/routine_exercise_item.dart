import 'package:equatable/equatable.dart';

/// View model joining `routine_exercises` with `exercises` and `categories`.
class RoutineExerciseItem extends Equatable {
  const RoutineExerciseItem({
    required this.id,
    required this.routineDayId,
    required this.exerciseId,
    required this.sortOrder,
    required this.targetSets,
    required this.targetReps,
    this.restSeconds,
    required this.exerciseName,
    required this.categoryId,
    required this.categoryName,
    this.categoryIconName,
    this.exerciseNotes,
  });

  final String id;
  final String routineDayId;
  final String exerciseId;
  final int sortOrder;
  final int targetSets;
  final int targetReps;
  final int? restSeconds;
  final String exerciseName;
  final String categoryId;
  final String categoryName;
  final String? categoryIconName;
  final String? exerciseNotes;

  bool get isArchived =>
      exerciseNotes?.toLowerCase().contains('[archived]') ?? false;

  String get equipment => inferEquipment(exerciseName);

  String get trackingType => inferTrackingType(exerciseName, categoryName);

  bool get isTimed =>
      exerciseName.toLowerCase().contains('plank') ||
      categoryName.toLowerCase() == 'cardio';

  /// Subtitle line shown under the exercise name in Manage Routines.
  String get subtitleLine {
    if (exerciseName.toLowerCase().contains('plank')) {
      return '$equipment · 60 s target';
    }
    return '$equipment · $trackingType';
  }

  static String inferEquipment(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('cable') ||
        lower.contains('lat pulldown') ||
        lower.contains('face pull')) {
      return 'Cable';
    }
    if (lower.contains('dumbbell') ||
        lower.contains('hammer curl') ||
        lower.contains('farmer')) {
      return 'Dumbbell';
    }
    if (lower.contains('ez-bar')) return 'EZ-Bar';
    if (lower.contains('kettlebell')) return 'Kettlebell';
    if (lower.contains('leg press') ||
        lower.contains('leg extension') ||
        lower.contains('leg curl') ||
        lower.contains('treadmill') ||
        lower.contains('rowing') ||
        lower.contains('calf raise')) {
      return 'Machine';
    }
    if (lower.contains('push-up') ||
        lower.contains('pull-up') ||
        lower.contains('dips') ||
        lower.contains('plank') ||
        lower.contains('hanging leg raise') ||
        lower.contains('bulgarian')) {
      return 'Bodyweight';
    }
    return 'Barbell';
  }

  static String inferTrackingType(String name, String category) {
    final lower = name.toLowerCase();
    if (category.toLowerCase() == 'cardio') return 'Time + Distance';
    if (lower.contains('plank')) return 'Duration';
    return 'Weight + Reps';
  }

  static int inferDefaultSets(String name, String category) {
    final lower = name.toLowerCase();
    if (category.toLowerCase() == 'cardio') return 1;
    if (lower.contains('squat') ||
        lower.contains('deadlift') ||
        lower.contains('bench press') ||
        lower.contains('barbell row')) {
      return 4;
    }
    return 3;
  }

  factory RoutineExerciseItem.fromMap(Map<String, Object?> map) {
    return RoutineExerciseItem(
      id: map['id']! as String,
      routineDayId: map['routine_day_id']! as String,
      exerciseId: map['exercise_id']! as String,
      sortOrder: map['sort_order']! as int,
      targetSets: map['target_sets']! as int,
      targetReps: map['target_reps']! as int,
      restSeconds: map['rest_seconds'] as int?,
      exerciseName: map['exercise_name']! as String,
      categoryId: map['category_id']! as String,
      categoryName: map['category_name']! as String,
      categoryIconName: map['category_icon_name'] as String?,
      exerciseNotes: map['exercise_notes'] as String?,
    );
  }

  RoutineExerciseItem copyWith({
    String? id,
    String? routineDayId,
    String? exerciseId,
    int? sortOrder,
    int? targetSets,
    int? targetReps,
    int? restSeconds,
    String? exerciseName,
    String? categoryId,
    String? categoryName,
    String? categoryIconName,
    String? exerciseNotes,
  }) {
    return RoutineExerciseItem(
      id: id ?? this.id,
      routineDayId: routineDayId ?? this.routineDayId,
      exerciseId: exerciseId ?? this.exerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      restSeconds: restSeconds ?? this.restSeconds,
      exerciseName: exerciseName ?? this.exerciseName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIconName: categoryIconName ?? this.categoryIconName,
      exerciseNotes: exerciseNotes ?? this.exerciseNotes,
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
    exerciseName,
    categoryId,
    categoryName,
    categoryIconName,
    exerciseNotes,
  ];
}
