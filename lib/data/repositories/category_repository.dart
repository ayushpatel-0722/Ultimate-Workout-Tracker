import 'package:ultimateworkouttracker/data/dao/category_dao.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';

class CategoryRepository {
  CategoryRepository(this._dao);

  final CategoryDao _dao;

  Future<List<Category>> getAllCategories() => _dao.getAll();

  Future<List<CategoryWithCount>> getCategoriesWithCount() =>
      _dao.getCategoriesWithCount();

  Future<Category?> getCategoryById(String id) => _dao.getById(id);

  Future<void> createCategory(Category category) => _dao.insert(category);

  Future<int> updateCategory(Category category) => _dao.update(category);

  Future<int> deleteCategory(String id) => _dao.delete(id);
}
