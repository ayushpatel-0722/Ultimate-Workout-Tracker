# Gym Tracker — App Structure & Data Safety Report

## Step 0 — Data Safety Audit (Non-Negotiable)

### Database Engine & Versioning
- **Packages**: `sqflite` (`^2.4.7`, native iOS/Android), `sqflite_common_ffi` (`^2.4.8`, Linux/Windows & tests), `sqflite_common_ffi_web` (`^1.3.2`, Web/Chrome via `sqlite3.wasm` + `sqflite_sw.js`).
- **Database File**: `gym_tracker.db` (`AppDatabase.dbName`).
- **Schema Version**: `2` (`AppDatabase.currentVersion`).
- **Migrations**:
  - `onCreate`: runs `migrateToV1(txn)` + `migrateToV2(txn)` inside a single transaction, then runs `SeedCategories.seed`, `SeedExercises.seed`, and `_seedRoutineDays` (`ConflictAlgorithm.ignore`).
  - `onUpgrade`: if `oldVersion < 2`, runs `migrateToV2(db)`.
  - **Existing user installs** (`version == 2`) never re-run `onCreate` or seeders.

### Tables & Columns (Unchanged)
1. **`categories`**: `id`, `name`, `color_hex`, `icon_name`, `sort_order`, `is_default`, `created_at`
2. **`exercises`**: `id`, `name`, `category_id`, `notes`, `is_custom`, `created_at`, `updated_at` (plus extended metadata serialized cleanly without altering columns)
3. **`routine_days`**: `id`, `day_of_week`, `name`, `is_rest_day`, `updated_at` (7 seeded rows: Mon–Sun, Sunday rest by default)
4. **`routine_exercises`**: `id`, `routine_day_id`, `exercise_id`, `sort_order`, `target_sets`, `target_reps`, `rest_seconds`
5. **`workout_sessions`**: `id`, `routine_day_id`, `name`, `started_at`, `completed_at`, `duration_seconds`, `notes`
6. **`exercise_logs`**: `id`, `session_id`, `exercise_id`, `sort_order`, `notes`, `is_completed`
7. **`set_logs`**: `id`, `exercise_log_id`, `set_number`, `weight_kg`, `reps`, `is_warmup`, `is_completed`, `completed_at`
8. **`body_measurements`**: `id`, `date` (UNIQUE `YYYY-MM-DD`), `height_cm`, `weight_kg`, `body_fat_pct`, `fat_mass_kg`, `skeletal_muscle_kg`, `visceral_fat_level`, `body_water_pct`, `bone_mass_kg`, `bmr_kcal`, `fat_right_arm_kg`, `fat_left_arm_kg`, `fat_trunk_kg`, `fat_right_leg_kg`, `fat_left_leg_kg`, `muscle_right_arm_kg`, `muscle_left_arm_kg`, `muscle_trunk_kg`, `muscle_right_leg_kg`, `muscle_left_leg_kg`, `neck_cm`, `chest_cm`, `shoulders_cm`, `waist_cm`, `hips_cm`, `right_arm_cm`, `left_arm_cm`, `forearm_right_cm`, `forearm_left_cm`, `thigh_right_cm`, `thigh_left_cm`, `calf_right_cm`, `calf_left_cm`, `resting_hr_bpm`, `source`, `notes`, `created_at`, `updated_at`

### SharedPreferences Keys (Unchanged)
- `settings_weight_unit`, `settings_distance_unit`, `settings_default_rest_seconds`, `settings_sound_vibration`, `settings_auto_start_workout`, `settings_keep_screen_on`, `settings_first_day_of_week`, `settings_height_unit`, `settings_bmi_scale`, `settings_body_goal`, `settings_measurement_groups`
- `onboarding_seen`
- `profile_name`, `streak_days`, `app_theme`, `account_signed_in`, `account_email`

### Backup / Export / Import Formats (Unchanged)
- **Archive**: `GymTracker_Backup_YYYY-MM-DD.zip`
- **Manifest** (`manifest.json`): `backup_format_version` (`1`), `app_version`, `db_schema_version`, `exported_at`, `record_counts`
- **CSV Files**: `categories.csv`, `exercises.csv`, `routine_days.csv`, `routine_exercises.csv`, `workout_sessions.csv`, `exercise_logs.csv`, `set_logs.csv`, `body_measurements.csv`, `preferences.csv` (UTF-8 with BOM).

---

## Step 1 — App Structure Analysis

### 1. Overview
- **Purpose**: Offline-first Gym Tracker app for logging workouts, managing weekly routines, tracking exercise progress/PRs, monitoring body measurements, and exporting/importing CSV backups.
- **SDK**: Dart `^3.14.0`, Flutter Material 3 (`material_ui: ^1.1.0`).
- **Key Packages**: `flutter_bloc` (state management), `get_it` (DI), `equatable` (value equality), `sqflite` / `sqflite_common_ffi` / `sqflite_common_ffi_web` (SQLite), `shared_preferences` (settings/prefs), `fl_chart` (progress & trend charts), `table_calendar` (history calendar), `archive` + `csv` + `file_picker` + `share_plus` + `path_provider` (ZIP/CSV backup & sharing), `flutter_localizations` + `intl` (l10n & date/number formatting).

### 2. Architecture
- **State Management**: `flutter_bloc` (`Bloc` & `Cubit`), zero `setState` in refactored code.
- **DI**: `get_it` singleton/factory registrations in `lib/core/di/injection.dart`.
- **Navigation**: Named routes in `lib/app.dart` + `Navigator.push` for detail/form pages; drawer-based top-level navigation.
- **Layering**: `View` → `Bloc/Cubit` → `Repository` → `DAO` → `AppDatabase` (`SQLite`) / `SharedPreferences`.

### 3. Folder Map (`lib/`)
- `core/constants/` — Central app constants (`AppConstants`)
- `core/database/` — SQLite database manager, platform init (`io`, `web`, `stub`), `v1`/`v2` migrations, seeders
- `core/di/` — `get_it` dependency injection setup
- `core/routes/` — Route name constants (`AppRoutes`)
- `core/seed/` — Static weekly routine templates (`RoutineTemplates`)
- `core/theme/` — `AppTheme`, `DarkGymTheme`, `LightGymTheme`, `HariyaliTheme`, `AppSpacing`, `AppTextStyles`, `AppColorsExtension`
- `core/utils/` — Pure helpers (`body_calc.dart`, `one_rm.dart`, `unit_converter.dart`, `duration_format.dart`, `date_utils.dart`, `tracking_types.dart`, `size_config.dart`, `format_logged_exercise.dart`)
- `core/widgets/` — Shared `App*` UI components (`buttons/`, `cards/`, `charts/`, `chips/`, `feedback/`, `inputs/`, `layout/`, `sheets/`, `app_drawer.dart`, `widgets.dart`)
- `data/models/` — Immutable `Equatable` models + view models
- `data/dao/` — SQLite DAOs (`CategoryDao`, `ExerciseDao`, `RoutineDao`, `WorkoutDao`, `WorkoutHistoryDao`, `WorkoutTimelineDao`, `BodyDao`)
- `data/repositories/` — Repository layer wrapping DAOs and `SharedPreferences`
- `features/home/` — Today's workout screen, `HomeBloc`, exercise/timer cards
- `features/routines/` — Weekly routine management, `RoutinesBloc`, `AddExerciseCubit`, 3-step add sheet
- `features/exercises/` & `features/categories/` — Master exercise list, detail & progress chart, create/edit form
- `features/history/` — Session list, calendar, filters, day detail editor, exercise timeline
- `features/body/` — My Body Overview, History, Compare tabs, measurement form
- `features/settings/` & `features/data_management/` — App settings, theme/units, CSV/ZIP export & import
- `features/splash/` & `features/onboarding/` — Launch splash & 4-slide onboarding
- `l10n/` — `app_en.arb` and generated `AppLocalizations`

---

## Step 5 — After Refactor Summary

### Verification
- **Zero `setState(` calls** across `lib/`.
- **Zero authored Dart files > 500 lines** (`routine_templates.dart` is static seed constants; `app_localizations.dart` is generated).
- **Shared widgets**: 21 `App*` components in `lib/core/widgets/widgets.dart`, all supporting Light & Dark themes and tested in `test/core/widgets/shared_widgets_test.dart`.
- **Web support**: `sqflite_common_ffi_web` wired via `database_init_web.dart` + `web/sqflite_sw.js` + `web/sqlite3.wasm`.
- **Not done — would risk user data**: No DB schema, table/column names, `SharedPreferences` keys, or CSV/manifest headers were altered.
