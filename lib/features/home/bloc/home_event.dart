import 'package:equatable/equatable.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

final class LoadHomeWorkout extends HomeEvent {
  const LoadHomeWorkout();
}

final class ToggleWorkoutTimer extends HomeEvent {
  const ToggleWorkoutTimer();
}

final class StartNewWorkout extends HomeEvent {
  const StartNewWorkout({this.newExerciseId});

  final String? newExerciseId;

  @override
  List<Object?> get props => [newExerciseId];
}

final class StartQuickWorkout extends HomeEvent {
  const StartQuickWorkout();
}

final class LogAnywayOnRestDay extends HomeEvent {
  const LogAnywayOnRestDay();
}

final class TickWorkoutTimer extends HomeEvent {
  const TickWorkoutTimer();
}

final class ToggleExerciseAccordion extends HomeEvent {
  const ToggleExerciseAccordion(this.exerciseId);

  final String exerciseId;

  @override
  List<Object?> get props => [exerciseId];
}

final class ToggleDoneExerciseView extends HomeEvent {
  const ToggleDoneExerciseView(this.exerciseId);

  final String exerciseId;

  @override
  List<Object?> get props => [exerciseId];
}

final class ToggleSetDone extends HomeEvent {
  const ToggleSetDone({required this.exerciseId, required this.setNumber});

  final String exerciseId;
  final int setNumber;

  @override
  List<Object?> get props => [exerciseId, setNumber];
}

final class ToggleSetTimer extends HomeEvent {
  const ToggleSetTimer({required this.exerciseId, required this.setNumber});

  final String exerciseId;
  final int setNumber;

  @override
  List<Object?> get props => [exerciseId, setNumber];
}

final class UpdateSetValues extends HomeEvent {
  const UpdateSetValues({
    required this.exerciseId,
    required this.setNumber,
    this.reps,
    this.clearReps = false,
    this.weightKg,
    this.clearWeightKg = false,
    this.durationSec,
    this.clearDurationSec = false,
    this.distanceM,
    this.clearDistanceM = false,
    this.speedKmh,
    this.clearSpeedKmh = false,
    this.inclinePct,
    this.clearInclinePct = false,
    this.caloriesKcal,
    this.clearCaloriesKcal = false,
    this.level,
    this.clearLevel = false,
    this.floors,
    this.clearFloors = false,
  });

  final String exerciseId;
  final int setNumber;
  final int? reps;
  final bool clearReps;
  final double? weightKg;
  final bool clearWeightKg;
  final int? durationSec;
  final bool clearDurationSec;
  final double? distanceM;
  final bool clearDistanceM;
  final double? speedKmh;
  final bool clearSpeedKmh;
  final double? inclinePct;
  final bool clearInclinePct;
  final int? caloriesKcal;
  final bool clearCaloriesKcal;
  final int? level;
  final bool clearLevel;
  final int? floors;
  final bool clearFloors;

  @override
  List<Object?> get props => [
        exerciseId,
        setNumber,
        reps,
        clearReps,
        weightKg,
        clearWeightKg,
        durationSec,
        clearDurationSec,
        distanceM,
        clearDistanceM,
        speedKmh,
        clearSpeedKmh,
        inclinePct,
        clearInclinePct,
        caloriesKcal,
        clearCaloriesKcal,
        level,
        clearLevel,
        floors,
        clearFloors,
      ];
}

final class AddSetToExercise extends HomeEvent {
  const AddSetToExercise(this.exerciseId);

  final String exerciseId;

  @override
  List<Object?> get props => [exerciseId];
}

final class RemoveSetFromExercise extends HomeEvent {
  const RemoveSetFromExercise({
    required this.exerciseId,
    required this.setNumber,
  });

  final String exerciseId;
  final int setNumber;

  @override
  List<Object?> get props => [exerciseId, setNumber];
}

final class MarkExerciseDone extends HomeEvent {
  const MarkExerciseDone(this.exerciseId);

  final String exerciseId;

  @override
  List<Object?> get props => [exerciseId];
}

final class AddExtraExercise extends HomeEvent {
  const AddExtraExercise({required this.exerciseId});

  final String exerciseId;

  @override
  List<Object?> get props => [exerciseId];
}

final class RemoveExtraExercise extends HomeEvent {
  const RemoveExtraExercise(this.exerciseId);

  final String exerciseId;

  @override
  List<Object?> get props => [exerciseId];
}

final class AddRestSeconds extends HomeEvent {
  const AddRestSeconds(this.seconds);

  final int seconds;

  @override
  List<Object?> get props => [seconds];
}

final class SkipRestTimer extends HomeEvent {
  const SkipRestTimer();
}

final class SelectHomeCategoryFilter extends HomeEvent {
  const SelectHomeCategoryFilter(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

final class DismissAllDonePrompt extends HomeEvent {
  const DismissAllDonePrompt();
}

final class DismissStreakCelebration extends HomeEvent {
  const DismissStreakCelebration();
}
