import 'package:sqflite/sqflite.dart';

/// Database migration to version 2: adds `body_measurements` table.
Future<void> migrateToV2(DatabaseExecutor db) async {
  await db.execute('''
    CREATE TABLE IF NOT EXISTS body_measurements (
      id TEXT PRIMARY KEY,
      date TEXT NOT NULL UNIQUE,
      height_cm REAL,
      weight_kg REAL NOT NULL,
      body_fat_pct REAL,
      fat_mass_kg REAL,
      skeletal_muscle_kg REAL,
      visceral_fat_level INTEGER,
      body_water_pct REAL,
      bone_mass_kg REAL,
      bmr_kcal INTEGER,
      fat_right_arm_kg REAL,
      fat_left_arm_kg REAL,
      fat_trunk_kg REAL,
      fat_right_leg_kg REAL,
      fat_left_leg_kg REAL,
      muscle_right_arm_kg REAL,
      muscle_left_arm_kg REAL,
      muscle_trunk_kg REAL,
      muscle_right_leg_kg REAL,
      muscle_left_leg_kg REAL,
      neck_cm REAL,
      chest_cm REAL,
      shoulders_cm REAL,
      waist_cm REAL,
      hips_cm REAL,
      right_arm_cm REAL,
      left_arm_cm REAL,
      forearm_right_cm REAL,
      forearm_left_cm REAL,
      thigh_right_cm REAL,
      thigh_left_cm REAL,
      calf_right_cm REAL,
      calf_left_cm REAL,
      resting_hr_bpm INTEGER,
      source TEXT,
      notes TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  await db.execute(
    'CREATE INDEX IF NOT EXISTS idx_body_measurements_date ON body_measurements(date)',
  );
}
