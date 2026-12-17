import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_drawer.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_bloc.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/data/repositories/health_repository.dart';
import 'package:ultimateworkouttracker/features/health/data/services/health_service.dart';
import 'package:ultimateworkouttracker/features/health/view/health_screen.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class MockHealthService extends Mock implements HealthService {}

void main() {
  late MockHealthService service;
  late SharedPreferences prefs;
  late HealthRepository repository;
  late SettingsCubit settingsCubit;

  final now = DateTime(2026, 12, 24, 16, 0);

  setUpAll(() {
    registerFallbackValue(
      HealthDateRange.fromPreset(HealthDateFilterPreset.today),
    );
    registerFallbackValue(HealthCategory.defaultEnabled);
    registerFallbackValue(
      const HealthPermissionReport(
        grantedCategories: {},
        deniedCategories: {},
        isReadStatusOpaque: false,
        hasRequestedBefore: false,
      ),
    );
  });

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    service = MockHealthService();
    when(() => service.currentPlatform)
        .thenReturn(NativeHealthPlatform.healthConnect);
    when(() => service.checkAvailability())
        .thenAnswer((_) async => HealthPlatformAvailability.available);
    when(() => service.inspectPermissions(any())).thenAnswer(
      (_) async => HealthPermissionReport(
        grantedCategories: HealthCategory.defaultEnabled,
        deniedCategories: const {},
        isReadStatusOpaque: false,
        hasRequestedBefore: true,
      ),
    );
    when(
      () => service.fetchTodaySummary(
        enabledCategories: any(named: 'enabledCategories'),
        permissionReport: any(named: 'permissionReport'),
        stepGoal: any(named: 'stepGoal'),
        calorieGoalKcal: any(named: 'calorieGoalKcal'),
        sleepGoalMinutes: any(named: 'sleepGoalMinutes'),
      ),
    ).thenAnswer(
      (_) async => TodayHealthSummary(
        date: DateTime(now.year, now.month, now.day),
        syncedAt: now,
        stepGoal: 10000,
        calorieGoalKcal: 600,
        sleepGoalMinutes: 480,
      ),
    );
    repository = HealthRepository(service: service, prefs: prefs);
    settingsCubit = SettingsCubit(SettingsRepository(prefs));

    getIt
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<HealthService>(service)
      ..registerSingleton<HealthRepository>(repository)
      ..registerSingleton<SettingsCubit>(settingsCubit)
      ..registerFactory<HealthBloc>(() => HealthBloc(repository: repository));
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpHealthScreen(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      BlocProvider<SettingsCubit>.value(
        value: settingsCubit,
        child: MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (ctx) {
              SizeConfig.instance.init(ctx);
              return const HealthScreen();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders dashboard cards cleanly with full data on small screen', (
    tester,
  ) async {
    await prefs.setBool(AppConstants.prefHealthConnected, true);
    when(
      () => service.fetchSnapshot(
        range: any(named: 'range'),
        enabledCategories: any(named: 'enabledCategories'),
        stepGoal: any(named: 'stepGoal'),
      ),
    ).thenAnswer(
      (_) async => HealthSyncSnapshot(
        range: HealthDateRange.fromPreset(
          HealthDateFilterPreset.today,
          nowOverride: now,
        ),
        syncedAt: now,
        activity: const HealthActivitySummary(
          steps: 6500,
          stepGoal: 10000,
          distanceMeters: 4850,
          activeCaloriesKcal: 340,
          totalCaloriesKcal: 1950,
        ),
        heartRates: [
          HealthHeartRateSample(timestamp: now, bpm: 78, sourceName: 'Watch'),
        ],
        sleepSessions: [
          HealthSleepSession(
            start: now.subtract(const Duration(hours: 8)),
            end: now,
            durationMinutes: 480,
            sourceName: 'Health Connect',
          ),
        ],
        body: const HealthBodySummary(
          latestWeightKg: 75,
          latestHeightCm: 175,
        ),
        vitals: [
          HealthVitalReading(
            label: 'Blood Oxygen (SpO2)',
            formattedValue: '99',
            unit: '%',
            timestamp: now,
            sourceName: 'Watch',
          ),
        ],
        exercises: [
          HealthExerciseRecord(
            activityName: 'Running',
            start: now.subtract(const Duration(hours: 2)),
            end: now.subtract(const Duration(hours: 1)),
            durationMinutes: 60,
            sourceName: 'Watch',
          ),
        ],
        isFromCache: false,
      ),
    );

    await pumpHealthScreen(tester, size: const Size(360, 640));

    expect(find.text('Health Service'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Daily Activity Overview'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Daily Activity Overview'), findsOneWidget);
    expect(find.text('6,500'), findsOneWidget);
    expect(find.text('Latest Heart Rate'), findsOneWidget);
    expect(find.text('78'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Body Measurements'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Body Measurements'), findsOneWidget);
    expect(find.text('24.5'), findsOneWidget);
  });

  testWidgets('shows empty state when connected with no records', (
    tester,
  ) async {
    await prefs.setBool(AppConstants.prefHealthConnected, true);
    when(
      () => service.fetchSnapshot(
        range: any(named: 'range'),
        enabledCategories: any(named: 'enabledCategories'),
        stepGoal: any(named: 'stepGoal'),
      ),
    ).thenAnswer(
      (_) async => HealthSyncSnapshot(
        range: HealthDateRange.fromPreset(
          HealthDateFilterPreset.today,
          nowOverride: now,
        ),
        syncedAt: now,
        activity: null,
        heartRates: const [],
        sleepSessions: const [],
        body: null,
        vitals: const [],
        exercises: const [],
        isFromCache: false,
      ),
    );

    await pumpHealthScreen(tester);
    await tester.scrollUntilVisible(
      find.text('No health records found'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No health records found'), findsOneWidget);
    expect(find.text('Manage Permissions'), findsNWidgets(2));
  });

  testWidgets('navigates from HealthScreen drawer to Home and other screens', (
    tester,
  ) async {
    await prefs.setBool(AppConstants.prefHealthConnected, true);
    when(
      () => service.fetchSnapshot(
        range: any(named: 'range'),
        enabledCategories: any(named: 'enabledCategories'),
        stepGoal: any(named: 'stepGoal'),
      ),
    ).thenAnswer(
      (_) async => HealthSyncSnapshot(
        range: HealthDateRange.fromPreset(
          HealthDateFilterPreset.today,
          nowOverride: now,
        ),
        syncedAt: now,
        activity: null,
        heartRates: const [],
        sleepSessions: const [],
        body: null,
        vitals: const [],
        exercises: const [],
        isFromCache: false,
      ),
    );

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      BlocProvider<SettingsCubit>.value(
        value: settingsCubit,
        child: MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: AppRoutes.home,
          routes: {
            AppRoutes.home: (ctx) {
              SizeConfig.instance.init(ctx);
              return Scaffold(
                appBar: AppBar(title: const Text('Home Target')),
                drawer: const AppDrawer(currentRoute: AppRoutes.home),
                body: const Center(child: Text('Home Body')),
              );
            },
            AppRoutes.health: (ctx) {
              SizeConfig.instance.init(ctx);
              return const HealthScreen();
            },
            AppRoutes.settings: (ctx) {
              SizeConfig.instance.init(ctx);
              return Scaffold(
                appBar: AppBar(title: const Text('Settings Target')),
                drawer: const AppDrawer(currentRoute: AppRoutes.settings),
                body: const Center(child: Text('Settings Body')),
              );
            },
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Home -> Drawer -> Health Service
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Health Service'));
    await tester.pumpAndSettle();
    expect(find.text('Health Service'), findsOneWidget);

    // Tapping currently selected item in Drawer just closes Drawer cleanly
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    await tester.tap(find.text('Health Service').last);
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);

    // Health Service -> Drawer -> Settings
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings Target'), findsOneWidget);

    // Settings -> Drawer -> Health Service -> Drawer -> Home
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Health Service'));
    await tester.pumpAndSettle();
    expect(find.text('Health Service'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Home Target'), findsOneWidget);
  });
}
