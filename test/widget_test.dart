import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/app.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_bloc.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
    getIt.unregister<HomeBloc>();
    getIt.registerFactory<HomeBloc>(
      () => HomeBloc(clock: () => DateTime(2026, 12, 18, 9, 0)),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('GymTrackerApp renders Home screen with real weekday and opens Drawer', (
    tester,
  ) async {
    await tester.pumpWidget(const GymTrackerApp(initialRoute: AppRoutes.home));
    await tester.pumpAndSettle();

    expect(find.text('Friday'), findsOneWidget);
    expect(find.text('No exercises planned for Friday'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Offline profile'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Manage Routines'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('All Exercises'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('My Body'), findsOneWidget);
    expect(find.text('Health Service'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Gym Tracker v1.2 · Works offline'), findsOneWidget);
    expect(find.byType(Drawer), findsOneWidget);
  });
}
