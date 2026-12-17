import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';
import 'package:ultimateworkouttracker/features/home/widgets/all_done_prompt_dialog.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'AllDonePromptDialog offers Complete & stop timer or Add extra exercise',
    (tester) async {
      const state = HomeState(
        status: HomeStatus.running,
        elapsedSeconds: 1810,
        exercises: [
          HomeExerciseItem(
            id: 'ex_1',
            name: 'Barbell Bench Press',
            category: 'Chest',
            isDone: true,
            sets: [
              HomeSetEntry(
                setNumber: 1,
                reps: 10,
                weightKg: 60,
                isCompleted: true,
              ),
            ],
          ),
        ],
      );

      AllDonePromptAction? action;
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
                      action = await showDialog<AllDonePromptAction>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const AllDonePromptDialog(
                          state: state,
                          weightUnit: WeightUnit.kg,
                        ),
                      );
                    },
                    child: const Text('Prompt'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Prompt'));
      await tester.pumpAndSettle();

      expect(find.text('All exercises done!'), findsOneWidget);
      expect(find.text('1 / 1'), findsWidgets);
      expect(find.text('600 kg'), findsOneWidget);

      // Tapping outside the dialog does NOT dismiss it.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('All exercises done!'), findsOneWidget);

      await tester.tap(find.text('Add extra exercise'));
      await tester.pumpAndSettle();
      expect(action, AllDonePromptAction.addExtra);

      await tester.tap(find.text('Prompt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Complete & stop timer'));
      await tester.pumpAndSettle();
      expect(action, AllDonePromptAction.completeWorkout);
    },
  );
}
