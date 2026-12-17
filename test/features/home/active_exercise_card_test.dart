import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';
import 'package:ultimateworkouttracker/features/home/widgets/active_exercise_card.dart';
import 'package:ultimateworkouttracker/features/home/widgets/done_exercise_card.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

void _noopUpdateSet(
  int setNum, {
  int? reps,
  bool clearReps = false,
  double? weightKg,
  bool clearWeightKg = false,
  int? durationSec,
  bool clearDurationSec = false,
  double? distanceM,
  bool clearDistanceM = false,
  double? speedKmh,
  bool clearSpeedKmh = false,
  double? inclinePct,
  bool clearInclinePct = false,
  int? caloriesKcal,
  bool clearCaloriesKcal = false,
  int? level,
  bool clearLevel = false,
  int? floors,
  bool clearFloors = false,
}) {}

void main() {
  testWidgets(
    'ActiveExerciseCard disables future set inputs until previous set is done',
    (tester) async {
      var sets = const [
        HomeSetEntry(setNumber: 1),
        HomeSetEntry(setNumber: 2),
        HomeSetEntry(setNumber: 3),
      ];

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.fromType(AppThemeType.darkGym),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (ctx) {
                  SizeConfig.instance.init(ctx);
                  return Scaffold(
                    body: SingleChildScrollView(
                      child: ActiveExerciseCard(
                        item: HomeExerciseItem(
                          id: 'ex_1',
                          name: 'Barbell Bench Press',
                          category: 'Chest',
                          equipment: 'Barbell',
                          sets: sets,
                        ),
                        showRestStrip: false,
                        restRemainingSeconds: 0,
                        onCollapse: () {},
                        onToggleSet: (setNum) {
                          setState(() {
                            sets = [
                              for (final s in sets)
                                if (s.setNumber == setNum)
                                  s.copyWith(isCompleted: !s.isCompleted)
                                else
                                  s,
                            ];
                          });
                        },
                        onUpdateSet: _noopUpdateSet,
                        onAddSet: () {},
                        onDone: () {},
                        onAddRest15: () {},
                        onSkipRest: () {},
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      // 6 TextFields total (2 per set: Reps & KG). Only Set 1 (first 2) enabled.
      var fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields.length, 6);
      expect(fields[0].enabled, isTrue);
      expect(fields[1].enabled, isTrue);
      expect(fields[2].enabled, isFalse);
      expect(fields[3].enabled, isFalse);
      expect(fields[4].enabled, isFalse);
      expect(fields[5].enabled, isFalse);

      // Tap Set 2 tick while Set 1 is incomplete -> does nothing (disabled).
      final checks = find.byIcon(Icons.check);
      await tester.tap(checks.at(1));
      await tester.pumpAndSettle();
      expect(sets[1].isCompleted, isFalse);

      // Complete Set 1 -> Set 1 locks read-only, Set 2 unlocks, Set 3 stays disabled.
      await tester.tap(checks.at(0));
      await tester.pumpAndSettle();
      expect(sets[0].isCompleted, isTrue);

      fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields[0].enabled, isFalse);
      expect(fields[1].enabled, isFalse);
      expect(fields[2].enabled, isTrue);
      expect(fields[3].enabled, isTrue);
      expect(fields[4].enabled, isFalse);
      expect(fields[5].enabled, isFalse);

      // Tapping Set 1 tick again does nothing because Set 1 is locked.
      await tester.tap(checks.at(0));
      await tester.pumpAndSettle();
      expect(sets[0].isCompleted, isTrue);
    },
  );

  testWidgets(
    'ActiveExerciseCard shows remove icon only on extra sets and fires callback',
    (tester) async {
      var sets = const [
        HomeSetEntry(setNumber: 1),
        HomeSetEntry(setNumber: 2),
        HomeSetEntry(setNumber: 3),
      ];
      int? removedSet;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.fromType(AppThemeType.darkGym),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (ctx) {
                  SizeConfig.instance.init(ctx);
                  return Scaffold(
                    body: SingleChildScrollView(
                      child: ActiveExerciseCard(
                        item: HomeExerciseItem(
                          id: 'ex_1',
                          name: 'Barbell Bench Press',
                          category: 'Chest',
                          equipment: 'Barbell',
                          sets: sets,
                        ),
                        showRestStrip: false,
                        restRemainingSeconds: 0,
                        onCollapse: () {},
                        onToggleSet: (_) {},
                        onUpdateSet: _noopUpdateSet,
                        onAddSet: () {
                          setState(() {
                            sets = [
                              ...sets,
                              HomeSetEntry(
                                setNumber: sets.length + 1,
                                isExtra: true,
                              ),
                            ];
                          });
                        },
                        onRemoveSet: (setNum) {
                          removedSet = setNum;
                          setState(() {
                            sets = sets
                                .where((s) => s.setNumber != setNum)
                                .toList();
                          });
                        },
                        onDone: () {},
                        onAddRest15: () {},
                        onSkipRest: () {},
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.delete_outline), findsNothing);

      // Add extra set -> remove icon appears only for set 4
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);

      // Tap remove icon on extra set 4 (even while locked/disabled) -> removed
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      expect(removedSet, 4);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    },
  );

  testWidgets(
    'ActiveExerciseCard shows header remove icon for extra exercise and fires onRemoveExercise',
    (tester) async {
      var removed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (ctx) {
              SizeConfig.instance.init(ctx);
              return Scaffold(
                body: SingleChildScrollView(
                  child: ActiveExerciseCard(
                    item: const HomeExerciseItem(
                      id: 'ex_extra',
                      name: 'Face Pull',
                      category: 'Shoulders',
                      isExtra: true,
                      sets: [HomeSetEntry(setNumber: 1)],
                    ),
                    showRestStrip: false,
                    restRemainingSeconds: 0,
                    onCollapse: () {},
                    onToggleSet: (_) {},
                    onUpdateSet: _noopUpdateSet,
                    onAddSet: () {},
                    onRemoveExercise: () => removed = true,
                    onDone: () {},
                    onAddRest15: () {},
                    onSkipRest: () {},
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      await tester.tap(find.byIcon(Icons.delete_outline));
      expect(removed, isTrue);
    },
  );

  testWidgets(
    'Plank (setsTime) shows SEC & TIMER instead of REPS & KG; Treadmill shows cardio block',
    (tester) async {
      var timerToggled = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (ctx) {
              SizeConfig.instance.init(ctx);
              return Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      ActiveExerciseCard(
                        item: const HomeExerciseItem(
                          id: 'ex_plank',
                          name: 'Plank',
                          category: 'Abs / Core',
                          trackingType: TrackingType.setsTime,
                          defaultDurationSec: 45,
                          targetText: '45 s',
                          sets: [HomeSetEntry(setNumber: 1)],
                        ),
                        showRestStrip: false,
                        restRemainingSeconds: 0,
                        onCollapse: () {},
                        onToggleSet: (_) {},
                        onToggleSetTimer: (_) => timerToggled = true,
                        onUpdateSet: _noopUpdateSet,
                        onAddSet: () {},
                        onDone: () {},
                        onAddRest15: () {},
                        onSkipRest: () {},
                      ),
                      ActiveExerciseCard(
                        item: const HomeExerciseItem(
                          id: 'ex_treadmill',
                          name: 'Treadmill Run / Walk',
                          category: 'Cardio',
                          trackingType: TrackingType.treadmill,
                          defaultDurationSec: 1200,
                          targetText: '20 min',
                          sets: [HomeSetEntry(setNumber: 1)],
                        ),
                        showRestStrip: false,
                        restRemainingSeconds: 0,
                        onCollapse: () {},
                        onToggleSet: (_) {},
                        onToggleSetTimer: (_) {},
                        onUpdateSet: _noopUpdateSet,
                        onAddSet: () {},
                        onDone: () {},
                        onAddRest15: () {},
                        onSkipRest: () {},
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('SEC'), findsOneWidget);
      expect(find.text('TIMER'), findsOneWidget);
      expect(find.text('Target: 45 s'), findsOneWidget);
      expect(find.text('KG'), findsNothing);
      expect(find.text('REPS'), findsNothing);
      expect(find.text('TIME (MIN)'), findsOneWidget);
      expect(find.text('DIST (KM)'), findsOneWidget);

      // Stopwatch starts at 0:00 / 00:00 (counts up until user stops)
      expect(find.text('00:00'), findsOneWidget);
      await tester.tap(find.text('0:00'));
      expect(timerToggled, isTrue);
    },
  );

  testWidgets(
    'DoneExerciseCard expands read-only logged data without TextFields',
    (tester) async {
      var expanded = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.fromType(AppThemeType.darkGym),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (ctx) {
                  SizeConfig.instance.init(ctx);
                  return Scaffold(
                    body: DoneExerciseCard(
                      isExpanded: expanded,
                      onTap: () => setState(() => expanded = !expanded),
                      item: const HomeExerciseItem(
                        id: 'ex_plank',
                        name: 'Plank',
                        category: 'Abs / Core',
                        trackingType: TrackingType.setsTime,
                        isDone: true,
                        sets: [
                          HomeSetEntry(
                            setNumber: 1,
                            durationSec: 45,
                            isCompleted: true,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('LOGGED DATA (READ-ONLY)'), findsNothing);

      await tester.tap(find.text('Plank'));
      await tester.pumpAndSettle();
      expect(find.text('LOGGED DATA (READ-ONLY)'), findsOneWidget);
      expect(find.text('0:45'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    },
  );

  testWidgets(
    'CardioExerciseBlock locks inputs, timer, and tick once completed',
    (tester) async {
      var timerTapped = false;
      var tickTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (ctx) {
              SizeConfig.instance.init(ctx);
              return Scaffold(
                body: ActiveExerciseCard(
                  item: const HomeExerciseItem(
                    id: 'ex_treadmill',
                    name: 'Treadmill Run / Walk',
                    category: 'Cardio',
                    trackingType: TrackingType.treadmill,
                    defaultDurationSec: 1200,
                    targetText: '20 min',
                    sets: [
                      HomeSetEntry(
                        setNumber: 1,
                        durationSec: 1200,
                        distanceM: 3200,
                        isCompleted: true,
                      ),
                    ],
                  ),
                  showRestStrip: false,
                  restRemainingSeconds: 0,
                  onCollapse: () {},
                  onToggleSet: (_) => tickTapped = true,
                  onToggleSetTimer: (_) => timerTapped = true,
                  onUpdateSet: _noopUpdateSet,
                  onAddSet: () {},
                  onDone: () {},
                  onAddRest15: () {},
                  onSkipRest: () {},
                ),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields, isNotEmpty);
      expect(fields.every((f) => f.enabled == false), isTrue);

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();
      expect(timerTapped, isFalse);
      expect(tickTapped, isFalse);
    },
  );

  testWidgets(
    'Plank SEC field updates to stopped TIMER duration even after manual SEC edit',
    (tester) async {
      late StateSetter outerSetState;
      var entry = const HomeSetEntry(setNumber: 1);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StatefulBuilder(
            builder: (ctx, setState) {
              outerSetState = setState;
              SizeConfig.instance.init(ctx);
              return Scaffold(
                body: ActiveExerciseCard(
                  item: HomeExerciseItem(
                    id: 'ex_plank',
                    name: 'Plank',
                    category: 'Abs / Core',
                    trackingType: TrackingType.setsTime,
                    defaultDurationSec: 45,
                    targetText: '45 s',
                    sets: [entry],
                  ),
                  showRestStrip: false,
                  restRemainingSeconds: 0,
                  onCollapse: () {},
                  onToggleSet: (_) {},
                  onToggleSetTimer: (_) {
                    outerSetState(() {
                      entry = entry.copyWith(isTimerRunning: !entry.isTimerRunning);
                    });
                  },
                  onUpdateSet: (setNum, {reps, clearReps = false, weightKg, clearWeightKg = false, durationSec, clearDurationSec = false, distanceM, clearDistanceM = false, speedKmh, clearSpeedKmh = false, inclinePct, clearInclinePct = false, caloriesKcal, clearCaloriesKcal = false, level, clearLevel = false, floors, clearFloors = false}) {
                    outerSetState(() {
                      entry = entry.copyWith(
                        durationSec: durationSec,
                        clearDurationSec: clearDurationSec,
                      );
                    });
                  },
                  onAddSet: () {},
                  onDone: () {},
                  onAddRest15: () {},
                  onSkipRest: () {},
                ),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '3');
      await tester.pumpAndSettle();
      expect(entry.durationSec, 3);
      // Stopwatch should stay 0:00 until started
      expect(find.text('0:00'), findsOneWidget);

      // Start TIMER while SEC was focused
      await tester.tap(find.text('0:00'));
      await tester.pumpAndSettle();

      // Simulate 60s elapsed tick and stop
      outerSetState(() {
        entry = entry.copyWith(elapsedTimerSec: 60, durationSec: 60);
      });
      await tester.pumpAndSettle();

      await tester.tap(find.text('1:00'));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller?.text, '60');
      expect(find.text('1:00'), findsOneWidget);
    },
  );

  testWidgets(
    'ActiveExerciseCard disables all inputs, ticks, Add Set, and Done until workout timer starts',
    (tester) async {
      var startTapped = false;
      var toggleSetTapped = false;
      var addSetTapped = false;
      var doneTapped = false;
      var timerTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (ctx) {
              SizeConfig.instance.init(ctx);
              return Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      ActiveExerciseCard(
                        item: const HomeExerciseItem(
                          id: 'ex_1',
                          name: 'Barbell Bench Press',
                          category: 'Chest',
                          equipment: 'Barbell',
                          sets: [
                            HomeSetEntry(setNumber: 1),
                            HomeSetEntry(setNumber: 2, isExtra: true),
                          ],
                        ),
                        showRestStrip: false,
                        restRemainingSeconds: 0,
                        isWorkoutRunning: false,
                        onStartWorkout: () => startTapped = true,
                        onCollapse: () {},
                        onToggleSet: (_) => toggleSetTapped = true,
                        onUpdateSet: _noopUpdateSet,
                        onAddSet: () => addSetTapped = true,
                        onRemoveSet: (_) {},
                        onDone: () => doneTapped = true,
                        onAddRest15: () {},
                        onSkipRest: () {},
                      ),
                      ActiveExerciseCard(
                        item: const HomeExerciseItem(
                          id: 'ex_treadmill',
                          name: 'Treadmill Run / Walk',
                          category: 'Cardio',
                          trackingType: TrackingType.treadmill,
                          sets: [HomeSetEntry(setNumber: 1)],
                        ),
                        showRestStrip: false,
                        restRemainingSeconds: 0,
                        isWorkoutRunning: false,
                        onCollapse: () {},
                        onToggleSet: (_) => toggleSetTapped = true,
                        onToggleSetTimer: (_) => timerTapped = true,
                        onUpdateSet: _noopUpdateSet,
                        onAddSet: () {},
                        onDone: () => doneTapped = true,
                        onAddRest15: () {},
                        onSkipRest: () {},
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Read-only banner visible with Start button
      expect(find.text('Start the workout timer to log sets'), findsNWidgets(2));
      expect(find.text('Start'), findsOneWidget);

      // Every TextField (4 strength + 5 treadmill = 9) is disabled
      final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields.length, 9);
      expect(fields.every((f) => f.enabled == false), isTrue);

      // Extra set remove icon hidden while read-only
      expect(find.byIcon(Icons.delete_outline), findsNothing);

      // Tapping ticks, timer, Add Set, Done does nothing
      await tester.tap(find.byIcon(Icons.check).first);
      await tester.tap(find.byIcon(Icons.play_arrow).first);
      await tester.tap(find.text('Add Set'));
      await tester.tap(find.text('Done').first);
      await tester.pumpAndSettle();
      expect(toggleSetTapped, isFalse);
      expect(timerTapped, isFalse);
      expect(addSetTapped, isFalse);
      expect(doneTapped, isFalse);

      // Tapping Start invokes callback
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(startTapped, isTrue);
    },
  );

  testWidgets(
    'Done button stays disabled until every set in the exercise is completed',
    (tester) async {
      var sets = const [
        HomeSetEntry(setNumber: 1),
        HomeSetEntry(setNumber: 2),
      ];
      var doneCount = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.fromType(AppThemeType.darkGym),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (ctx) {
                  SizeConfig.instance.init(ctx);
                  return Scaffold(
                    body: SingleChildScrollView(
                      child: ActiveExerciseCard(
                        item: HomeExerciseItem(
                          id: 'ex_1',
                          name: 'Barbell Bench Press',
                          category: 'Chest',
                          equipment: 'Barbell',
                          sets: sets,
                        ),
                        showRestStrip: false,
                        restRemainingSeconds: 0,
                        isWorkoutRunning: true,
                        onCollapse: () {},
                        onToggleSet: (setNum) {
                          setState(() {
                            sets = [
                              for (final s in sets)
                                if (s.setNumber == setNum)
                                  s.copyWith(isCompleted: !s.isCompleted)
                                else
                                  s,
                            ];
                          });
                        },
                        onUpdateSet: _noopUpdateSet,
                        onAddSet: () {},
                        onDone: () => doneCount++,
                        onAddRest15: () {},
                        onSkipRest: () {},
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      // 0/2 sets -> Done disabled
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(doneCount, 0);

      // 1/2 sets -> Done still disabled
      await tester.tap(find.byIcon(Icons.check).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(doneCount, 0);

      // 2/2 sets -> Done enabled and fires callback
      await tester.tap(find.byIcon(Icons.check).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(doneCount, 1);
    },
  );
}
