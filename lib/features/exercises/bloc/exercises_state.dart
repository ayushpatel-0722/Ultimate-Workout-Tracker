import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';

class ExerciseCategorySection extends Equatable {
  const ExerciseCategorySection({
    required this.categoryId,
    required this.categoryName,
    required this.items,
  });

  final String categoryId;
  final String categoryName;
  final List<ExerciseListItem> items;

  @override
  List<Object?> get props => [categoryId, categoryName, items];
}

sealed class ExercisesState extends Equatable {
  const ExercisesState();

  @override
  List<Object?> get props => [];
}

final class ExercisesLoading extends ExercisesState {
  const ExercisesLoading();
}

final class ExercisesLoaded extends ExercisesState {
  const ExercisesLoaded({
    required this.categories,
    required this.sections,
    required this.totalNonArchivedCount,
    this.selectedCategoryId,
    this.searchQuery = '',
    this.showArchived = false,
  });

  final List<Category> categories;
  final List<ExerciseCategorySection> sections;
  final int totalNonArchivedCount;
  final String? selectedCategoryId;
  final String searchQuery;
  final bool showArchived;

  @override
  List<Object?> get props => [
    categories,
    sections,
    totalNonArchivedCount,
    selectedCategoryId,
    searchQuery,
    showArchived,
  ];
}

final class ExercisesError extends ExercisesState {
  const ExercisesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
