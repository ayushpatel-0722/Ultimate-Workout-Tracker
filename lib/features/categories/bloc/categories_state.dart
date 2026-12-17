import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';

sealed class CategoriesState extends Equatable {
  const CategoriesState();

  @override
  List<Object?> get props => [];
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesEmpty extends CategoriesState {
  const CategoriesEmpty();
}

final class CategoriesError extends CategoriesState {
  const CategoriesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded({
    required this.categories,
    required this.filteredCategories,
    this.query = '',
    this.expandedCategoryId,
    this.exercisesByCategory = const {},
    this.loadingCategoryId,
  });

  final List<CategoryWithCount> categories;
  final List<CategoryWithCount> filteredCategories;
  final String query;
  final String? expandedCategoryId;
  final Map<String, List<Exercise>> exercisesByCategory;
  final String? loadingCategoryId;

  CategoriesLoaded copyWith({
    List<CategoryWithCount>? categories,
    List<CategoryWithCount>? filteredCategories,
    String? query,
    String? expandedCategoryId,
    bool clearExpanded = false,
    Map<String, List<Exercise>>? exercisesByCategory,
    String? loadingCategoryId,
    bool clearLoadingCategory = false,
  }) {
    return CategoriesLoaded(
      categories: categories ?? this.categories,
      filteredCategories: filteredCategories ?? this.filteredCategories,
      query: query ?? this.query,
      expandedCategoryId: clearExpanded
          ? null
          : (expandedCategoryId ?? this.expandedCategoryId),
      exercisesByCategory: exercisesByCategory ?? this.exercisesByCategory,
      loadingCategoryId: clearLoadingCategory
          ? null
          : (loadingCategoryId ?? this.loadingCategoryId),
    );
  }

  @override
  List<Object?> get props => [
        categories,
        filteredCategories,
        query,
        expandedCategoryId,
        exercisesByCategory,
        loadingCategoryId,
      ];
}
