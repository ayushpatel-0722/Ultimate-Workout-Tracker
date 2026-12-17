import 'package:sqflite/sqflite.dart';

/// Default 12 muscle/training categories seeded on first database creation.
abstract final class SeedCategories {
  static const List<({String id, String name, String iconName, int sortOrder})>
  items = [
    (id: 'cat_chest', name: 'Chest', iconName: 'fitness_center', sortOrder: 1),
    (id: 'cat_back', name: 'Back', iconName: 'fitness_center', sortOrder: 2),
    (
      id: 'cat_shoulders',
      name: 'Shoulders',
      iconName: 'fitness_center',
      sortOrder: 3,
    ),
    (
      id: 'cat_biceps',
      name: 'Biceps',
      iconName: 'fitness_center',
      sortOrder: 4,
    ),
    (
      id: 'cat_triceps',
      name: 'Triceps',
      iconName: 'fitness_center',
      sortOrder: 5,
    ),
    (
      id: 'cat_forearms',
      name: 'Forearms',
      iconName: 'fitness_center',
      sortOrder: 6,
    ),
    (id: 'cat_legs', name: 'Legs', iconName: 'directions_run', sortOrder: 7),
    (
      id: 'cat_calves',
      name: 'Calves',
      iconName: 'directions_run',
      sortOrder: 8,
    ),
    (
      id: 'cat_core',
      name: 'Abs / Core',
      iconName: 'accessibility_new',
      sortOrder: 9,
    ),
    (id: 'cat_cardio', name: 'Cardio', iconName: 'favorite', sortOrder: 10),
    (
      id: 'cat_full_body',
      name: 'Full Body / Functional',
      iconName: 'sports_gymnastics',
      sortOrder: 11,
    ),
    (
      id: 'cat_stretching',
      name: 'Stretching / Mobility',
      iconName: 'self_improvement',
      sortOrder: 12,
    ),
  ];

  static Future<void> seed(DatabaseExecutor db, DateTime now) async {
    final timestamp = now.millisecondsSinceEpoch;
    for (final item in items) {
      await db.insert('categories', {
        'id': item.id,
        'name': item.name,
        'color_hex': null,
        'icon_name': item.iconName,
        'sort_order': item.sortOrder,
        'is_default': 1,
        'created_at': timestamp,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }
}
