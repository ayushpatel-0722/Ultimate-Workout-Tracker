/// Central constants for storage keys, limits, debounce durations, and routes.
abstract final class AppConstants {
  // App metadata
  static const String defaultAppVersion = '1.2.0';
  static const String drawerVersionLabel = 'Gym Tracker v1.2 · Works offline';

  // SharedPreferences keys
  static const String prefProfileName = 'profile_name';
  static const String prefStreakDays = 'streak_days';
  static const String prefTheme = 'app_theme';
  static const String prefOnboardingSeen = 'onboarding_seen';
  static const String prefAccountSignedIn = 'account_signed_in';
  static const String prefAccountEmail = 'account_email';
  static const String prefHealthConnected = 'health_connected';
  static const String prefHealthLastSyncMs = 'health_last_sync_ms';
  static const String prefHealthEnabledCategories = 'health_enabled_categories';
  static const String prefHealthStepGoal = 'health_step_goal';
  static const String prefHealthCalorieGoal = 'health_calorie_goal';
  static const String prefHealthSleepGoalMin = 'health_sleep_goal_min';

  // Timings & Debounce
  static const Duration searchDebounce = Duration(milliseconds: 250);
  static const Duration countDebounce = Duration(milliseconds: 200);
  static const int defaultRestSeconds = 90;
  static const int restIncrementSeconds = 15;
  static const int allDoneCheckDelaySeconds = 10;

  // Limits & Pagination
  static const int historyPageSize = 30;
  static const int maxExerciseNameLength = 50;
  static const int maxDescriptionLength = 500;
  static const int maxRoutineSubtitleLength = 30;
  static const int minSets = 1;
  static const int maxSets = 10;
  static const int compareMonthWindowDays = 21;
  static const double sheetHeightFraction = 0.85;
  static const double drawerScrimAlpha = 0.60;
}
