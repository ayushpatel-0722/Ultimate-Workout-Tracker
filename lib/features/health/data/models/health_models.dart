import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// User-selectable health data categories so only needed permissions are requested.
enum HealthCategory {
  activity(
    id: 'activity',
    label: 'Activity & Steps',
    purpose: 'Track daily steps, walking/running distance, and calories burned.',
    icon: Icons.directions_walk_outlined,
  ),
  heartRate(
    id: 'heart_rate',
    label: 'Heart Rate',
    purpose: 'Show latest heart rate BPM and historical trends.',
    icon: Icons.favorite_outline,
  ),
  sleep(
    id: 'sleep',
    label: 'Sleep',
    purpose: 'Display sleep sessions and total sleep duration.',
    icon: Icons.bedtime_outlined,
  ),
  body(
    id: 'body',
    label: 'Body Measurements',
    purpose: 'Read weight and height to track progress and calculate BMI.',
    icon: Icons.monitor_weight_outlined,
  ),
  vitals(
    id: 'vitals',
    label: 'Additional Vitals',
    purpose: 'Show recorded SpO2, blood pressure, glucose, temperature, and breathing rate.',
    icon: Icons.monitor_heart_outlined,
  ),
  workouts(
    id: 'workouts',
    label: 'Exercise Sessions',
    purpose: 'Import completed workout sessions recorded on your phone or watch.',
    icon: Icons.fitness_center_outlined,
  );

  const HealthCategory({
    required this.id,
    required this.label,
    required this.purpose,
    required this.icon,
  });

  final String id;
  final String label;
  final String purpose;
  final IconData icon;

  static Set<HealthCategory> get defaultEnabled => {
    HealthCategory.activity,
    HealthCategory.heartRate,
    HealthCategory.sleep,
    HealthCategory.body,
    HealthCategory.workouts,
  };

  static HealthCategory? fromId(String id) {
    for (final c in values) {
      if (c.id == id) return c;
    }
    return null;
  }
}

/// Supported native health platform.
enum NativeHealthPlatform {
  healthConnect(label: 'Health Connect', shortLabel: 'Android Health Connect'),
  appleHealth(label: 'Apple Health', shortLabel: 'Apple HealthKit'),
  unsupported(label: 'Health Sync', shortLabel: 'Unsupported Device');

  const NativeHealthPlatform({required this.label, required this.shortLabel});

  final String label;
  final String shortLabel;
}

/// Native platform availability check outcome.
enum HealthPlatformAvailability {
  available,
  installOrUpdateRequired,
  unavailable,
}

/// Date range presets for health dashboard queries.
enum HealthDateFilterPreset {
  today('Today'),
  yesterday('Yesterday'),
  last7Days('7 Days'),
  last30Days('30 Days'),
  custom('Custom');

  const HealthDateFilterPreset(this.label);
  final String label;
}

/// Resolved date window in local time.
class HealthDateRange extends Equatable {
  const HealthDateRange({
    required this.preset,
    required this.start,
    required this.end,
  });

  final HealthDateFilterPreset preset;
  final DateTime start;
  final DateTime end;

  factory HealthDateRange.fromPreset(
    HealthDateFilterPreset preset, {
    DateTime? nowOverride,
    DateTimeRange? customRange,
  }) {
    final now = nowOverride ?? DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return switch (preset) {
      HealthDateFilterPreset.today => HealthDateRange(
        preset: preset,
        start: todayStart,
        end: now,
      ),
      HealthDateFilterPreset.yesterday => HealthDateRange(
        preset: preset,
        start: todayStart.subtract(const Duration(days: 1)),
        end: DateTime(now.year, now.month, now.day, 0, 0, 0)
            .subtract(const Duration(milliseconds: 1)),
      ),
      HealthDateFilterPreset.last7Days => HealthDateRange(
        preset: preset,
        start: todayStart.subtract(const Duration(days: 6)),
        end: now,
      ),
      HealthDateFilterPreset.last30Days => HealthDateRange(
        preset: preset,
        start: todayStart.subtract(const Duration(days: 29)),
        end: now,
      ),
      HealthDateFilterPreset.custom => HealthDateRange(
        preset: preset,
        start: customRange != null
            ? DateTime(
                customRange.start.year,
                customRange.start.month,
                customRange.start.day,
              )
            : todayStart.subtract(const Duration(days: 6)),
        end: customRange != null
            ? DateTime(
                customRange.end.year,
                customRange.end.month,
                customRange.end.day,
                23,
                59,
                59,
              )
            : now,
      ),
    };
  }

  String get cacheKey =>
      '${preset.name}:${start.millisecondsSinceEpoch}:${end.millisecondsSinceEpoch}';

  int get dayCount {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    return endDay.difference(startDay).inDays + 1;
  }

  @override
  List<Object?> get props => [preset, start, end];
}

/// Permission authorization result summary.
class HealthPermissionReport extends Equatable {
  const HealthPermissionReport({
    required this.grantedCategories,
    required this.deniedCategories,
    required this.isReadStatusOpaque,
    required this.hasRequestedBefore,
  });

  final Set<HealthCategory> grantedCategories;
  final Set<HealthCategory> deniedCategories;

  /// True on iOS where HealthKit hides read authorization outcomes.
  final bool isReadStatusOpaque;
  final bool hasRequestedBefore;

  bool get anyGranted => grantedCategories.isNotEmpty;
  bool get allGranted =>
      deniedCategories.isEmpty && grantedCategories.isNotEmpty;
  bool get isPartiallyAuthorized =>
      grantedCategories.isNotEmpty && deniedCategories.isNotEmpty;

  @override
  List<Object?> get props => [
    grantedCategories,
    deniedCategories,
    isReadStatusOpaque,
    hasRequestedBefore,
  ];
}

/// Daily or range-aggregated activity metrics.
class HealthActivitySummary extends Equatable {
  const HealthActivitySummary({
    required this.steps,
    required this.stepGoal,
    required this.distanceMeters,
    required this.activeCaloriesKcal,
    this.totalCaloriesKcal,
  });

  final int steps;
  final int stepGoal;
  final double distanceMeters;
  final double activeCaloriesKcal;
  final double? totalCaloriesKcal;

  double get stepProgress =>
      stepGoal <= 0 ? 0.0 : (steps / stepGoal).clamp(0.0, 1.0);

  double get stepPercentage =>
      stepGoal <= 0 ? 0.0 : (steps / stepGoal) * 100.0;

  bool get hasAnyData =>
      steps > 0 ||
      distanceMeters > 0 ||
      activeCaloriesKcal > 0 ||
      (totalCaloriesKcal ?? 0) > 0;

  @override
  List<Object?> get props => [
    steps,
    stepGoal,
    distanceMeters,
    activeCaloriesKcal,
    totalCaloriesKcal,
  ];
}

/// A single heart-rate measurement record.
class HealthHeartRateSample extends Equatable {
  const HealthHeartRateSample({
    required this.timestamp,
    required this.bpm,
    required this.sourceName,
  });

  final DateTime timestamp;
  final double bpm;
  final String sourceName;

  @override
  List<Object?> get props => [timestamp, bpm, sourceName];
}

/// Recorded sleep session with optional stage breakdown.
class HealthSleepSession extends Equatable {
  const HealthSleepSession({
    required this.start,
    required this.end,
    required this.durationMinutes,
    required this.sourceName,
    this.deepMinutes,
    this.lightMinutes,
    this.remMinutes,
    this.awakeMinutes,
  });

  final DateTime start;
  final DateTime end;
  final int durationMinutes;
  final String sourceName;
  final int? deepMinutes;
  final int? lightMinutes;
  final int? remMinutes;
  final int? awakeMinutes;

  bool get hasStageBreakdown =>
      (deepMinutes ?? 0) > 0 ||
      (lightMinutes ?? 0) > 0 ||
      (remMinutes ?? 0) > 0;

  @override
  List<Object?> get props => [
    start,
    end,
    durationMinutes,
    sourceName,
    deepMinutes,
    lightMinutes,
    remMinutes,
    awakeMinutes,
  ];
}

/// A dated body weight measurement.
class HealthWeightSample extends Equatable {
  const HealthWeightSample({
    required this.timestamp,
    required this.weightKg,
    required this.sourceName,
  });

  final DateTime timestamp;
  final double weightKg;
  final String sourceName;

  @override
  List<Object?> get props => [timestamp, weightKg, sourceName];
}

/// Body metrics snapshot aggregated from native health data.
class HealthBodySummary extends Equatable {
  const HealthBodySummary({
    this.latestWeightKg,
    this.latestWeightAt,
    this.latestHeightCm,
    this.latestHeightAt,
    this.nativeBmi,
    this.weightHistory = const [],
  });

  final double? latestWeightKg;
  final DateTime? latestWeightAt;
  final double? latestHeightCm;
  final DateTime? latestHeightAt;
  final double? nativeBmi;
  final List<HealthWeightSample> weightHistory;

  /// Calculates BMI only when valid weight and height are present.
  double? get calculatedBmi {
    final w = latestWeightKg;
    final hCm = latestHeightCm;
    if (w != null && w > 0 && hCm != null && hCm > 0) {
      final hM = hCm / 100.0;
      return w / (hM * hM);
    }
    if (nativeBmi != null && nativeBmi! > 0) return nativeBmi;
    return null;
  }

  bool get hasAnyData =>
      latestWeightKg != null ||
      latestHeightCm != null ||
      calculatedBmi != null ||
      weightHistory.isNotEmpty;

  @override
  List<Object?> get props => [
    latestWeightKg,
    latestWeightAt,
    latestHeightCm,
    latestHeightAt,
    nativeBmi,
    weightHistory,
  ];
}

/// Additional health vital metric reading.
class HealthVitalReading extends Equatable {
  const HealthVitalReading({
    required this.label,
    required this.formattedValue,
    required this.unit,
    required this.timestamp,
    required this.sourceName,
  });

  final String label;
  final String formattedValue;
  final String unit;
  final DateTime timestamp;
  final String sourceName;

  @override
  List<Object?> get props => [label, formattedValue, unit, timestamp, sourceName];
}

/// Workout/exercise session read from Health Connect / HealthKit.
class HealthExerciseRecord extends Equatable {
  const HealthExerciseRecord({
    required this.activityName,
    required this.start,
    required this.end,
    required this.durationMinutes,
    required this.sourceName,
    this.caloriesKcal,
    this.distanceMeters,
    this.steps,
  });

  final String activityName;
  final DateTime start;
  final DateTime end;
  final int durationMinutes;
  final String sourceName;
  final int? caloriesKcal;
  final double? distanceMeters;
  final int? steps;

  @override
  List<Object?> get props => [
    activityName,
    start,
    end,
    durationMinutes,
    sourceName,
    caloriesKcal,
    distanceMeters,
    steps,
  ];
}

/// Complete normalized snapshot for a selected date range.
class HealthSyncSnapshot extends Equatable {
  const HealthSyncSnapshot({
    required this.range,
    required this.syncedAt,
    required this.activity,
    required this.heartRates,
    required this.sleepSessions,
    required this.body,
    required this.vitals,
    required this.exercises,
    required this.isFromCache,
  });

  final HealthDateRange range;
  final DateTime syncedAt;
  final HealthActivitySummary? activity;
  final List<HealthHeartRateSample> heartRates;
  final List<HealthSleepSession> sleepSessions;
  final HealthBodySummary? body;
  final List<HealthVitalReading> vitals;
  final List<HealthExerciseRecord> exercises;
  final bool isFromCache;

  int get totalSleepMinutes =>
      sleepSessions.fold(0, (sum, s) => sum + s.durationMinutes);

  HealthHeartRateSample? get latestHeartRate =>
      heartRates.isEmpty ? null : heartRates.last;

  bool get isEmpty =>
      !(activity?.hasAnyData ?? false) &&
      heartRates.isEmpty &&
      sleepSessions.isEmpty &&
      !(body?.hasAnyData ?? false) &&
      vitals.isEmpty &&
      exercises.isEmpty;

  HealthSyncSnapshot copyWith({bool? isFromCache}) {
    return HealthSyncSnapshot(
      range: range,
      syncedAt: syncedAt,
      activity: activity,
      heartRates: heartRates,
      sleepSessions: sleepSessions,
      body: body,
      vitals: vitals,
      exercises: exercises,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [
    range,
    syncedAt,
    activity,
    heartRates,
    sleepSessions,
    body,
    vitals,
    exercises,
    isFromCache,
  ];
}

/// Aggregated health snapshot strictly for today (local midnight -> now,
/// plus previous night's sleep ending today) displayed on the Home screen.
///
/// Missing/unpermitted metrics remain `null` rather than defaulting to `0`.
class TodayHealthSummary extends Equatable {
  const TodayHealthSummary({
    required this.date,
    required this.syncedAt,
    required this.stepGoal,
    required this.calorieGoalKcal,
    required this.sleepGoalMinutes,
    this.steps,
    this.totalDistanceMeters,
    this.walkingDistanceMeters,
    this.runningDistanceMeters,
    this.cyclingDistanceMeters,
    this.activeCaloriesKcal,
    this.totalCaloriesKcal,
    this.exerciseDurationMinutes,
    this.exerciseCount = 0,
    this.latestHeartRate,
    this.lastNightSleep,
    this.latestWeightKg,
    this.latestSpo2Pct,
    this.isFromCache = false,
  });

  final DateTime date;
  final DateTime syncedAt;
  final int stepGoal;
  final int calorieGoalKcal;
  final int sleepGoalMinutes;
  final int? steps;
  final double? totalDistanceMeters;
  final double? walkingDistanceMeters;
  final double? runningDistanceMeters;
  final double? cyclingDistanceMeters;
  final double? activeCaloriesKcal;
  final double? totalCaloriesKcal;
  final int? exerciseDurationMinutes;
  final int exerciseCount;
  final HealthHeartRateSample? latestHeartRate;
  final HealthSleepSession? lastNightSleep;
  final double? latestWeightKg;
  final double? latestSpo2Pct;
  final bool isFromCache;

  double? get stepProgress =>
      steps == null || stepGoal <= 0 ? null : (steps! / stepGoal).clamp(0.0, 1.0);

  double? get calorieProgress =>
      activeCaloriesKcal == null || calorieGoalKcal <= 0
          ? null
          : (activeCaloriesKcal! / calorieGoalKcal).clamp(0.0, 1.0);

  double? get sleepProgress =>
      lastNightSleep == null || sleepGoalMinutes <= 0
          ? null
          : (lastNightSleep!.durationMinutes / sleepGoalMinutes).clamp(0.0, 1.0);

  bool get hasAnyRecordedMetric =>
      (steps ?? 0) > 0 ||
      (totalDistanceMeters ?? 0) > 0 ||
      (walkingDistanceMeters ?? 0) > 0 ||
      (runningDistanceMeters ?? 0) > 0 ||
      (cyclingDistanceMeters ?? 0) > 0 ||
      (activeCaloriesKcal ?? 0) > 0 ||
      (totalCaloriesKcal ?? 0) > 0 ||
      (exerciseDurationMinutes ?? 0) > 0 ||
      latestHeartRate != null ||
      lastNightSleep != null ||
      (latestWeightKg ?? 0) > 0 ||
      (latestSpo2Pct ?? 0) > 0;

  TodayHealthSummary copyWith({bool? isFromCache}) {
    return TodayHealthSummary(
      date: date,
      syncedAt: syncedAt,
      stepGoal: stepGoal,
      calorieGoalKcal: calorieGoalKcal,
      sleepGoalMinutes: sleepGoalMinutes,
      steps: steps,
      totalDistanceMeters: totalDistanceMeters,
      walkingDistanceMeters: walkingDistanceMeters,
      runningDistanceMeters: runningDistanceMeters,
      cyclingDistanceMeters: cyclingDistanceMeters,
      activeCaloriesKcal: activeCaloriesKcal,
      totalCaloriesKcal: totalCaloriesKcal,
      exerciseDurationMinutes: exerciseDurationMinutes,
      exerciseCount: exerciseCount,
      latestHeartRate: latestHeartRate,
      lastNightSleep: lastNightSleep,
      latestWeightKg: latestWeightKg,
      latestSpo2Pct: latestSpo2Pct,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [
    date,
    syncedAt,
    stepGoal,
    calorieGoalKcal,
    sleepGoalMinutes,
    steps,
    totalDistanceMeters,
    walkingDistanceMeters,
    runningDistanceMeters,
    cyclingDistanceMeters,
    activeCaloriesKcal,
    totalCaloriesKcal,
    exerciseDurationMinutes,
    exerciseCount,
    latestHeartRate,
    lastNightSleep,
    latestWeightKg,
    latestSpo2Pct,
    isFromCache,
  ];
}
