import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_categories.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';

/// Built-in exercise name renames (old lowercase name -> new exact name).
const Map<String, String> _builtInRenames = {
  'decline bench press': 'Decline Barbell Bench Press',
  'dumbbell fly': 'Flat Dumbbell Fly',
  'cable crossover': 'Cable Crossover (High to Low)',
  'lat pulldown': 'Lat Pulldown (Wide Grip)',
  'front raise': 'Dumbbell Front Raise',
  'rear delt fly': 'Rear Delt Fly (Dumbbell)',
  'upright row': 'Upright Row (Barbell)',
  'preacher curl': 'Preacher Curl Machine',
  'cable curl': 'Cable Curl (Straight Bar)',
  'triceps pushdown (bar)': 'Triceps Pushdown (Straight Bar)',
  'cable tricep pushdown': 'Triceps Pushdown (Straight Bar)',
  'skull crusher (lying extension)': 'Skull Crusher (EZ-Bar)',
  'ez-bar skull crusher': 'Skull Crusher (EZ-Bar)',
  'wrist curl': 'Barbell Wrist Curl',
  'hip thrust': 'Barbell Hip Thrust',
  'standing calf raise': 'Standing Calf Raise Machine',
  'stationary cycling': 'Stationary Cycling (Upright)',
  // Starter v1.2 library aliases
  'cable fly': 'Cable Fly (Mid)',
  'conventional deadlift': 'Deadlift',
  'barbell row': 'Barbell Bent-over Row',
  'overhead barbell press': 'Overhead Barbell Press (Military Press)',
  'parallel bar dips': 'Triceps Dips',
  'treadmill run': 'Treadmill Run / Walk',
};

/// Database migration to version 3:
/// Updates categories (1–12), renames built-in exercises preserving IDs,
/// updates built-in defaults, and inserts missing exercises from the 260-item library.
Future<void> migrateToV3(DatabaseExecutor db) async {
  final now = DateTime.now().millisecondsSinceEpoch;

  // 1. Ensure all 12 categories exist with exact names & sort orders.
  for (final cat in SeedCategories.items) {
    final existing = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [cat.id],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert('categories', {
        'id': cat.id,
        'name': cat.name,
        'color_hex': null,
        'icon_name': cat.iconName,
        'sort_order': cat.sortOrder,
        'is_default': 1,
        'created_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.update(
        'categories',
        {
          'name': cat.name,
          'icon_name': cat.iconName,
          'sort_order': cat.sortOrder,
        },
        where: 'id = ?',
        whereArgs: [cat.id],
      );
    }
  }

  // Reassign any exercises from legacy `cat_glutes` to `cat_legs` & clean up.
  await db.update(
    'exercises',
    {'category_id': 'cat_legs'},
    where: 'category_id = ?',
    whereArgs: ['cat_glutes'],
  );
  await db.delete('categories', where: 'id = ?', whereArgs: ['cat_glutes']);

  // Lookup map of all 260 seed items by lowercase name.
  final seedByLowerName = {
    for (final s in SeedExercises.items) s.name.toLowerCase(): s,
  };

  // 2. Rename & update existing built-in exercises (never touch is_custom = 1).
  final existingRows = await db.query('exercises');
  final seenKeys = <String>{};

  for (final row in existingRows) {
    final id = row['id']! as String;
    final currentName = row['name']! as String;
    final isCustom = (row['is_custom']! as int) == 1;
    final categoryId = row['category_id']! as String;

    if (isCustom) {
      seenKeys.add('$categoryId::${currentName.toLowerCase()}');
      continue;
    }

    final renamed = _builtInRenames[currentName.toLowerCase()] ?? currentName;
    final seed = seedByLowerName[renamed.toLowerCase()];

    if (seed != null) {
      final key = '${seed.categoryId}::${seed.name.toLowerCase()}';
      if (!seenKeys.contains(key)) {
        final parsed = Exercise.fromMap(row);
        await db.update(
          'exercises',
          {
            'name': seed.name,
            'category_id': seed.categoryId,
            'notes': seed.encodeNotes(isArchived: parsed.isArchived),
            'updated_at': now,
          },
          where: 'id = ?',
          whereArgs: [id],
        );
        seenKeys.add(key);
        continue;
      }
    }

    seenKeys.add('$categoryId::${currentName.toLowerCase()}');
  }

  // 3. Insert missing built-in exercises (no duplicates within category).
  final allAfterUpdates = await db.query('exercises');
  final existingByKey = {
    for (final r in allAfterUpdates)
      '${r['category_id']!}::${(r['name']! as String).trim().toLowerCase()}',
  };
  final existingIds = {for (final r in allAfterUpdates) r['id']! as String};

  final batch = db.batch();
  for (final seed in SeedExercises.items) {
    final key = '${seed.categoryId}::${seed.name.trim().toLowerCase()}';
    if (existingByKey.contains(key)) continue;

    final insertId = existingIds.contains(seed.id) ? '${seed.id}_v3' : seed.id;
    existingIds.add(insertId);
    existingByKey.add(key);

    batch.insert(
      'exercises',
      {
        'id': insertId,
        'name': seed.name,
        'category_id': seed.categoryId,
        'notes': seed.encodeNotes(),
        'is_custom': 0,
        'created_at': now,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }
  await batch.commit(noResult: true);
}
