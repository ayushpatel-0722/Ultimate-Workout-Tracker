// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Gym Tracker';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDone => 'Done';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonDiscardChangesTitle => 'Discard changes?';

  @override
  String get commonDiscardChangesMessage =>
      'Your unsaved changes will be lost.';

  @override
  String get commonDiscard => 'Discard';

  @override
  String get drawerHome => 'Home';

  @override
  String get drawerManageRoutines => 'Manage Routines';

  @override
  String get drawerCategories => 'Categories';

  @override
  String get drawerAllExercises => 'All Exercises';

  @override
  String get drawerHistory => 'History';

  @override
  String get drawerMyBody => 'My Body';

  @override
  String get drawerHealthService => 'Health Service';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get drawerOfflineProfile => 'Offline profile';

  @override
  String get drawerGuest => 'Guest';

  @override
  String get drawerVersionFooter => 'Gym Tracker v1.2 · Works offline';

  @override
  String get homeOpenMenuTooltip => 'Open navigation menu';

  @override
  String get homeAddExerciseTooltip => 'Add extra exercise today';

  @override
  String get homeStopWorkout => '■ Stop Workout';

  @override
  String get homeStartWorkout => '▶ Start Workout';

  @override
  String get homeWorkoutPaused => 'Workout paused';

  @override
  String get homeAddSet => 'Add Set';

  @override
  String get homeAddExtraExerciseTitle => 'Add extra exercise';

  @override
  String get homeAddExtraExerciseHint => 'Exercise name (e.g. Face Pull)';

  @override
  String get homeAddAction => 'Add';

  @override
  String get homeSetHeader => 'SET';

  @override
  String get homeLastTimeHeader => 'LAST TIME';

  @override
  String get homeRepsHeader => 'REPS';

  @override
  String get homeKgHeader => 'KG';

  @override
  String get homeRestSkip => 'Skip';

  @override
  String get homeRestAdd15 => '+15 s';

  @override
  String get routinesTitle => 'Manage Routines';

  @override
  String get routinesAddExercise => 'Add Exercise';

  @override
  String get routinesCopyDayMenu => 'Copy day to…';

  @override
  String get routinesClearDayMenu => 'Clear day';

  @override
  String get routinesLoadTemplateMenu => 'Load a template';

  @override
  String get routinesRestDay => 'Rest day';

  @override
  String get routinesLoadTemplate => 'Load a template';

  @override
  String routinesEmptyTitle(String day) {
    return 'No exercises for $day yet';
  }

  @override
  String get routinesEmptySubtitle =>
      'Add exercises or load a weekly template to get started.';

  @override
  String get routinesCouldNotLoad => 'Could not load routines';

  @override
  String get routinesChangesNextWorkout =>
      'Changes apply from your next workout';

  @override
  String get exercisesTitle => 'All Exercises';

  @override
  String get exercisesSearchHint => 'Search exercises';

  @override
  String get exercisesShowArchived => 'Show archived';

  @override
  String get exercisesNewTitle => 'New exercise';

  @override
  String get exercisesEditTitle => 'Edit exercise';

  @override
  String get exercisesSaveButton => 'Save exercise';

  @override
  String get exercisesArchiveButton => 'Archive exercise';

  @override
  String get exercisesArchiveHelper => 'Hidden from lists. History is kept.';

  @override
  String get exercisesHowToPerform => 'How to perform';

  @override
  String get exercisesRecentSessions => 'Recent sessions';

  @override
  String get exercisesProgress => 'Progress';

  @override
  String get exercisesNeedTwoPoints => 'Log this exercise twice to see a trend';

  @override
  String get exercisesCustomBadge => 'Custom';

  @override
  String get exercisesArchivedBadge => 'Archived';

  @override
  String get historyTitle => 'History';

  @override
  String get historyListTab => 'List';

  @override
  String get historyCalendarTab => 'Calendar';

  @override
  String get historySearchHint => 'Search exercise (e.g. Bench)';

  @override
  String get historyEmptyTitle => 'No workouts yet. Start one from Home.';

  @override
  String get historyEmptySubtitle => 'Finished workouts will appear here.';

  @override
  String get historyGoToHome => 'Go to Home';

  @override
  String get historyNoFilterMatches => 'No sessions match these filters';

  @override
  String get historyClearFilters => 'Clear filters';

  @override
  String get historyWorkoutDeleted => 'Workout deleted';

  @override
  String get historyFiltersTitle => 'Filters';

  @override
  String get historyFiltersReset => 'Reset';

  @override
  String get historySessionsTitle => 'Sessions';

  @override
  String get historyCheckTimes => 'Check the times';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccountSection => 'ACCOUNT';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsWorkoutSection => 'Workout';

  @override
  String get settingsMyBodySection => 'My Body';

  @override
  String get settingsDataSection => 'Data';

  @override
  String get settingsHelpSection => 'Help & Support';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeHariyali => 'Hariyali';

  @override
  String get settingsWeightUnit => 'Weight unit';

  @override
  String get settingsDistanceUnit => 'Distance unit';

  @override
  String get settingsDefaultRestTimer => 'Default rest timer';

  @override
  String get settingsSoundVibration => 'Exercise-timer sound & vibration';

  @override
  String get settingsAutoStart => 'Auto-start workout on first set';

  @override
  String get settingsKeepScreenOn => 'Keep screen on during workout';

  @override
  String get settingsFirstDayOfWeek => 'First day of week';

  @override
  String get settingsHeightUnit => 'Height & length unit';

  @override
  String get settingsBmiScale => 'BMI scale';

  @override
  String get settingsBodyGoal => 'Body goal';

  @override
  String get settingsMeasurementFields => 'Fields in measurement form';

  @override
  String get settingsDataManagement => 'Data Management';

  @override
  String get settingsDataManagementSub => 'Export & import backups';

  @override
  String get settingsResetAllData => 'Reset all data';

  @override
  String get settingsHowToUse => 'How to use this app';

  @override
  String get settingsReplayOnboarding => 'Replay onboarding';

  @override
  String get settingsFaq => 'FAQ';

  @override
  String get settingsSendFeedback => 'Send feedback';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get dataManagementTitle => 'Data Management';

  @override
  String get dataManagementSubtitle => 'Backup and restore your workout data';

  @override
  String get dataManagementOffline => 'Works fully offline. No account needed.';

  @override
  String get dataExportTitle => 'Export Data';

  @override
  String get dataExportSubtitle =>
      'Download a complete CSV backup of your data.';

  @override
  String get dataImportTitle => 'Import Data';

  @override
  String get dataImportSubtitle =>
      'Restore your workout data from a CSV backup.';

  @override
  String get dataBackupSaved => 'Backup saved';

  @override
  String get dataShare => 'Share';

  @override
  String get dataRestoreComplete => 'Restore complete';

  @override
  String get dataImportFailed => 'Import Failed';

  @override
  String get bodyTitle => 'My Body';

  @override
  String get bodyOverviewTab => 'Overview';

  @override
  String get bodyHistoryTab => 'History';

  @override
  String get bodyCompareTab => 'Compare';

  @override
  String get bodyAddMeasurement => 'Add measurement';

  @override
  String get bodyEditMeasurement => 'Edit measurement';

  @override
  String get bodyChooseFields => 'Choose fields';

  @override
  String get bodySelect => 'Select';

  @override
  String get bodyCompare => 'Compare';

  @override
  String get bodyFootnote => 'For progress tracking only. Not medical advice.';

  @override
  String get bodyEmptyTitle =>
      'Add your first measurement to start tracking your body.';

  @override
  String get bodyEmptySubtitle => 'Weight, BMI, tape & body composition.';

  @override
  String get bodyMeasurementSaved => 'Measurement saved';

  @override
  String get bodyEntryDeleted => 'Entry deleted';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String categoriesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories · Explore exercises by muscle group',
      one: '1 category · Explore exercises by muscle group',
    );
    return '$_temp0';
  }

  @override
  String get categoriesSearchHint => 'Search categories';

  @override
  String get categoriesEmpty => 'No categories available.';

  @override
  String get categoriesNoMatch => 'No matching categories found.';

  @override
  String get categoriesNoExercises =>
      'No exercises available in this category.';
}
