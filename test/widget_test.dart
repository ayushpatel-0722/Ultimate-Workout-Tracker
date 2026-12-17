import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/app.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('GymTrackerApp renders Home screen and opens Drawer', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GymTrackerApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Home Workout Logger'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Manage Routines'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('All Exercises'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('My Body'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byType(Drawer), findsOneWidget);
  });
}
