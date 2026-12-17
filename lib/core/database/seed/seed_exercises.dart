import 'package:sqflite/sqflite.dart';

/// Starter exercise library seeded on first database creation.
abstract final class SeedExercises {
  static const List<({String id, String name, String categoryId})> items = [
    // Chest
    (id: 'ex_bench_press', name: 'Barbell Bench Press', categoryId: 'cat_chest'),
    (
      id: 'ex_incline_db_press',
      name: 'Incline Dumbbell Press',
      categoryId: 'cat_chest',
    ),
    (id: 'ex_cable_fly', name: 'Cable Fly', categoryId: 'cat_chest'),
    (id: 'ex_push_up', name: 'Push-Up', categoryId: 'cat_chest'),
    // Back
    (id: 'ex_deadlift', name: 'Conventional Deadlift', categoryId: 'cat_back'),
    (id: 'ex_pull_up', name: 'Pull-Up', categoryId: 'cat_back'),
    (id: 'ex_barbell_row', name: 'Barbell Row', categoryId: 'cat_back'),
    (id: 'ex_lat_pulldown', name: 'Lat Pulldown', categoryId: 'cat_back'),
    (id: 'ex_seated_cable_row', name: 'Seated Cable Row', categoryId: 'cat_back'),
    // Shoulders
    (id: 'ex_ohp', name: 'Overhead Barbell Press', categoryId: 'cat_shoulders'),
    (id: 'ex_lateral_raise', name: 'Dumbbell Lateral Raise', categoryId: 'cat_shoulders'),
    (id: 'ex_face_pull', name: 'Face Pull', categoryId: 'cat_shoulders'),
    // Biceps
    (id: 'ex_barbell_curl', name: 'Barbell Curl', categoryId: 'cat_biceps'),
    (id: 'ex_hammer_curl', name: 'Hammer Curl', categoryId: 'cat_biceps'),
    (id: 'ex_incline_db_curl', name: 'Incline Dumbbell Curl', categoryId: 'cat_biceps'),
    // Triceps
    (id: 'ex_tricep_pushdown', name: 'Cable Tricep Pushdown', categoryId: 'cat_triceps'),
    (id: 'ex_skull_crusher', name: 'EZ-Bar Skull Crusher', categoryId: 'cat_triceps'),
    (id: 'ex_dips', name: 'Parallel Bar Dips', categoryId: 'cat_triceps'),
    // Legs
    (id: 'ex_back_squat', name: 'Barbell Back Squat', categoryId: 'cat_legs'),
    (id: 'ex_leg_press', name: 'Leg Press', categoryId: 'cat_legs'),
    (id: 'ex_rdl', name: 'Romanian Deadlift', categoryId: 'cat_legs'),
    (id: 'ex_leg_extension', name: 'Leg Extension', categoryId: 'cat_legs'),
    (id: 'ex_leg_curl', name: 'Seated Leg Curl', categoryId: 'cat_legs'),
    // Glutes
    (id: 'ex_hip_thrust', name: 'Barbell Hip Thrust', categoryId: 'cat_glutes'),
    (id: 'ex_bulgarian_split_squat', name: 'Bulgarian Split Squat', categoryId: 'cat_glutes'),
    // Core
    (id: 'ex_plank', name: 'Plank', categoryId: 'cat_core'),
    (id: 'ex_hanging_leg_raise', name: 'Hanging Leg Raise', categoryId: 'cat_core'),
    (id: 'ex_cable_crunch', name: 'Cable Crunch', categoryId: 'cat_core'),
    // Forearms
    (id: 'ex_wrist_curl', name: 'Dumbbell Wrist Curl', categoryId: 'cat_forearms'),
    (id: 'ex_farmers_walk', name: "Farmer's Walk", categoryId: 'cat_forearms'),
    // Calves
    (id: 'ex_standing_calf_raise', name: 'Standing Calf Raise', categoryId: 'cat_calves'),
    (id: 'ex_seated_calf_raise', name: 'Seated Calf Raise', categoryId: 'cat_calves'),
    // Cardio
    (id: 'ex_treadmill_run', name: 'Treadmill Run', categoryId: 'cat_cardio'),
    (id: 'ex_rowing_machine', name: 'Rowing Machine', categoryId: 'cat_cardio'),
    // Full Body
    (id: 'ex_kettlebell_swing', name: 'Kettlebell Swing', categoryId: 'cat_full_body'),
    (id: 'ex_clean_and_press', name: 'Clean and Press', categoryId: 'cat_full_body'),
  ];

  static Future<void> seed(DatabaseExecutor db, DateTime now) async {
    final timestamp = now.millisecondsSinceEpoch;
    for (final item in items) {
      await db.insert(
        'exercises',
        {
          'id': item.id,
          'name': item.name,
          'category_id': item.categoryId,
          'notes': null,
          'is_custom': 0,
          'created_at': timestamp,
          'updated_at': timestamp,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }
}
