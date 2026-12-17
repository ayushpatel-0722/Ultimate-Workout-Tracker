import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_bloc.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_event.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_state.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/data/repositories/health_repository.dart';
import 'package:ultimateworkouttracker/features/health/data/services/health_service.dart';

class MockHealthService extends Mock implements HealthService {}

void main() {
  late MockHealthService service;
  late SharedPreferences prefs;
  late HealthRepository repository;

  final now = DateTime(2026, 12, 24, 16, 0);

  HealthSyncSnapshot sampleSnapshot({bool empty = false}) {
    final range = HealthDateRange.fromPreset(
      HealthDateFilterPreset.today,
      nowOverride: now,
    );
    if (empty) {
      return HealthSyncSnapshot(
        range: range,
        syncedAt: now,
        activity: null,
        heartRates: const [],
        sleepSessions: const [],
        body: null,
        vitals: const [],
        exercises: const [],
        isFromCache: false,
      );
    }
    return HealthSyncSnapshot(
      range: range,
      syncedAt: now,
      activity: const HealthActivitySummary(
        steps: 8420,
        stepGoal: 10000,
        distanceMeters: 6250,
        activeCaloriesKcal: 420,
        totalCaloriesKcal: 2150,
      ),
      heartRates: [
        HealthHeartRateSample(
          timestamp: now.subtract(const Duration(hours: 2)),
          bpm: 72,
          sourceName: 'Watch',
        ),
        HealthHeartRateSample(
          timestamp: now,
          bpm: 84,
          sourceName: 'Watch',
        ),
      ],
      sleepSessions: [
        HealthSleepSession(
          start: now.subtract(const Duration(hours: 10)),
          end: now.subtract(const Duration(hours: 2, minutes: 30)),
          durationMinutes: 450,
          sourceName: 'Health Connect',
          deepMinutes: 110,
          lightMinutes: 250,
          remMinutes: 90,
        ),
      ],
      body: HealthBodySummary(
        latestWeightKg: 74.5,
        latestWeightAt: now,
        latestHeightCm: 175,
        latestHeightAt: now,
        weightHistory: [
          HealthWeightSample(
            timestamp: now.subtract(const Duration(days: 5)),
            weightKg: 75.2,
            sourceName: 'Scale',
          ),
          HealthWeightSample(
            timestamp: now,
            weightKg: 74.5,
            sourceName: 'Scale',
          ),
        ],
      ),
      vitals: [
        HealthVitalReading(
          label: 'Blood Oxygen (SpO2)',
          formattedValue: '98',
          unit: '%',
          timestamp: now,
          sourceName: 'Watch',
        ),
      ],
      exercises: [
        HealthExerciseRecord(
          activityName: 'Strength Training',
          start: now.subtract(const Duration(hours: 3)),
          end: now.subtract(const Duration(hours: 2)),
          durationMinutes: 60,
          sourceName: 'Gym Tracker',
          caloriesKcal: 360,
        ),
      ],
      isFromCache: false,
    );
  }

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
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    service = MockHealthService();
    when(() => service.currentPlatform)
        .thenReturn(NativeHealthPlatform.healthConnect);
    when(() => service.revokeAndroidPermissions()).thenAnswer((_) async {});
    when(() => service.openNativeHealthSettings()).thenAnswer((_) async => true);
    when(() => service.installOrUpdateHealthConnect())
        .thenAnswer((_) async {});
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
  });

  test('reports platformUnavailable when OS health platform unsupported', () async {
    when(() => service.checkAvailability())
        .thenAnswer((_) async => HealthPlatformAvailability.unavailable);

    final bloc = HealthBloc(repository: repository);
    bloc.add(const InitializeHealth());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.phase, HealthSyncPhase.platformUnavailable);
    expect(bloc.state.isConnected, isFalse);
    await bloc.close();
  });

  test('reports healthConnectInstallRequired when Health Connect missing', () async {
    when(() => service.checkAvailability()).thenAnswer(
      (_) async => HealthPlatformAvailability.installOrUpdateRequired,
    );

    final bloc = HealthBloc(repository: repository);
    bloc.add(const InitializeHealth());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.phase, HealthSyncPhase.healthConnectInstallRequired);
    bloc.add(const InstallHealthConnect());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    verify(() => service.installOrUpdateHealthConnect()).called(1);
    await bloc.close();
  });

  test('connects, syncs records, changes date filters with cache, and disconnects cleanly', () async {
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
    when(() => service.requestPermissions(any())).thenAnswer(
      (_) async => HealthPermissionReport(
        grantedCategories: HealthCategory.defaultEnabled,
        deniedCategories: const {},
        isReadStatusOpaque: false,
        hasRequestedBefore: true,
      ),
    );
    when(
      () => service.fetchSnapshot(
        range: any(named: 'range'),
        enabledCategories: any(named: 'enabledCategories'),
        stepGoal: any(named: 'stepGoal'),
      ),
    ).thenAnswer((_) async => sampleSnapshot());

    final bloc = HealthBloc(repository: repository);
    bloc.add(const InitializeHealth());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.phase, HealthSyncPhase.notConnected);

    bloc.add(const ConnectHealth());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.phase, HealthSyncPhase.dataLoaded);
    expect(bloc.state.isConnected, isTrue);
    expect(bloc.state.snapshot?.activity?.steps, 8420);
    expect(bloc.state.snapshot?.body?.calculatedBmi, closeTo(24.3, 0.1));

    // Switch filter to Last 7 Days
    bloc.add(const SelectDateFilter(HealthDateFilterPreset.last7Days));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.selectedFilter, HealthDateFilterPreset.last7Days);

    // Sync Now bypasses cache
    bloc.add(const SyncHealthNow());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.snapshot?.isFromCache, isFalse);

    // Disconnect wipes volatile snapshot & updates connection flag
    bloc.add(const DisconnectHealth());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.phase, HealthSyncPhase.notConnected);
    expect(bloc.state.isConnected, isFalse);
    expect(bloc.state.snapshot, isNull);
    expect(prefs.getBool(AppConstants.prefHealthConnected), isFalse);

    await bloc.close();
  });

  test('detects partial permissions and handles revoked permissions on resume', () async {
    when(() => service.checkAvailability())
        .thenAnswer((_) async => HealthPlatformAvailability.available);
    when(() => service.requestPermissions(any())).thenAnswer(
      (_) async => const HealthPermissionReport(
        grantedCategories: {HealthCategory.activity},
        deniedCategories: {HealthCategory.heartRate, HealthCategory.sleep},
        isReadStatusOpaque: false,
        hasRequestedBefore: true,
      ),
    );
    when(() => service.inspectPermissions(any())).thenAnswer(
      (_) async => const HealthPermissionReport(
        grantedCategories: {HealthCategory.activity},
        deniedCategories: {HealthCategory.heartRate, HealthCategory.sleep},
        isReadStatusOpaque: false,
        hasRequestedBefore: true,
      ),
    );
    when(
      () => service.fetchSnapshot(
        range: any(named: 'range'),
        enabledCategories: any(named: 'enabledCategories'),
        stepGoal: any(named: 'stepGoal'),
      ),
    ).thenAnswer((_) async => sampleSnapshot());

    final bloc = HealthBloc(repository: repository);
    bloc.add(const ConnectHealth());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.phase, HealthSyncPhase.partiallyAuthorized);

    // Simulate user revoking all permissions in Android Settings
    when(() => service.inspectPermissions(any())).thenAnswer(
      (_) async => HealthPermissionReport(
        grantedCategories: const {},
        deniedCategories: HealthCategory.defaultEnabled,
        isReadStatusOpaque: false,
        hasRequestedBefore: true,
      ),
    );
    bloc.add(const RefreshHealthOnResume());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.phase, HealthSyncPhase.permissionDenied);
    expect(bloc.state.isConnected, isFalse);

    await bloc.close();
  });

  test('handles empty health records cleanly without inventing data', () async {
    await prefs.setBool(AppConstants.prefHealthConnected, true);
    when(() => service.checkAvailability())
        .thenAnswer((_) async => HealthPlatformAvailability.available);
    when(() => service.inspectPermissions(any())).thenAnswer(
      (_) async => HealthPermissionReport(
        grantedCategories: HealthCategory.defaultEnabled,
        deniedCategories: const {},
        isReadStatusOpaque: true,
        hasRequestedBefore: true,
      ),
    );
    when(
      () => service.fetchSnapshot(
        range: any(named: 'range'),
        enabledCategories: any(named: 'enabledCategories'),
        stepGoal: any(named: 'stepGoal'),
      ),
    ).thenAnswer((_) async => sampleSnapshot(empty: true));

    final bloc = HealthBloc(repository: repository);
    bloc.add(const InitializeHealth());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.phase, HealthSyncPhase.empty);
    expect(bloc.state.snapshot?.isEmpty, isTrue);
    await bloc.close();
  });

  test('LoadTodayHealth loads, caches, and preserves todaySummary across filter switches', () async {
    final liveNow = DateTime.now();
    await prefs.setBool(AppConstants.prefHealthConnected, true);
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
      () => service.fetchSnapshot(
        range: any(named: 'range'),
        enabledCategories: any(named: 'enabledCategories'),
        stepGoal: any(named: 'stepGoal'),
      ),
    ).thenAnswer((_) async => sampleSnapshot());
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
        date: DateTime(liveNow.year, liveNow.month, liveNow.day),
        syncedAt: liveNow,
        stepGoal: 10000,
        calorieGoalKcal: 600,
        sleepGoalMinutes: 480,
        steps: 8500,
        activeCaloriesKcal: 450,
      ),
    );

    final bloc = HealthBloc(repository: repository);
    bloc.add(const InitializeHealth());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.todaySummary?.steps, 8500);
    // Second non-forced LoadTodayHealth hits the 2-min TTL cache (only 1 service call).
    bloc.add(const LoadTodayHealth());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    verify(
      () => service.fetchTodaySummary(
        enabledCategories: any(named: 'enabledCategories'),
        permissionReport: any(named: 'permissionReport'),
        stepGoal: any(named: 'stepGoal'),
        calorieGoalKcal: any(named: 'calorieGoalKcal'),
        sleepGoalMinutes: any(named: 'sleepGoalMinutes'),
      ),
    ).called(1);

    // Switching dashboard date filter must NOT clear or overwrite todaySummary.
    bloc.add(const SelectDateFilter(HealthDateFilterPreset.last7Days));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.todaySummary?.steps, 8500);

    // Forced refresh hits the service again and goal updates propagate.
    bloc.add(const UpdateCalorieGoal(800));
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(bloc.state.calorieGoalKcal, 800);

    await bloc.close();
  });

  test('LoadTodayHealth sets todayPermissionDenied when all permissions missing', () async {
    await prefs.setBool(AppConstants.prefHealthConnected, true);
    when(() => service.checkAvailability())
        .thenAnswer((_) async => HealthPlatformAvailability.available);
    when(() => service.inspectPermissions(any())).thenAnswer(
      (_) async => HealthPermissionReport(
        grantedCategories: const {},
        deniedCategories: HealthCategory.defaultEnabled,
        isReadStatusOpaque: false,
        hasRequestedBefore: true,
      ),
    );

    final bloc = HealthBloc(repository: repository);
    bloc.add(const LoadTodayHealth(forceRefresh: true));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.todayPermissionDenied, isTrue);
    expect(bloc.state.todaySummary, isNull);
    await bloc.close();
  });
}
