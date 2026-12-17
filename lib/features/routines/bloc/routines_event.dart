import 'package:equatable/equatable.dart';

sealed class RoutinesEvent extends Equatable {
  const RoutinesEvent();

  @override
  List<Object?> get props => [];
}

final class LoadRoutines extends RoutinesEvent {
  const LoadRoutines({this.initialWeekday});

  final int? initialWeekday;

  @override
  List<Object?> get props => [initialWeekday];
}

final class SelectDay extends RoutinesEvent {
  const SelectDay(this.weekday);

  final int weekday;

  @override
  List<Object?> get props => [weekday];
}

final class RenameDay extends RoutinesEvent {
  const RenameDay(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class ToggleRestDay extends RoutinesEvent {
  const ToggleRestDay(this.isRestDay);

  final bool isRestDay;

  @override
  List<Object?> get props => [isRestDay];
}

final class ReorderExercise extends RoutinesEvent {
  const ReorderExercise({
    required this.categoryId,
    required this.oldIndex,
    required this.newIndex,
  });

  final String categoryId;
  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [categoryId, oldIndex, newIndex];
}

final class RemoveExercise extends RoutinesEvent {
  const RemoveExercise(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class UndoRemove extends RoutinesEvent {
  const UndoRemove();
}

final class ChangeTargetSets extends RoutinesEvent {
  const ChangeTargetSets({required this.id, required this.sets});

  final String id;
  final int sets;

  @override
  List<Object?> get props => [id, sets];
}

final class AddExercises extends RoutinesEvent {
  const AddExercises(this.items);

  final List<({String exerciseId, int sets})> items;

  @override
  List<Object?> get props => [items];
}

final class CopyDayTo extends RoutinesEvent {
  const CopyDayTo(this.weekdays);

  final List<int> weekdays;

  @override
  List<Object?> get props => [weekdays];
}

final class ClearDay extends RoutinesEvent {
  const ClearDay();
}

final class ApplyTemplate extends RoutinesEvent {
  const ApplyTemplate(this.templateId);

  final String templateId;

  @override
  List<Object?> get props => [templateId];
}
