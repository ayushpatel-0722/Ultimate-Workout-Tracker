import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';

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
    return db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
