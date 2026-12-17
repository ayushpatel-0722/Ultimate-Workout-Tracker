import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';

void main() {
  final lightTheme = ThemeData.light(useMaterial3: true);
  final darkTheme = AppTheme.fromType(AppThemeType.darkGym);

  Future<void> pumpInBothThemes(WidgetTester tester, Widget child) async {
    for (final theme in [lightTheme, darkTheme]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      );
      await tester.pump();
    }
  }

  testWidgets(
    'Buttons render in light/dark, fire callbacks, and respect disabled',
    (tester) async {
      var tapped = 0;
      await pumpInBothThemes(
        tester,
        Column(
          children: [
            AppButtonPrimary(label: 'Primary', onPressed: () => tapped++),
            const AppButtonPrimary(label: 'Disabled', onPressed: null),
            AppButtonOutlined(label: 'Outlined', onPressed: () => tapped++),
            AppButtonText(label: 'TextBtn', onPressed: () => tapped++),
            AppIconButton(
              icon: Icons.add,
              tooltip: 'Add',
              onPressed: () => tapped++,
            ),
          ],
        ),
      );

      await tester.tap(find.text('Primary'));
      await tester.tap(find.text('Disabled'));
      await tester.tap(find.text('Outlined'));
      await tester.tap(find.text('TextBtn'));
      await tester.tap(find.byTooltip('Add'));
      expect(tapped, 4);
    },
  );

  testWidgets(
    'Cards, StatTile, Chips, SegmentedToggle, SectionHeader, ListTile',
    (tester) async {
      var chipIdx = -1;
      var segIdx = -1;
      await pumpInBothThemes(
        tester,
        Column(
          children: [
            const AppSectionHeader(title: 'SECTION'),
            AppCard(
              onTap: () {},
              child: const AppListTile(title: 'Row', subtitle: 'Sub'),
            ),
            const AppStatTile(label: 'Best', value: '80 kg', showTrophy: true),
            AppFilterChipRow(
              items: const ['All', 'Chest'],
              selectedIndex: 0,
              onSelected: (i) => chipIdx = i,
            ),
            AppSegmentedToggle(
              labels: const ['List', 'Calendar'],
              selectedIndex: 0,
              onChanged: (i) => segIdx = i,
            ),
          ],
        ),
      );

      await tester.tap(find.text('Chest'));
      await tester.tap(find.text('Calendar'));
      expect(chipIdx, 1);
      expect(segIdx, 1);
    },
  );

  testWidgets(
    'Inputs, Stepper, EmptyState, ProgressBar, SheetShell, ChartCard, SwipeToDelete, ConfirmDialog',
    (tester) async {
      num stepperVal = 3;
      var dismissed = false;
      await pumpInBothThemes(
        tester,
        Column(
          children: [
            const AppTextField(label: 'Weight', suffixText: 'kg'),
            AppDropdownField<String>(
              label: 'Eq',
              value: 'Barbell',
              items: const [
                DropdownMenuItem(value: 'Barbell', child: Text('Barbell')),
              ],
              onChanged: (_) {},
            ),
            AppNumberStepper(
              value: stepperVal,
              min: 1,
              max: 5,
              onChanged: (v) => stepperVal = v,
            ),
            const AppProgressBar(value: 0.5),
            const AppEmptyState(
              icon: Icons.info,
              title: 'Empty',
              subtitle: 'Nothing here',
            ),
            AppBottomSheetShell(
              title: 'Sheet',
              stepLabel: 'Step 1 of 3',
              child: const Text('Body'),
            ),
            AppLineChartCard(
              title: 'Trend',
              spots: const [FlSpot(0, 10), FlSpot(1, 20)],
              xLabels: const ['D1', 'D2'],
              emptyTitle: 'Empty',
            ),
            AppSwipeToDelete(
              itemKey: const ValueKey('swipe_1'),
              onDismissed: () => dismissed = true,
              child: const Text('Swipe me'),
            ),
          ],
        ),
      );

      await tester.tap(find.byTooltip('Increase'));
      expect(stepperVal, 4);
      await tester.ensureVisible(find.text('Swipe me'));
      await tester.drag(find.text('Swipe me'), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(dismissed, isTrue);
    },
  );
}
