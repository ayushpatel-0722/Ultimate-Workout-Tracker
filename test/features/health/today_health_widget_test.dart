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
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_bloc.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_event.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/data/repositories/health_repository.dart';
import 'package:ultimateworkouttracker/features/health/data/services/health_service.dart';
import 'package:ultimateworkouttracker/features/health/widgets/today_health_widget.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class MockHealthService extends Mock implements HealthService {}

void main() {
  late MockHealthService service;
  late SharedPreferences prefs;
  late HealthRepository repository;
  late HealthBloc healthBloc;
  late SettingsCubit settingsCubit;

  final now = DateTime(2026, 12, 25, 10, 0);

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
    repository = HealthRepository(service: service, prefs: prefs);
    healthBloc = HealthBloc(repository: repository);
    settingsCubit = SettingsCubit(SettingsRepository(prefs));
  });

  tearDown(() async {
    await healthBloc.close();
    await getIt.reset();
  });

  Future<void> pumpTodayWidget(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<HealthBloc>.value(value: healthBloc),
          BlocProvider<SettingsCubit>.value(value: settingsCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routes: {
            AppRoutes.health: (_) => const Scaffold(body: Text('Health Page')),
          },
          home: Builder(
            builder: (ctx) {
              SizeConfig.instance.init(ctx);
              return const Scaffold(
                body: SingleChildScrollView(child: TodayHealthWidget()),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows Connect Your Health when disconnected and navigates to Health Service', (
    tester,
  ) async {
    healthBloc.add(const LoadTodayHealth());
    await pumpTodayWidget(tester);

    expect(find.text('Connect Your Health'), findsOneWidget);
    expect(find.text('Connect Health'), findsOneWidget);

    await tester.tap(find.text('Connect Health'));
    await tester.pumpAndSettle();
    expect(find.text('Health Page'), findsOneWidget);
  });

  testWidgets('shows empty state when connected with no recorded activity', (
    tester,
  ) async {
    await prefs.setBool(AppConstants.prefHealthConnected, true);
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
        date: now,
        syncedAt: now,
        stepGoal: 10000,
        calorieGoalKcal: 600,
        sleepGoalMinutes: 480,
      ),
    );

    healthBloc.add(const LoadTodayHealth());
    await pumpTodayWidget(tester);

    expect(find.text('No health activity recorded yet.'), findsOneWidget);
  });

  testWidgets('renders today metrics on mobile and tablet sizes cleanly', (
    tester,
  ) async {
    await prefs.setBool(AppConstants.prefHealthConnected, true);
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
        date: now,
        syncedAt: now,
        stepGoal: 10000,
        calorieGoalKcal: 600,
        sleepGoalMinutes: 480,
        steps: 8500,
        totalDistanceMeters: 5200,
        walkingDistanceMeters: 3100,
        runningDistanceMeters: 2100,
        activeCaloriesKcal: 450,
        totalCaloriesKcal: 1950,
        exerciseDurationMinutes: 45,
        exerciseCount: 1,
        latestHeartRate: HealthHeartRateSample(
          timestamp: now,
          bpm: 75,
          sourceName: 'Watch',
        ),
        lastNightSleep: HealthSleepSession(
          start: now.subtract(const Duration(hours: 8)),
          end: now.subtract(const Duration(minutes: 30)),
          durationMinutes: 450,
          sourceName: 'Watch',
        ),
        latestWeightKg: 74.5,
        latestSpo2Pct: 98,
      ),
    );

    healthBloc.add(const LoadTodayHealth());
    await pumpTodayWidget(tester, size: const Size(360, 640));

    expect(find.text("Today's Health Activity"), findsOneWidget);
    expect(find.text('8,500'), findsOneWidget);
    expect(find.text('5.20 km'), findsOneWidget);
    expect(find.text('450 kcal'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('75 BPM'), findsOneWidget);
    expect(find.text('7h 30m'), findsOneWidget);
    expect(find.text('Weight 74.5 kg'), findsOneWidget);
    expect(find.text('SpO2 98%'), findsOneWidget);

    // Also test tablet width (3-column grid)
    await pumpTodayWidget(tester, size: const Size(900, 800));
    expect(find.text("Today's Health Activity"), findsOneWidget);
  });
}
