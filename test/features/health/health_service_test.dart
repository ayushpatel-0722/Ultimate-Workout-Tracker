import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/data/services/health_service.dart';

class MockHealth extends Mock implements Health {}

void main() {
  late MockHealth mockHealth;
  late HealthService service;

  setUpAll(() {
    registerFallbackValue(HealthDataType.STEPS);
  });

  setUp(() {
    mockHealth = MockHealth();
    when(() => mockHealth.configure()).thenAnswer((_) async {});
    when(() => mockHealth.isDataTypeAvailable(any())).thenReturn(true);
    when(() => mockHealth.removeDuplicates(any())).thenAnswer(
      (inv) => List<HealthDataPoint>.of(
        inv.positionalArguments.first as List<HealthDataPoint>,
      ),
    );
    service = HealthService(health: mockHealth);
  });

  test('fetchSnapshot handles empty/unmodifiable health responses cleanly without throwing', () async {
    final now = DateTime(2026, 12, 24, 18, 0);
    when(() => mockHealth.getTotalStepsInInterval(any(), any()))
        .thenAnswer((_) async => 0);
    when(
      () => mockHealth.getHealthIntervalDataFromTypes(
        startDate: any(named: 'startDate'),
        endDate: any(named: 'endDate'),
        types: any(named: 'types'),
        interval: any(named: 'interval'),
      ),
    ).thenAnswer((_) async => const <HealthDataPoint>[]);
    when(
      () => mockHealth.getHealthDataFromTypes(
        types: any(named: 'types'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const <HealthDataPoint>[]);

    final snapshot = await service.fetchSnapshot(
      range: HealthDateRange.fromPreset(
        HealthDateFilterPreset.today,
        nowOverride: now,
      ),
      enabledCategories: HealthCategory.defaultEnabled,
      stepGoal: 10000,
    );

    expect(snapshot.isEmpty, isTrue);
    expect(snapshot.heartRates, isEmpty);
    expect(snapshot.sleepSessions, isEmpty);
    expect(snapshot.body?.hasAnyData, isFalse);
  });

  test('fetchTodaySummary keeps null for denied categories and never guesses walk/run splits', () async {
    final now = DateTime(2026, 12, 25, 10, 30);
    when(() => mockHealth.getTotalStepsInInterval(any(), any()))
        .thenAnswer((_) async => 4200);
    when(
      () => mockHealth.getHealthIntervalDataFromTypes(
        startDate: any(named: 'startDate'),
        endDate: any(named: 'endDate'),
        types: any(named: 'types'),
        interval: any(named: 'interval'),
      ),
    ).thenAnswer((_) async => const <HealthDataPoint>[]);
    when(
      () => mockHealth.getHealthDataFromTypes(
        types: any(named: 'types'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const <HealthDataPoint>[]);

    // Only activity granted; workouts & sleep denied on Android -> stay null
    final summary = await service.fetchTodaySummary(
      enabledCategories: {
        HealthCategory.activity,
        HealthCategory.sleep,
        HealthCategory.workouts,
      },
      permissionReport: const HealthPermissionReport(
        grantedCategories: {HealthCategory.activity},
        deniedCategories: {HealthCategory.sleep, HealthCategory.workouts},
        isReadStatusOpaque: false,
        hasRequestedBefore: true,
      ),
      stepGoal: 10000,
      calorieGoalKcal: 600,
      sleepGoalMinutes: 480,
      nowOverride: now,
    );

    expect(summary.steps, 4200);
    expect(summary.walkingDistanceMeters, isNull);
    expect(summary.runningDistanceMeters, isNull);
    expect(summary.exerciseDurationMinutes, isNull);
    expect(summary.lastNightSleep, isNull);
  });
}
