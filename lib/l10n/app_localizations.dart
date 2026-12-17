import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Gym Tracker'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonDiscardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get commonDiscardChangesTitle;

  /// No description provided for @commonDiscardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get commonDiscardChangesMessage;

  /// No description provided for @commonDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get commonDiscard;

  /// No description provided for @drawerHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get drawerHome;

  /// No description provided for @drawerManageRoutines.
  ///
  /// In en, this message translates to:
  /// **'Manage Routines'**
  String get drawerManageRoutines;

  /// No description provided for @drawerCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get drawerCategories;

  /// No description provided for @drawerAllExercises.
  ///
  /// In en, this message translates to:
  /// **'All Exercises'**
  String get drawerAllExercises;

  /// No description provided for @drawerHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get drawerHistory;

  /// No description provided for @drawerMyBody.
  ///
  /// In en, this message translates to:
  /// **'My Body'**
  String get drawerMyBody;

  /// No description provided for @drawerHealthService.
  ///
  /// In en, this message translates to:
  /// **'Health Service'**
  String get drawerHealthService;

  /// No description provided for @drawerSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get drawerSettings;

  /// No description provided for @drawerOfflineProfile.
  ///
  /// In en, this message translates to:
  /// **'Offline profile'**
  String get drawerOfflineProfile;

  /// No description provided for @drawerGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get drawerGuest;

  /// No description provided for @drawerVersionFooter.
  ///
  /// In en, this message translates to:
  /// **'Gym Tracker v1.2 · Works offline'**
  String get drawerVersionFooter;

  /// No description provided for @homeOpenMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open navigation menu'**
  String get homeOpenMenuTooltip;

  /// No description provided for @homeAddExerciseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add extra exercise today'**
  String get homeAddExerciseTooltip;

  /// No description provided for @homeStopWorkout.
  ///
  /// In en, this message translates to:
  /// **'■ Stop Workout'**
  String get homeStopWorkout;

  /// No description provided for @homeStartWorkout.
  ///
  /// In en, this message translates to:
  /// **'▶ Start Workout'**
  String get homeStartWorkout;

  /// No description provided for @homeWorkoutPaused.
  ///
  /// In en, this message translates to:
  /// **'Workout paused'**
  String get homeWorkoutPaused;

  /// No description provided for @homeAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add Set'**
  String get homeAddSet;

  /// No description provided for @homeAddExtraExerciseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add extra exercise'**
  String get homeAddExtraExerciseTitle;

  /// No description provided for @homeAddExtraExerciseHint.
  ///
  /// In en, this message translates to:
  /// **'Exercise name (e.g. Face Pull)'**
  String get homeAddExtraExerciseHint;

  /// No description provided for @homeAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get homeAddAction;

  /// No description provided for @homeSetHeader.
  ///
  /// In en, this message translates to:
  /// **'SET'**
  String get homeSetHeader;

  /// No description provided for @homeLastTimeHeader.
  ///
  /// In en, this message translates to:
  /// **'LAST TIME'**
  String get homeLastTimeHeader;

  /// No description provided for @homeRepsHeader.
  ///
  /// In en, this message translates to:
  /// **'REPS'**
  String get homeRepsHeader;

  /// No description provided for @homeKgHeader.
  ///
  /// In en, this message translates to:
  /// **'KG'**
  String get homeKgHeader;

  /// No description provided for @homeRestSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get homeRestSkip;

  /// No description provided for @homeRestAdd15.
  ///
  /// In en, this message translates to:
  /// **'+15 s'**
  String get homeRestAdd15;

  /// No description provided for @routinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Routines'**
  String get routinesTitle;

  /// No description provided for @routinesAddExercise.
  ///
  /// In en, this message translates to:
  /// **'Add Exercise'**
  String get routinesAddExercise;

  /// No description provided for @routinesCopyDayMenu.
  ///
  /// In en, this message translates to:
  /// **'Copy day to…'**
  String get routinesCopyDayMenu;

  /// No description provided for @routinesClearDayMenu.
  ///
  /// In en, this message translates to:
  /// **'Clear day'**
  String get routinesClearDayMenu;

  /// No description provided for @routinesLoadTemplateMenu.
  ///
  /// In en, this message translates to:
  /// **'Load a template'**
  String get routinesLoadTemplateMenu;

  /// No description provided for @routinesRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get routinesRestDay;

  /// No description provided for @routinesLoadTemplate.
  ///
  /// In en, this message translates to:
  /// **'Load a template'**
  String get routinesLoadTemplate;

  /// No description provided for @routinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exercises for {day} yet'**
  String routinesEmptyTitle(String day);

  /// No description provided for @routinesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add exercises or load a weekly template to get started.'**
  String get routinesEmptySubtitle;

  /// No description provided for @routinesCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load routines'**
  String get routinesCouldNotLoad;

  /// No description provided for @routinesChangesNextWorkout.
  ///
  /// In en, this message translates to:
  /// **'Changes apply from your next workout'**
  String get routinesChangesNextWorkout;

  /// No description provided for @exercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'All Exercises'**
  String get exercisesTitle;

  /// No description provided for @exercisesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get exercisesSearchHint;

  /// No description provided for @exercisesShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get exercisesShowArchived;

  /// No description provided for @exercisesNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get exercisesNewTitle;

  /// No description provided for @exercisesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get exercisesEditTitle;

  /// No description provided for @exercisesSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save exercise'**
  String get exercisesSaveButton;

  /// No description provided for @exercisesArchiveButton.
  ///
  /// In en, this message translates to:
  /// **'Archive exercise'**
  String get exercisesArchiveButton;

  /// No description provided for @exercisesArchiveHelper.
  ///
  /// In en, this message translates to:
  /// **'Hidden from lists. History is kept.'**
  String get exercisesArchiveHelper;

  /// No description provided for @exercisesHowToPerform.
  ///
  /// In en, this message translates to:
  /// **'How to perform'**
  String get exercisesHowToPerform;

  /// No description provided for @exercisesRecentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get exercisesRecentSessions;

  /// No description provided for @exercisesProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get exercisesProgress;

  /// No description provided for @exercisesNeedTwoPoints.
  ///
  /// In en, this message translates to:
  /// **'Log this exercise twice to see a trend'**
  String get exercisesNeedTwoPoints;

  /// No description provided for @exercisesCustomBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get exercisesCustomBadge;

  /// No description provided for @exercisesArchivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get exercisesArchivedBadge;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyListTab.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get historyListTab;

  /// No description provided for @historyCalendarTab.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get historyCalendarTab;

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercise (e.g. Bench)'**
  String get historySearchHint;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet. Start one from Home.'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Finished workouts will appear here.'**
  String get historyEmptySubtitle;

  /// No description provided for @historyGoToHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get historyGoToHome;

  /// No description provided for @historyNoFilterMatches.
  ///
  /// In en, this message translates to:
  /// **'No sessions match these filters'**
  String get historyNoFilterMatches;

  /// No description provided for @historyClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get historyClearFilters;

  /// No description provided for @historyWorkoutDeleted.
  ///
  /// In en, this message translates to:
  /// **'Workout deleted'**
  String get historyWorkoutDeleted;

  /// No description provided for @historyFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get historyFiltersTitle;

  /// No description provided for @historyFiltersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get historyFiltersReset;

  /// No description provided for @historySessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get historySessionsTitle;

  /// No description provided for @historyCheckTimes.
  ///
  /// In en, this message translates to:
  /// **'Check the times'**
  String get historyCheckTimes;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get settingsAccountSection;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsWorkoutSection.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get settingsWorkoutSection;

  /// No description provided for @settingsMyBodySection.
  ///
  /// In en, this message translates to:
  /// **'My Body'**
  String get settingsMyBodySection;

  /// No description provided for @settingsDataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsDataSection;

  /// No description provided for @settingsHelpSection.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get settingsHelpSection;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeHariyali.
  ///
  /// In en, this message translates to:
  /// **'Hariyali'**
  String get settingsThemeHariyali;

  /// No description provided for @settingsWeightUnit.
  ///
  /// In en, this message translates to:
  /// **'Weight unit'**
  String get settingsWeightUnit;

  /// No description provided for @settingsDistanceUnit.
  ///
  /// In en, this message translates to:
  /// **'Distance unit'**
  String get settingsDistanceUnit;

  /// No description provided for @settingsDefaultRestTimer.
  ///
  /// In en, this message translates to:
  /// **'Default rest timer'**
  String get settingsDefaultRestTimer;

  /// No description provided for @settingsSoundVibration.
  ///
  /// In en, this message translates to:
  /// **'Exercise-timer sound & vibration'**
  String get settingsSoundVibration;

  /// No description provided for @settingsAutoStart.
  ///
  /// In en, this message translates to:
  /// **'Auto-start workout on first set'**
  String get settingsAutoStart;

  /// No description provided for @settingsKeepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep screen on during workout'**
  String get settingsKeepScreenOn;

  /// No description provided for @settingsFirstDayOfWeek.
  ///
  /// In en, this message translates to:
  /// **'First day of week'**
  String get settingsFirstDayOfWeek;

  /// No description provided for @settingsHeightUnit.
  ///
  /// In en, this message translates to:
  /// **'Height & length unit'**
  String get settingsHeightUnit;

  /// No description provided for @settingsBmiScale.
  ///
  /// In en, this message translates to:
  /// **'BMI scale'**
  String get settingsBmiScale;

  /// No description provided for @settingsBodyGoal.
  ///
  /// In en, this message translates to:
  /// **'Body goal'**
  String get settingsBodyGoal;

  /// No description provided for @settingsMeasurementFields.
  ///
  /// In en, this message translates to:
  /// **'Fields in measurement form'**
  String get settingsMeasurementFields;

  /// No description provided for @settingsDataManagement.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get settingsDataManagement;

  /// No description provided for @settingsDataManagementSub.
  ///
  /// In en, this message translates to:
  /// **'Export & import backups'**
  String get settingsDataManagementSub;

  /// No description provided for @settingsResetAllData.
  ///
  /// In en, this message translates to:
  /// **'Reset all data'**
  String get settingsResetAllData;

  /// No description provided for @settingsHowToUse.
  ///
  /// In en, this message translates to:
  /// **'How to use this app'**
  String get settingsHowToUse;

  /// No description provided for @settingsReplayOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Replay onboarding'**
  String get settingsReplayOnboarding;

  /// No description provided for @settingsFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get settingsFaq;

  /// No description provided for @settingsSendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get settingsSendFeedback;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsAppVersion;

  /// No description provided for @dataManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagementTitle;

  /// No description provided for @dataManagementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore your workout data'**
  String get dataManagementSubtitle;

  /// No description provided for @dataManagementOffline.
  ///
  /// In en, this message translates to:
  /// **'Works fully offline. No account needed.'**
  String get dataManagementOffline;

  /// No description provided for @dataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get dataExportTitle;

  /// No description provided for @dataExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download a complete CSV backup of your data.'**
  String get dataExportSubtitle;

  /// No description provided for @dataImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get dataImportTitle;

  /// No description provided for @dataImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore your workout data from a CSV backup.'**
  String get dataImportSubtitle;

  /// No description provided for @dataBackupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get dataBackupSaved;

  /// No description provided for @dataShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get dataShare;

  /// No description provided for @dataRestoreComplete.
  ///
  /// In en, this message translates to:
  /// **'Restore complete'**
  String get dataRestoreComplete;

  /// No description provided for @dataImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import Failed'**
  String get dataImportFailed;

  /// No description provided for @bodyTitle.
  ///
  /// In en, this message translates to:
  /// **'My Body'**
  String get bodyTitle;

  /// No description provided for @bodyOverviewTab.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get bodyOverviewTab;

  /// No description provided for @bodyHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get bodyHistoryTab;

  /// No description provided for @bodyCompareTab.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get bodyCompareTab;

  /// No description provided for @bodyAddMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Add measurement'**
  String get bodyAddMeasurement;

  /// No description provided for @bodyEditMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Edit measurement'**
  String get bodyEditMeasurement;

  /// No description provided for @bodyChooseFields.
  ///
  /// In en, this message translates to:
  /// **'Choose fields'**
  String get bodyChooseFields;

  /// No description provided for @bodySelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get bodySelect;

  /// No description provided for @bodyCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get bodyCompare;

  /// No description provided for @bodyFootnote.
  ///
  /// In en, this message translates to:
  /// **'For progress tracking only. Not medical advice.'**
  String get bodyFootnote;

  /// No description provided for @bodyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first measurement to start tracking your body.'**
  String get bodyEmptyTitle;

  /// No description provided for @bodyEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weight, BMI, tape & body composition.'**
  String get bodyEmptySubtitle;

  /// No description provided for @bodyMeasurementSaved.
  ///
  /// In en, this message translates to:
  /// **'Measurement saved'**
  String get bodyMeasurementSaved;

  /// No description provided for @bodyEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get bodyEntryDeleted;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category · Explore exercises by muscle group} other{{count} categories · Explore exercises by muscle group}}'**
  String categoriesSubtitle(int count);

  /// No description provided for @categoriesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search categories'**
  String get categoriesSearchHint;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories available.'**
  String get categoriesEmpty;

  /// No description provided for @categoriesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching categories found.'**
  String get categoriesNoMatch;

  /// No description provided for @categoriesNoExercises.
  ///
  /// In en, this message translates to:
  /// **'No exercises available in this category.'**
  String get categoriesNoExercises;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
