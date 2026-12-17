import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';
import 'package:ultimateworkouttracker/features/home/widgets/streak_celebration_dialog.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'StreakCelebrationDialog animates streak increase, renders week strip, and dismisses',
    (tester) async {
      final data = StreakCelebrationData(
        previousStreak: 2,
        currentStreak: 3,
        longestStreak: 3,
        isNewRecord: true,
        duration: const Duration(minutes: 42),
        doneExercises: 5,
        totalExercises: 5,
        completedSets: 15,
        totalVolumeKg: 4340,
        weekDays: [
          StreakWeekDay(
            date: DateTime(2026, 12, 21),
            weekday: 1,
            workedOut: false,
            isRestDay: false,
            isToday: false,
            isFuture: false,
          ),
          StreakWeekDay(
            date: DateTime(2026, 12, 22),
            weekday: 2,
            workedOut: false,
            isRestDay: false,
            isToday: false,
            isFuture: false,
          ),
          StreakWeekDay(
            date: DateTime(2026, 12, 23),
            weekday: 3,
            workedOut: true,
            isRestDay: false,
            isToday: false,
            isFuture: false,
          ),
          StreakWeekDay(
            date: DateTime(2026, 12, 24),
            weekday: 4,
            workedOut: true,
            isRestDay: false,
            isToday: false,
            isFuture: false,
          ),
          StreakWeekDay(
            date: DateTime(2026, 12, 25),
            weekday: 5,
            workedOut: true,
            isRestDay: false,
            isToday: true,
            isFuture: false,
          ),
          StreakWeekDay(
            date: DateTime(2026, 12, 26),
            weekday: 6,
            workedOut: false,
            isRestDay: false,
            isToday: false,
            isFuture: true,
          ),
          StreakWeekDay(
            date: DateTime(2026, 12, 27),
            weekday: 7,
            workedOut: false,
            isRestDay: true,
            isToday: false,
            isFuture: true,
          ),
        ],
      );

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
                    onPressed: () => StreakCelebrationDialog.show(
                      context,
                      data: data,
                      weightUnit: WeightUnit.kg,
                    ),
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

      expect(find.text('New personal best!'), findsOneWidget);
      expect(find.text('🏆 Record streak'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('DAYS STREAK'), findsOneWidget);
      expect(find.text('🏆 3 days'), findsOneWidget);
      expect(find.text('42 min · 4340 kg'), findsOneWidget);

      await tester.tap(find.text('Awesome'));
      await tester.pumpAndSettle();

      expect(find.text('New personal best!'), findsNothing);
    },
  );
}
