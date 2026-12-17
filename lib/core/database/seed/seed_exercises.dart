import 'package:sqflite/sqflite.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercise_model.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises_lower.dart';
import 'package:ultimateworkouttracker/core/database/seed/seed_exercises_upper.dart';

export 'package:ultimateworkouttracker/core/database/seed/seed_exercise_model.dart';

/// Full built-in exercise library (260 exercises across 12 categories) seeded on first install.
abstract final class SeedExercises {
  static const List<SeedExercise> items = [
    ...seedExercisesUpper,
    ...seedExercisesLower,
  ];

  static Future<void> seed(DatabaseExecutor db, DateTime now) async {
    final timestamp = now.millisecondsSinceEpoch;
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        'exercises',
        {
          'id': item.id,
          'name': item.name,
          'category_id': item.categoryId,
          'notes': item.encodeNotes(),
          'is_custom': 0,
          'created_at': timestamp,
          'updated_at': timestamp,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }
}
