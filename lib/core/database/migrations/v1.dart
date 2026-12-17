import 'package:sqflite/sqflite.dart';

/// Initial database schema (version 1) for the seven core tables and indexes.
Future<void> migrateToV1(DatabaseExecutor db) async {
  await db.execute('''
    CREATE TABLE categories (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL UNIQUE,
      color_hex TEXT,
      icon_name TEXT,
      sort_order INTEGER NOT NULL DEFAULT 0,
      is_default INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL
    )
  ''');

  await db.execute('''
    CREATE TABLE exercises (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      category_id TEXT NOT NULL,
      notes TEXT,
      is_custom INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT
    )
  ''');

  await db.execute('''
    CREATE TABLE routine_days (
      id TEXT PRIMARY KEY,
      day_of_week INTEGER NOT NULL UNIQUE,
      name TEXT NOT NULL,
      is_rest_day INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL
    )
  ''');

  await db.execute('''
    CREATE TABLE routine_exercises (
      id TEXT PRIMARY KEY,
      routine_day_id TEXT NOT NULL,
      exercise_id TEXT NOT NULL,
      sort_order INTEGER NOT NULL DEFAULT 0,
      target_sets INTEGER NOT NULL DEFAULT 3,
      target_reps INTEGER NOT NULL DEFAULT 10,
      rest_seconds INTEGER,
      FOREIGN KEY (routine_day_id) REFERENCES routine_days(id) ON DELETE CASCADE,
      FOREIGN KEY (exercise_id) REFERENCES exercises(id) ON DELETE CASCADE
    )
  ''');

  await db.execute('''
    CREATE TABLE workout_sessions (
      id TEXT PRIMARY KEY,
      routine_day_id TEXT,
      name TEXT NOT NULL,
      started_at INTEGER NOT NULL,
      completed_at INTEGER,
      duration_seconds INTEGER NOT NULL DEFAULT 0,
      notes TEXT,
      FOREIGN KEY (routine_day_id) REFERENCES routine_days(id) ON DELETE SET NULL
    )
  ''');

  await db.execute('''
    CREATE TABLE exercise_logs (
      id TEXT PRIMARY KEY,
      session_id TEXT NOT NULL,
      exercise_id TEXT NOT NULL,
      sort_order INTEGER NOT NULL DEFAULT 0,
      notes TEXT,
      is_completed INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (session_id) REFERENCES workout_sessions(id) ON DELETE CASCADE,
      FOREIGN KEY (exercise_id) REFERENCES exercises(id) ON DELETE RESTRICT
    )
  ''');

  await db.execute('''
    CREATE TABLE set_logs (
      id TEXT PRIMARY KEY,
      exercise_log_id TEXT NOT NULL,
      set_number INTEGER NOT NULL,
      weight_kg REAL NOT NULL DEFAULT 0,
      reps INTEGER NOT NULL DEFAULT 0,
      is_warmup INTEGER NOT NULL DEFAULT 0,
      is_completed INTEGER NOT NULL DEFAULT 0,
      completed_at INTEGER,
      FOREIGN KEY (exercise_log_id) REFERENCES exercise_logs(id) ON DELETE CASCADE
    )
  ''');

  await db.execute(
    'CREATE INDEX idx_exercises_category_id ON exercises(category_id)',
  );
  await db.execute(
    'CREATE INDEX idx_routine_exercises_day_id ON routine_exercises(routine_day_id)',
  );
  await db.execute(
    'CREATE INDEX idx_routine_exercises_exercise_id ON routine_exercises(exercise_id)',
  );
  await db.execute(
    'CREATE INDEX idx_workout_sessions_started_at ON workout_sessions(started_at)',
  );
  await db.execute(
    'CREATE INDEX idx_exercise_logs_session_id ON exercise_logs(session_id)',
  );
  await db.execute(
    'CREATE INDEX idx_exercise_logs_exercise_id ON exercise_logs(exercise_id)',
  );
  await db.execute(
    'CREATE INDEX idx_set_logs_exercise_log_id ON set_logs(exercise_log_id)',
  );
}
