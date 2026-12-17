import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/data/models/routine_day.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';

class CategoryGroup extends Equatable {
  const CategoryGroup({
    required this.categoryId,
    required this.categoryName,
    this.categoryIconName,
    required this.exercises,
  });

  final String categoryId;
  final String categoryName;
  final String? categoryIconName;
  final List<RoutineExerciseItem> exercises;

  @override
  List<Object?> get props => [
    categoryId,
    categoryName,
    categoryIconName,
    exercises,
  ];
}

sealed class RoutinesState extends Equatable {
  const RoutinesState();

  @override
  List<Object?> get props => [];
}

final class RoutinesLoading extends RoutinesState {
  const RoutinesLoading();
}

final class RoutinesLoaded extends RoutinesState {
  const RoutinesLoaded({
    required this.selectedWeekday,
    required this.today,
    required this.day,
    required this.allDays,
    required this.dayExerciseCounts,
    required this.groups,
    required this.exerciseCount,
    required this.categoryCount,
    required this.restDayWeekdays,
    this.lastRemoved,
    this.showActiveWorkoutNotice = false,
  });

  final int selectedWeekday;
  final int today;
  final RoutineDay day;
  final List<RoutineDay> allDays;
  final Map<String, int> dayExerciseCounts;
  final List<CategoryGroup> groups;
  final int exerciseCount;
  final int categoryCount;
  final Set<int> restDayWeekdays;
  final RoutineExerciseItem? lastRemoved;
  final bool showActiveWorkoutNotice;

  RoutinesLoaded copyWith({
    int? selectedWeekday,
    int? today,
    RoutineDay? day,
    List<RoutineDay>? allDays,
    Map<String, int>? dayExerciseCounts,
    List<CategoryGroup>? groups,
    int? exerciseCount,
    int? categoryCount,
    Set<int>? restDayWeekdays,
    RoutineExerciseItem? lastRemoved,
    bool clearLastRemoved = false,
    bool? showActiveWorkoutNotice,
  }) {
    return RoutinesLoaded(
      selectedWeekday: selectedWeekday ?? this.selectedWeekday,
      today: today ?? this.today,
      day: day ?? this.day,
      allDays: allDays ?? this.allDays,
      dayExerciseCounts: dayExerciseCounts ?? this.dayExerciseCounts,
      groups: groups ?? this.groups,
      exerciseCount: exerciseCount ?? this.exerciseCount,
      categoryCount: categoryCount ?? this.categoryCount,
      restDayWeekdays: restDayWeekdays ?? this.restDayWeekdays,
      lastRemoved: clearLastRemoved ? null : (lastRemoved ?? this.lastRemoved),
      showActiveWorkoutNotice:
          showActiveWorkoutNotice ?? this.showActiveWorkoutNotice,
    );
  }

  @override
  List<Object?> get props => [
    selectedWeekday,
    today,
    day,
    allDays,
    dayExerciseCounts,
    groups,
    exerciseCount,
    categoryCount,
    restDayWeekdays,
    lastRemoved,
    showActiveWorkoutNotice,
  ];
}

final class RoutinesError extends RoutinesState {
  const RoutinesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
