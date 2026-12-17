import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';
import 'package:ultimateworkouttracker/features/home/widgets/finish_workout_dialog.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'FinishWorkoutDialog shows today report and handles Keep going vs Finish workout',
    (tester) async {
      const state = HomeState(
        status: HomeStatus.running,
        weekday: 3,
        dayTitle: 'Wednesday',
        routineName: 'Back & Biceps',
        elapsedSeconds: 2535, // 42m 15s -> "42 min"
        startedAtLabel: 'Started 6:30 PM',
        exercises: [
          HomeExerciseItem(
            id: 'ex_lat',
            name: 'Lat Pulldown',
            category: 'Back',
            isDone: true,
            sets: [
              HomeSetEntry(
                setNumber: 1,
                reps: 10,
                weightKg: 40,
                isCompleted: true,
              ),
              HomeSetEntry(
                setNumber: 2,
                reps: 10,
                weightKg: 40,
                isCompleted: true,
              ),
              HomeSetEntry(
                setNumber: 3,
                reps: 10,
                weightKg: 40,
                isCompleted: false,
              ),
            ],
          ),
          HomeExerciseItem(
            id: 'ex_curl',
            name: 'Barbell Curl',
            category: 'Biceps',
            isDone: false,
            sets: [
              HomeSetEntry(
                setNumber: 1,
                reps: 12,
                weightKg: 20,
                isCompleted: false,
              ),
            ],
          ),
        ],
      );

      bool? confirmed;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              SizeConfig.instance.init(context);
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      confirmed = await showDialog<bool>(
                        context: context,
                        builder: (_) => const FinishWorkoutDialog(
                          state: state,
                          weightUnit: WeightUnit.kg,
                        ),
                      );
                    },
                    child: const Text('Stop'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();

      expect(find.text('Finish workout?'), findsOneWidget);
      expect(find.text('Wednesday · Back & Biceps'), findsOneWidget);
      expect(find.text('42 min'), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('2 / 4'), findsOneWidget);
      expect(find.text('800 kg'), findsOneWidget);
      expect(find.text('Lat Pulldown'), findsOneWidget);
      expect(find.text('2 sets · 800 kg'), findsOneWidget);
      expect(find.text('Barbell Curl'), findsNothing);

      await tester.tap(find.text('Keep going'));
      await tester.pumpAndSettle();
      expect(confirmed, isFalse);

      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish workout'));
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);
    },
  );
}
