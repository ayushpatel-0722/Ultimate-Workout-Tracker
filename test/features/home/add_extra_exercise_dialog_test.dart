import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/features/home/widgets/add_extra_exercise_dialog.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'AddExtraExerciseDialog requires selecting category first then existing exercise',
    (tester) async {
      final now = DateTime(2026, 12, 23);
      final categories = [
        Category(id: 'cat_chest', name: 'Chest', sortOrder: 1, createdAt: now),
        Category(id: 'cat_back', name: 'Back', sortOrder: 2, createdAt: now),
      ];
      final exercises = [
        Exercise(
          id: 'ex_bench',
          name: 'Barbell Bench Press',
          categoryId: 'cat_chest',
          createdAt: now,
          updatedAt: now,
        ),
        Exercise(
          id: 'ex_pullup',
          name: 'Pull-up',
          categoryId: 'cat_back',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      String? result;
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
                      result = await showDialog<String>(
                        context: context,
                        builder: (_) => AddExtraExerciseDialog(
                          categories: categories,
                          exercises: exercises,
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Add button disabled initially
      final addButton = find.widgetWithText(ElevatedButton, 'Add');
      expect(tester.widget<ElevatedButton>(addButton).onPressed, isNull);

      // Select Category = Back
      await tester.tap(find.text('Select category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back').last);
      await tester.pumpAndSettle();

      // Select Exercise = Pull-up
      await tester.tap(find.text('Select exercise'));
      await tester.pumpAndSettle();
      expect(find.text('Barbell Bench Press'), findsNothing);
      await tester.tap(find.text('Pull-up').last);
      await tester.pumpAndSettle();

      expect(tester.widget<ElevatedButton>(addButton).onPressed, isNotNull);
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      expect(result, 'ex_pullup');
    },
  );
}
