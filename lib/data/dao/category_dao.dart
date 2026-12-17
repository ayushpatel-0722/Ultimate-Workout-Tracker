import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';

/// Data access object for the `categories` table.
class CategoryDao {
  CategoryDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<Category>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'categories',
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(Category.fromMap).toList();
  }

  /// Returns all categories in `sort_order` with non-archived exercise counts.
  Future<List<CategoryWithCount>> getCategoriesWithCount() async {
    final db = await _appDatabase.database;
    final catRows = await db.query(
      'categories',
      orderBy: 'sort_order ASC, name ASC',
    );
    final exRows = await db.query('exercises');
    final counts = <String, int>{};
    for (final row in exRows) {
      final ex = Exercise.fromMap(row);
      if (!ex.isArchived) {
        counts[ex.categoryId] = (counts[ex.categoryId] ?? 0) + 1;
      }
    }
    return [
      for (final row in catRows)
        CategoryWithCount(
          category: Category.fromMap(row),
          exerciseCount: counts[row['id']! as String] ?? 0,
        ),
    ];
  }

  Future<Category?> getById(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Category.fromMap(rows.first);
  }

  Future<void> insert(Category category) async {
    final db = await _appDatabase.database;
    await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> update(Category category) async {
    final db = await _appDatabase.database;
    return db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> delete(String id) async {
    final db = await _appDatabase.database;
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
