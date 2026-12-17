import 'package:equatable/equatable.dart';

sealed class ExercisesEvent extends Equatable {
  const ExercisesEvent();

  @override
  List<Object?> get props => [];
}

final class LoadExercises extends ExercisesEvent {
  const LoadExercises();
}

final class SearchExercises extends ExercisesEvent {
  const SearchExercises(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class FilterByCategory extends ExercisesEvent {
  const FilterByCategory(this.categoryId);

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class ToggleShowArchived extends ExercisesEvent {
  const ToggleShowArchived(this.showArchived);

  final bool showArchived;

  @override
  List<Object?> get props => [showArchived];
}

final class RefreshExercises extends ExercisesEvent {
  const RefreshExercises();
}
