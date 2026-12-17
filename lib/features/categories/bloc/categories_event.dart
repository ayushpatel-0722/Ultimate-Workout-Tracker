import 'package:equatable/equatable.dart';

sealed class CategoriesEvent extends Equatable {
  const CategoriesEvent();

  @override
  List<Object?> get props => [];
}

final class LoadCategories extends CategoriesEvent {
  const LoadCategories();
}

final class SearchCategories extends CategoriesEvent {
  const SearchCategories(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ExpandCategory extends CategoriesEvent {
  const ExpandCategory(this.categoryId);

  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class CollapseCategory extends CategoriesEvent {
  const CollapseCategory();
}

final class RefreshCategories extends CategoriesEvent {
  const RefreshCategories();
}
