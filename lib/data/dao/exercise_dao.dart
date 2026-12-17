import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';

/// Data access object for the `exercises` table.
class ExerciseDao {
  ExerciseDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<Exercise>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query('exercises', orderBy: 'LOWER(name) ASC');
    return rows.map(Exercise.fromMap).toList();
  }

  /// Joins `exercises` with `categories`, ordered by `category.sort_order`,
  /// then case-insensitive `exercise.name`.
  Future<List<ExerciseListItem>> getAllItems({
    String? categoryId,
    String? query,
    bool includeArchived = false,
  }) async {
    final db = await _appDatabase.database;
    final whereParts = <String>[];
    final args = <Object?>[];

    if (categoryId != null && categoryId.isNotEmpty) {
      whereParts.add('e.category_id = ?');
      args.add(categoryId);
    }
    if (query != null && query.trim().isNotEmpty) {
      whereParts.add('LOWER(e.name) LIKE ?');
      args.add('%${query.trim().toLowerCase()}%');
    }

    final whereClause = whereParts.isEmpty
        ? ''
        : 'WHERE ${whereParts.join(' AND ')}';

    final rows = await db.rawQuery('''
      SELECT
        e.*,
        c.name AS category_name,
        c.sort_order AS category_sort_order
      FROM exercises e
      INNER JOIN categories c ON c.id = e.category_id
      $whereClause
      ORDER BY c.sort_order ASC, LOWER(e.name) ASC
      ''', args);

    final items = <ExerciseListItem>[];
    for (final row in rows) {
      final ex = Exercise.fromMap(row);
      if (!includeArchived && ex.isArchived) continue;
      items.add(
        ExerciseListItem(
          exercise: ex,
          categoryName: row['category_name']! as String,
          categorySortOrder: row['category_sort_order']! as int,
        ),
      );
    }
    return items;
  }

  Future<List<Exercise>> getByCategory(
    String categoryId, {
    bool includeArchived = false,
  }) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'exercises',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'LOWER(name) ASC',
    );
    final list = rows.map(Exercise.fromMap);
    return (includeArchived ? list : list.where((e) => !e.isArchived)).toList();
  }

  Future<Exercise?> getById(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Exercise.fromMap(rows.first);
  }

  Future<void> insert(Exercise exercise) async {
    final db = await _appDatabase.database;
    await db.insert(
      'exercises',
      exercise.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> update(Exercise exercise) async {
    final db = await _appDatabase.database;
    return db.update(
      'exercises',
      exercise.toMap(),
      where: 'id = ?',
      whereArgs: [exercise.id],
    );
  }

  Future<void> archive(String id) async {
    final existing = await getById(id);
    if (existing == null) return;
    await update(
      existing.copyWith(isArchived: true, updatedAt: DateTime.now()),
    );
  }

  Future<void> unarchive(String id) async {
    final existing = await getById(id);
    if (existing == null) return;
    await update(
      existing.copyWith(isArchived: false, updatedAt: DateTime.now()),
    );
  }

  /// Case-insensitive, trimmed uniqueness check within [categoryId].
  Future<bool> existsByName(
    String name,
    String categoryId, {
    String? excludeId,
  }) async {
    final db = await _appDatabase.database;
    final trimmed = name.trim().toLowerCase();
    if (trimmed.isEmpty) return false;

    final args = <Object?>[trimmed, categoryId];
    var where = 'LOWER(TRIM(name)) = ? AND category_id = ?';
    if (excludeId != null) {
      where += ' AND id != ?';
      args.add(excludeId);
    }

    final rows = await db.query(
      'exercises',
      columns: ['id'],
      where: where,
      whereArgs: args,
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<bool> hasHistory(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'exercise_logs',
      columns: ['id'],
      where: 'exercise_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<bool> isInAnyRoutine(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'routine_exercises',
      columns: ['id'],
      where: 'exercise_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Deletes [id] only if it is a custom exercise with no history AND not in
  /// any routine. Returns `true` if deleted.
  Future<bool> deleteIfUnused(String id) async {
    final existing = await getById(id);
    if (existing == null || !existing.isCustom) return false;
    if (await hasHistory(id)) return false;
    if (await isInAnyRoutine(id)) return false;

    final deleted = await delete(id);
    return deleted > 0;
  }

  Future<int> delete(String id) async {
    final db = await _appDatabase.database;
    return db.delete('exercises', where: 'id = ?', whereArgs: [id]);
  }
}
