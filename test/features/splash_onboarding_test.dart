import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/app.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/features/onboarding/cubit/onboarding_cubit.dart';

void main() {
  Future<void> initTestDi({bool onboardingSeen = false}) async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues(
      onboardingSeen ? {OnboardingCubit.onboardingSeenKey: true} : {},
    );
    await configureDependencies();
  }

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('first launch shows splash then fades to onboarding', (
    tester,
  ) async {
    await initTestDi(onboardingSeen: false);
    await tester.pumpWidget(const GymTrackerApp());

    // Splash renders poster image without extra overlay text.
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Track every rep, beat last time.'), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Track every rep, beat last time.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('returning launch shows splash then fades to Home', (
    tester,
  ) async {
    await initTestDi(onboardingSeen: true);
    await tester.pumpWidget(const GymTrackerApp());

    expect(find.byType(Image), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Home Workout Logger'), findsOneWidget);
  });

  testWidgets('Skip saves onboarding_seen and navigates to Home', (
    tester,
  ) async {
    await initTestDi(onboardingSeen: false);
    await tester.pumpWidget(
      const GymTrackerApp(initialRoute: AppRoutes.onboarding),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    final prefs = getIt<SharedPreferences>();
    expect(OnboardingCubit.isOnboardingSeen(prefs), isTrue);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets(
    'last slide button saves flag and opens Manage Routines over Home',
    (tester) async {
      await initTestDi(onboardingSeen: false);
      await tester.pumpWidget(
        const GymTrackerApp(initialRoute: AppRoutes.onboarding),
      );
      await tester.pumpAndSettle();

      // Advance slides 1 -> 2 -> 3 -> 4.
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }

      expect(find.text('See progress'), findsOneWidget);
      expect(find.text('Set up my first routine'), findsOneWidget);

      await tester.tap(find.text('Set up my first routine'));
      await tester.pumpAndSettle();

      final prefs = getIt<SharedPreferences>();
      expect(OnboardingCubit.isOnboardingSeen(prefs), isTrue);
      expect(find.text('Manage Routines'), findsWidgets);

      // Back from Manage Routines returns to Home under it in the back stack.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Today'), findsOneWidget);
    },
  );

  testWidgets('no overflow on 360x640 screen with large text scale', (
    tester,
  ) async {
    await initTestDi(onboardingSeen: false);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
        child: const GymTrackerApp(initialRoute: AppRoutes.onboarding),
      ),
    );
    await tester.pumpAndSettle();

    for (var i = 0; i < 3; i++) {
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}
