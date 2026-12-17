import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:health/health.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:url_launcher/url_launcher.dart';

/// Centralized read-only adapter around `package:health` (Android Health Connect
/// & iOS Apple HealthKit). Never writes, alters, or deletes user health data.
class HealthService {
  HealthService({Health? health}) : _health = health ?? Health();

  static const MethodChannel _androidSettingsChannel = MethodChannel(
    'com.example.ultimateworkouttracker/health_settings',
  );

  final Health _health;
  bool _configured = false;

  Future<void> ensureConfigured() async {
    if (_configured) return;
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      await _health.configure();
    }
    _configured = true;
  }

  NativeHealthPlatform get currentPlatform {
    if (kIsWeb) return NativeHealthPlatform.unsupported;
    if (Platform.isAndroid) return NativeHealthPlatform.healthConnect;
    if (Platform.isIOS) return NativeHealthPlatform.appleHealth;
    return NativeHealthPlatform.unsupported;
  }

  /// Checks native availability (Health Connect SDK status on Android,
  /// HealthKit support on iOS).
  Future<HealthPlatformAvailability> checkAvailability() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return HealthPlatformAvailability.unavailable;
    }

    await ensureConfigured();

    if (Platform.isAndroid) {
      final status = await _health.getHealthConnectSdkStatus();
      return switch (status) {
        HealthConnectSdkStatus.sdkAvailable =>
          HealthPlatformAvailability.available,
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
          HealthPlatformAvailability.installOrUpdateRequired,
        HealthConnectSdkStatus.sdkUnavailable || null =>
          HealthPlatformAvailability.unavailable,
      };
    }

    // iOS: verify HealthKit is usable via getRequestStatusForAuthorization.
    try {
      await _health.getRequestStatusForAuthorization(
        const [HealthDataType.STEPS],
        permissions: const [HealthDataAccess.READ],
      );
      return HealthPlatformAvailability.available;
    } on PlatformException {
      return HealthPlatformAvailability.unavailable;
    } catch (_) {
      return HealthPlatformAvailability.unavailable;
    }
  }

  /// Triggers Health Connect installation/update via Play Store on Android < 14.
  Future<void> installOrUpdateHealthConnect() async {
    if (kIsWeb || !Platform.isAndroid) return;
    await ensureConfigured();
    await _health.installHealthConnect();
  }

  /// Opens native Health Connect settings on Android or Apple Health / App Settings on iOS.
  Future<bool> openNativeHealthSettings() async {
    if (kIsWeb) return false;
    if (Platform.isAndroid) {
      try {
        final opened = await _androidSettingsChannel.invokeMethod<bool>(
          'openHealthConnectSettings',
        );
        return opened ?? false;
      } catch (_) {
        return false;
      }
    }
    if (Platform.isIOS) {
      final appleHealth = Uri.parse('x-apple-health://');
      if (await canLaunchUrl(appleHealth)) {
        return launchUrl(appleHealth);
      }
      final appSettings = Uri.parse('app-settings:');
      if (await canLaunchUrl(appSettings)) {
        return launchUrl(appSettings);
      }
    }
    return false;
  }

  /// Maps user-selected categories to platform-supported read-only [HealthDataType]s.
  List<HealthDataType> typesForCategories(Set<HealthCategory> categories) {
    final result = <HealthDataType>{};
    final isAndroid = !kIsWeb && Platform.isAndroid;
    final isIos = !kIsWeb && Platform.isIOS;

    for (final cat in categories) {
      switch (cat) {
        case HealthCategory.activity:
          result.add(HealthDataType.STEPS);
          result.add(HealthDataType.ACTIVE_ENERGY_BURNED);
          if (isAndroid) {
            result.add(HealthDataType.DISTANCE_DELTA);
            result.add(HealthDataType.TOTAL_CALORIES_BURNED);
          } else if (isIos) {
            result.add(HealthDataType.DISTANCE_WALKING_RUNNING);
            result.add(HealthDataType.BASAL_ENERGY_BURNED);
          }
        case HealthCategory.heartRate:
          result.add(HealthDataType.HEART_RATE);
        case HealthCategory.sleep:
          if (isAndroid) {
            result.addAll(const [
              HealthDataType.SLEEP_SESSION,
              HealthDataType.SLEEP_DEEP,
              HealthDataType.SLEEP_LIGHT,
              HealthDataType.SLEEP_REM,
              HealthDataType.SLEEP_AWAKE,
              HealthDataType.SLEEP_ASLEEP,
            ]);
          } else if (isIos) {
            result.addAll(const [
              HealthDataType.SLEEP_IN_BED,
              HealthDataType.SLEEP_ASLEEP,
              HealthDataType.SLEEP_DEEP,
              HealthDataType.SLEEP_LIGHT,
              HealthDataType.SLEEP_REM,
              HealthDataType.SLEEP_AWAKE,
            ]);
          }
        case HealthCategory.body:
          result.addAll(const [HealthDataType.WEIGHT, HealthDataType.HEIGHT]);
          if (isIos) {
            result.add(HealthDataType.BODY_MASS_INDEX);
          }
        case HealthCategory.vitals:
          result.addAll(const [
            HealthDataType.BLOOD_OXYGEN,
            HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
            HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
            HealthDataType.BLOOD_GLUCOSE,
            HealthDataType.BODY_TEMPERATURE,
            HealthDataType.RESPIRATORY_RATE,
          ]);
        case HealthCategory.workouts:
          result.add(HealthDataType.WORKOUT);
      }
    }

    return result
        .where((t) => _health.isDataTypeAvailable(t))
        .toList(growable: false);
  }

  /// Requests read-only permissions for [categories] and returns per-category status.
  Future<HealthPermissionReport> requestPermissions(
    Set<HealthCategory> categories,
  ) async {
    await ensureConfigured();
    final types = typesForCategories(categories);
    if (types.isEmpty) {
      return HealthPermissionReport(
        grantedCategories: const {},
        deniedCategories: categories,
        isReadStatusOpaque: !kIsWeb && Platform.isIOS,
        hasRequestedBefore: false,
      );
    }

    final permissions = List<HealthDataAccess>.filled(
      types.length,
      HealthDataAccess.READ,
    );
    await _health.requestAuthorization(types, permissions: permissions);

    if (!kIsWeb && Platform.isAndroid) {
      try {
        final historyAvail = await _health.isHealthDataHistoryAvailable();
        if (historyAvail) {
          final historyAuthed = await _health.isHealthDataHistoryAuthorized();
          if (!historyAuthed) {
            await _health.requestHealthDataHistoryAuthorization();
          }
        }
      } catch (_) {
        // Optional extended history permission; continue cleanly.
      }
    }

    return inspectPermissions(categories);
  }

  /// Inspects current read authorization without assuming all types were granted.
  Future<HealthPermissionReport> inspectPermissions(
    Set<HealthCategory> categories,
  ) async {
    await ensureConfigured();
    final types = typesForCategories(categories);
    if (types.isEmpty) {
      return HealthPermissionReport(
        grantedCategories: const {},
        deniedCategories: categories,
        isReadStatusOpaque: !kIsWeb && Platform.isIOS,
        hasRequestedBefore: false,
      );
    }

    if (!kIsWeb && Platform.isIOS) {
      final status = await _health.getRequestStatusForAuthorization(
        types,
        permissions: List<HealthDataAccess>.filled(
          types.length,
          HealthDataAccess.READ,
        ),
      );
      final alreadyAnswered =
          status == HealthAuthorizationRequestStatus.unnecessary;
      return HealthPermissionReport(
        grantedCategories: alreadyAnswered ? categories : const {},
        deniedCategories: alreadyAnswered ? const {} : categories,
        isReadStatusOpaque: true,
        hasRequestedBefore: alreadyAnswered,
      );
    }

    // On Android, check each category's primary types individually so partial
    // grants are detected accurately.
    final granted = <HealthCategory>{};
    final denied = <HealthCategory>{};
    for (final cat in categories) {
      final catTypes = _primaryTypesForCategory(cat);
      if (catTypes.isEmpty) continue;
      var anyCatGranted = false;
      for (final type in catTypes) {
        try {
          final ok = await _health.hasPermissions(
            [type],
            permissions: const [HealthDataAccess.READ],
          );
          if (ok == true) {
            anyCatGranted = true;
            break;
          }
        } catch (_) {
          // Treat unavailable check as not granted.
        }
      }
      if (anyCatGranted) {
        granted.add(cat);
      } else {
        denied.add(cat);
      }
    }

    return HealthPermissionReport(
      grantedCategories: granted,
      deniedCategories: denied,
      isReadStatusOpaque: false,
      hasRequestedBefore: granted.isNotEmpty,
    );
  }

  /// Revokes Health Connect permissions on Android.
  Future<void> revokeAndroidPermissions() async {
    if (!kIsWeb && Platform.isAndroid) {
      await ensureConfigured();
      await _health.revokePermissions();
    }
  }

  List<HealthDataType> _primaryTypesForCategory(HealthCategory cat) {
    final isAndroid = !kIsWeb && Platform.isAndroid;
    return switch (cat) {
      HealthCategory.activity => [
        HealthDataType.STEPS,
        isAndroid
            ? HealthDataType.DISTANCE_DELTA
            : HealthDataType.DISTANCE_WALKING_RUNNING,
        HealthDataType.ACTIVE_ENERGY_BURNED,
      ],
      HealthCategory.heartRate => const [HealthDataType.HEART_RATE],
      HealthCategory.sleep => [
        isAndroid ? HealthDataType.SLEEP_SESSION : HealthDataType.SLEEP_ASLEEP,
      ],
      HealthCategory.body => const [
        HealthDataType.WEIGHT,
        HealthDataType.HEIGHT,
      ],
      HealthCategory.vitals => const [
        HealthDataType.BLOOD_OXYGEN,
        HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
        HealthDataType.BLOOD_GLUCOSE,
        HealthDataType.BODY_TEMPERATURE,
        HealthDataType.RESPIRATORY_RATE,
      ],
      HealthCategory.workouts => const [HealthDataType.WORKOUT],
    };
  }

  /// Fetches and normalizes all enabled health categories within [range].
  Future<HealthSyncSnapshot> fetchSnapshot({
    required HealthDateRange range,
    required Set<HealthCategory> enabledCategories,
    required int stepGoal,
  }) async {
    await ensureConfigured();

    final start = range.start;
    final end = range.end.isBefore(start) ? start : range.end;
    final isAndroid = !kIsWeb && Platform.isAndroid;

    HealthActivitySummary? activity;
    if (enabledCategories.contains(HealthCategory.activity)) {
      activity = await _fetchActivity(
        start: start,
        end: end,
        stepGoal: stepGoal,
        isAndroid: isAndroid,
      );
    }

    var heartRates = const <HealthHeartRateSample>[];
    if (enabledCategories.contains(HealthCategory.heartRate)) {
      heartRates = await _fetchHeartRates(start: start, end: end);
    }

    var sleepSessions = const <HealthSleepSession>[];
    if (enabledCategories.contains(HealthCategory.sleep)) {
      sleepSessions = await _fetchSleep(
        start: start,
        end: end,
        isAndroid: isAndroid,
      );
    }

    HealthBodySummary? body;
    if (enabledCategories.contains(HealthCategory.body)) {
      body = await _fetchBody(start: start, end: end, isAndroid: isAndroid);
    }

    var vitals = const <HealthVitalReading>[];
    if (enabledCategories.contains(HealthCategory.vitals)) {
      vitals = await _fetchVitals(start: start, end: end);
    }

    var exercises = const <HealthExerciseRecord>[];
    if (enabledCategories.contains(HealthCategory.workouts)) {
      exercises = await _fetchWorkouts(start: start, end: end);
    }

    return HealthSyncSnapshot(
      range: range,
      syncedAt: DateTime.now(),
      activity: activity,
      heartRates: heartRates,
      sleepSessions: sleepSessions,
      body: body,
      vitals: vitals,
      exercises: exercises,
      isFromCache: false,
    );
  }

  /// Fetches and aggregates today's health metrics (`todayMidnight -> now`,
  /// plus previous night's sleep ending today) for the Home screen.
  Future<TodayHealthSummary> fetchTodaySummary({
    required Set<HealthCategory> enabledCategories,
    required HealthPermissionReport permissionReport,
    required int stepGoal,
    required int calorieGoalKcal,
    required int sleepGoalMinutes,
    DateTime? nowOverride,
  }) async {
    await ensureConfigured();

    final now = nowOverride ?? DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final isAndroid = !kIsWeb && Platform.isAndroid;

    bool hasCatAccess(HealthCategory cat) {
      if (!enabledCategories.contains(cat)) return false;
      if (permissionReport.isReadStatusOpaque) return true;
      return permissionReport.grantedCategories.contains(cat);
    }

    int? steps;
    double? totalDistanceMeters;
    double? activeKcal;
    double? totalKcal;
    if (hasCatAccess(HealthCategory.activity)) {
      final act = await _fetchTodayActivityNullable(
        start: todayMidnight,
        end: now,
        isAndroid: isAndroid,
      );
      steps = act.steps;
      totalDistanceMeters = act.distanceMeters;
      activeKcal = act.activeKcal;
      totalKcal = act.totalKcal;
    }

    int? exerciseMinutes;
    var exerciseCount = 0;
    double? walkingDistanceMeters;
    double? runningDistanceMeters;
    double? cyclingDistanceMeters;
    if (hasCatAccess(HealthCategory.workouts)) {
      final workouts = await _fetchWorkouts(start: todayMidnight, end: now);
      exerciseCount = workouts.length;
      exerciseMinutes = workouts.fold<int>(
        0,
        (sum, w) => sum + w.durationMinutes,
      );
      final splits = _extractClassifiedDistances(workouts);
      walkingDistanceMeters = splits.walkingMeters;
      runningDistanceMeters = splits.runningMeters;
      cyclingDistanceMeters = splits.cyclingMeters;
    }

    if (!isAndroid &&
        hasCatAccess(HealthCategory.activity) &&
        cyclingDistanceMeters == null) {
      final cyc = await _readIntervalOrRawSum(
        HealthDataType.DISTANCE_CYCLING,
        todayMidnight,
        now,
      );
      if (cyc != null && cyc > 0) cyclingDistanceMeters = cyc;
    }

    HealthHeartRateSample? latestHr;
    if (hasCatAccess(HealthCategory.heartRate)) {
      final hrs = await _fetchHeartRates(start: todayMidnight, end: now);
      if (hrs.isNotEmpty) latestHr = hrs.last;
    }

    HealthSleepSession? lastNightSleep;
    if (hasCatAccess(HealthCategory.sleep)) {
      lastNightSleep = await _fetchPreviousNightSleep(
        todayMidnight: todayMidnight,
        now: now,
        isAndroid: isAndroid,
      );
    }

    double? latestWeightKg;
    if (hasCatAccess(HealthCategory.body)) {
      final body = await _fetchBody(
        start: todayMidnight,
        end: now,
        isAndroid: isAndroid,
      );
      latestWeightKg = body.latestWeightKg;
    }

    double? latestSpo2;
    if (hasCatAccess(HealthCategory.vitals)) {
      final spo2Pts = await _safeReadTypes(
        const [HealthDataType.BLOOD_OXYGEN],
        todayMidnight,
        now,
        limit: 10,
      );
      if (spo2Pts.isNotEmpty) {
        spo2Pts.sort((a, b) => a.dateTo.compareTo(b.dateTo));
        var val = _numericValue(spo2Pts.last);
        if (val > 0 && val <= 1.0) val *= 100.0;
        if (val > 0) latestSpo2 = val;
      }
    }

    return TodayHealthSummary(
      date: todayMidnight,
      syncedAt: DateTime.now(),
      stepGoal: stepGoal,
      calorieGoalKcal: calorieGoalKcal,
      sleepGoalMinutes: sleepGoalMinutes,
      steps: steps,
      totalDistanceMeters: totalDistanceMeters,
      walkingDistanceMeters: walkingDistanceMeters,
      runningDistanceMeters: runningDistanceMeters,
      cyclingDistanceMeters: cyclingDistanceMeters,
      activeCaloriesKcal: activeKcal,
      totalCaloriesKcal: totalKcal,
      exerciseDurationMinutes: exerciseMinutes,
      exerciseCount: exerciseCount,
      latestHeartRate: latestHr,
      lastNightSleep: lastNightSleep,
      latestWeightKg: latestWeightKg,
      latestSpo2Pct: latestSpo2,
    );
  }

  Future<({
    int? steps,
    double? distanceMeters,
    double? activeKcal,
    double? totalKcal,
  })> _fetchTodayActivityNullable({
    required DateTime start,
    required DateTime end,
    required bool isAndroid,
  }) async {
    int? steps;
    try {
      steps = await _health.getTotalStepsInInterval(start, end);
    } catch (_) {
      steps = null;
    }

    final distanceType = isAndroid
        ? HealthDataType.DISTANCE_DELTA
        : HealthDataType.DISTANCE_WALKING_RUNNING;

    final distanceMeters = await _readIntervalOrRawSum(
      distanceType,
      start,
      end,
    );
    final activeKcal = await _readIntervalOrRawSum(
      HealthDataType.ACTIVE_ENERGY_BURNED,
      start,
      end,
    );

    double? totalKcal;
    if (isAndroid) {
      final total = await _readIntervalOrRawSum(
        HealthDataType.TOTAL_CALORIES_BURNED,
        start,
        end,
      );
      if (total != null && total > 0) totalKcal = total;
    } else {
      final basal = await _readIntervalOrRawSum(
        HealthDataType.BASAL_ENERGY_BURNED,
        start,
        end,
      );
      if (basal != null && basal > 0) {
        totalKcal = basal + (activeKcal ?? 0);
      }
    }

    return (
      steps: steps,
      distanceMeters: distanceMeters,
      activeKcal: activeKcal,
      totalKcal: totalKcal,
    );
  }

  Future<double?> _readIntervalOrRawSum(
    HealthDataType type,
    DateTime start,
    DateTime end,
  ) async {
    if (!_health.isDataTypeAvailable(type)) return null;
    final intervalSeconds = (end.difference(start).inSeconds).clamp(60, 86400);
    try {
      final points = await _health.getHealthIntervalDataFromTypes(
        startDate: start,
        endDate: end,
        types: [type],
        interval: intervalSeconds,
      );
      var sum = 0.0;
      for (final p in _dedupPoints(points)) {
        sum += _numericValue(p);
      }
      return sum;
    } catch (_) {
      try {
        final raw = await _health.getHealthDataFromTypes(
          types: [type],
          startTime: start,
          endTime: end,
        );
        var sum = 0.0;
        for (final p in _dedupPoints(raw)) {
          sum += _numericValue(p);
        }
        return sum;
      } catch (_) {
        return null;
      }
    }
  }

  ({
    double? walkingMeters,
    double? runningMeters,
    double? cyclingMeters,
  }) _extractClassifiedDistances(List<HealthExerciseRecord> workouts) {
    var walk = 0.0;
    var run = 0.0;
    var cycle = 0.0;
    for (final w in workouts) {
      final d = w.distanceMeters;
      if (d == null || d <= 0) continue;
      final lower = w.activityName.toLowerCase();
      if (lower.contains('run') || lower.contains('jog')) {
        run += d;
      } else if (lower.contains('walk') || lower.contains('hik')) {
        walk += d;
      } else if (lower.contains('bik') || lower.contains('cycl')) {
        cycle += d;
      }
    }
    return (
      walkingMeters: walk > 0 ? walk : null,
      runningMeters: run > 0 ? run : null,
      cyclingMeters: cycle > 0 ? cycle : null,
    );
  }

  /// Retrieves previous night's sleep session ending on or after [todayMidnight]
  /// keeping the full pre-midnight + post-midnight sleep duration intact.
  Future<HealthSleepSession?> _fetchPreviousNightSleep({
    required DateTime todayMidnight,
    required DateTime now,
    required bool isAndroid,
  }) async {
    final queryStart = todayMidnight.subtract(const Duration(hours: 12));
    final raw = await _fetchSleep(
      start: queryStart,
      end: now,
      isAndroid: isAndroid,
    );
    if (raw.isEmpty) return null;

    final endingToday =
        raw.where((s) => !s.end.isBefore(todayMidnight)).toList();
    if (endingToday.isEmpty) return null;

    endingToday.sort((a, b) => a.start.compareTo(b.start));
    if (endingToday.length == 1) return endingToday.first;

    final totalMins = endingToday.fold<int>(
      0,
      (sum, s) => sum + s.durationMinutes,
    );
    final deep = endingToday.fold<int>(
      0,
      (sum, s) => sum + (s.deepMinutes ?? 0),
    );
    final light = endingToday.fold<int>(
      0,
      (sum, s) => sum + (s.lightMinutes ?? 0),
    );
    final rem = endingToday.fold<int>(
      0,
      (sum, s) => sum + (s.remMinutes ?? 0),
    );
    return HealthSleepSession(
      start: endingToday.first.start,
      end: endingToday.last.end,
      durationMinutes: totalMins,
      sourceName: endingToday.last.sourceName,
      deepMinutes: deep > 0 ? deep : null,
      lightMinutes: light > 0 ? light : null,
      remMinutes: rem > 0 ? rem : null,
    );
  }

  Future<HealthActivitySummary> _fetchActivity({
    required DateTime start,
    required DateTime end,
    required int stepGoal,
    required bool isAndroid,
  }) async {
    var totalSteps = 0;
    try {
      totalSteps = await _health.getTotalStepsInInterval(start, end);
    } catch (_) {
      totalSteps = 0;
    }

    final distanceType = isAndroid
        ? HealthDataType.DISTANCE_DELTA
        : HealthDataType.DISTANCE_WALKING_RUNNING;

    var distanceMeters = 0.0;
    var activeKcal = 0.0;
    double? totalKcal;

    final intervalSeconds = (end.difference(start).inSeconds).clamp(60, 86400);

    try {
      final distPoints = await _health.getHealthIntervalDataFromTypes(
        startDate: start,
        endDate: end,
        types: [distanceType],
        interval: intervalSeconds,
      );
      for (final p in _dedupPoints(distPoints)) {
        distanceMeters += _numericValue(p);
      }
    } catch (_) {
      // Fallback to raw samples if interval aggregation fails.
      final raw = await _safeReadTypes([distanceType], start, end);
      for (final p in raw) {
        distanceMeters += _numericValue(p);
      }
    }

    try {
      final activePoints = await _health.getHealthIntervalDataFromTypes(
        startDate: start,
        endDate: end,
        types: const [HealthDataType.ACTIVE_ENERGY_BURNED],
        interval: intervalSeconds,
      );
      for (final p in _dedupPoints(activePoints)) {
        activeKcal += _numericValue(p);
      }
    } catch (_) {
      final raw = await _safeReadTypes(
        const [HealthDataType.ACTIVE_ENERGY_BURNED],
        start,
        end,
      );
      for (final p in raw) {
        activeKcal += _numericValue(p);
      }
    }

    if (isAndroid) {
      try {
        final totalPoints = await _health.getHealthIntervalDataFromTypes(
          startDate: start,
          endDate: end,
          types: const [HealthDataType.TOTAL_CALORIES_BURNED],
          interval: intervalSeconds,
        );
        var sum = 0.0;
        for (final p in _dedupPoints(totalPoints)) {
          sum += _numericValue(p);
        }
        if (sum > 0) totalKcal = sum;
      } catch (_) {
        // Total calories permission may be optional/not granted.
      }
    } else {
      try {
        final basalPoints = await _health.getHealthIntervalDataFromTypes(
          startDate: start,
          endDate: end,
          types: const [HealthDataType.BASAL_ENERGY_BURNED],
          interval: intervalSeconds,
        );
        var basalSum = 0.0;
        for (final p in _dedupPoints(basalPoints)) {
          basalSum += _numericValue(p);
        }
        if (basalSum > 0 || activeKcal > 0) {
          final combined = basalSum + activeKcal;
          if (combined > 0 && basalSum > 0) totalKcal = combined;
        }
      } catch (_) {
        // Optional basal energy fallback.
      }
    }

    return HealthActivitySummary(
      steps: totalSteps,
      stepGoal: stepGoal,
      distanceMeters: distanceMeters,
      activeCaloriesKcal: activeKcal,
      totalCaloriesKcal: totalKcal,
    );
  }

  Future<List<HealthHeartRateSample>> _fetchHeartRates({
    required DateTime start,
    required DateTime end,
  }) async {
    final points = await _safeReadTypes(
      const [HealthDataType.HEART_RATE],
      start,
      end,
      limit: 120,
    );
    final samples = <HealthHeartRateSample>[];
    for (final p in points) {
      final bpm = _numericValue(p);
      if (bpm <= 0) continue;
      samples.add(
        HealthHeartRateSample(
          timestamp: p.dateTo.toLocal(),
          bpm: bpm,
          sourceName: p.sourceName,
        ),
      );
    }
    samples.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return samples;
  }

  Future<List<HealthSleepSession>> _fetchSleep({
    required DateTime start,
    required DateTime end,
    required bool isAndroid,
  }) async {
    // Look 12h earlier to capture overnight sleep sessions overlapping midnight.
    final queryStart = start.subtract(const Duration(hours: 12));
    final types = isAndroid
        ? const [
            HealthDataType.SLEEP_SESSION,
            HealthDataType.SLEEP_DEEP,
            HealthDataType.SLEEP_LIGHT,
            HealthDataType.SLEEP_REM,
            HealthDataType.SLEEP_AWAKE,
          ]
        : const [
            HealthDataType.SLEEP_ASLEEP,
            HealthDataType.SLEEP_IN_BED,
            HealthDataType.SLEEP_DEEP,
            HealthDataType.SLEEP_LIGHT,
            HealthDataType.SLEEP_REM,
            HealthDataType.SLEEP_AWAKE,
          ];

    final raw = await _safeReadTypes(types, queryStart, end);
    if (raw.isEmpty) return const [];

    if (isAndroid) {
      final sessions = raw
          .where((p) => p.type == HealthDataType.SLEEP_SESSION)
          .where((p) => !p.dateTo.isBefore(start) && !p.dateFrom.isAfter(end))
          .toList();
      final stages = raw
          .where((p) => p.type != HealthDataType.SLEEP_SESSION)
          .toList();

      if (sessions.isNotEmpty) {
        final mapped = <HealthSleepSession>[];
        for (final s in sessions) {
          final clippedStart = s.dateFrom.isBefore(start) ? start : s.dateFrom;
          final clippedEnd = s.dateTo.isAfter(end) ? end : s.dateTo;
          final mins = clippedEnd.difference(clippedStart).inMinutes;
          if (mins <= 0) continue;

          int deep = 0;
          int light = 0;
          int rem = 0;
          int awake = 0;
          for (final st in stages) {
            if (st.dateTo.isAfter(clippedStart) &&
                st.dateFrom.isBefore(clippedEnd)) {
              final stStart = st.dateFrom.isBefore(clippedStart)
                  ? clippedStart
                  : st.dateFrom;
              final stEnd = st.dateTo.isAfter(clippedEnd)
                  ? clippedEnd
                  : st.dateTo;
              final d = stEnd.difference(stStart).inMinutes;
              if (d <= 0) continue;
              switch (st.type) {
                case HealthDataType.SLEEP_DEEP:
                  deep += d;
                case HealthDataType.SLEEP_LIGHT:
                  light += d;
                case HealthDataType.SLEEP_REM:
                  rem += d;
                case HealthDataType.SLEEP_AWAKE:
                  awake += d;
                default:
                  break;
              }
            }
          }
          mapped.add(
            HealthSleepSession(
              start: clippedStart.toLocal(),
              end: clippedEnd.toLocal(),
              durationMinutes: mins,
              sourceName: s.sourceName,
              deepMinutes: deep > 0 ? deep : null,
              lightMinutes: light > 0 ? light : null,
              remMinutes: rem > 0 ? rem : null,
              awakeMinutes: awake > 0 ? awake : null,
            ),
          );
        }
        mapped.sort((a, b) => a.end.compareTo(b.end));
        return mapped;
      }
    }

    // iOS or fallback when only stage/asleep intervals exist: merge contiguous
    // asleep intervals into sessions without inventing stages.
    final asleepPoints = raw
        .where(
          (p) =>
              p.type == HealthDataType.SLEEP_ASLEEP ||
              p.type == HealthDataType.SLEEP_DEEP ||
              p.type == HealthDataType.SLEEP_LIGHT ||
              p.type == HealthDataType.SLEEP_REM,
        )
        .where((p) => p.dateTo.isAfter(start) && p.dateFrom.isBefore(end))
        .toList();

    final sourcePoints = asleepPoints.isNotEmpty
        ? asleepPoints
        : raw
            .where((p) => p.type == HealthDataType.SLEEP_IN_BED)
            .where((p) => p.dateTo.isAfter(start) && p.dateFrom.isBefore(end))
            .toList();

    if (sourcePoints.isEmpty) return const [];
    sourcePoints.sort((a, b) => a.dateFrom.compareTo(b.dateFrom));

    final merged = <HealthSleepSession>[];
    var curStart =
        sourcePoints.first.dateFrom.isBefore(start)
            ? start
            : sourcePoints.first.dateFrom;
    var curEnd =
        sourcePoints.first.dateTo.isAfter(end)
            ? end
            : sourcePoints.first.dateTo;
    var curSource = sourcePoints.first.sourceName;
    var curDeep =
        sourcePoints.first.type == HealthDataType.SLEEP_DEEP
            ? curEnd.difference(curStart).inMinutes
            : 0;
    var curLight =
        sourcePoints.first.type == HealthDataType.SLEEP_LIGHT
            ? curEnd.difference(curStart).inMinutes
            : 0;
    var curRem =
        sourcePoints.first.type == HealthDataType.SLEEP_REM
            ? curEnd.difference(curStart).inMinutes
            : 0;

    for (var i = 1; i < sourcePoints.length; i++) {
      final p = sourcePoints[i];
      final pStart = p.dateFrom.isBefore(start) ? start : p.dateFrom;
      final pEnd = p.dateTo.isAfter(end) ? end : p.dateTo;
      if (!pEnd.isAfter(pStart)) continue;

      if (pStart.difference(curEnd).inMinutes <= 45) {
        if (pEnd.isAfter(curEnd)) curEnd = pEnd;
        final mins = pEnd.difference(pStart).inMinutes;
        if (p.type == HealthDataType.SLEEP_DEEP) curDeep += mins;
        if (p.type == HealthDataType.SLEEP_LIGHT) curLight += mins;
        if (p.type == HealthDataType.SLEEP_REM) curRem += mins;
      } else {
        final total = curEnd.difference(curStart).inMinutes;
        if (total > 0) {
          merged.add(
            HealthSleepSession(
              start: curStart.toLocal(),
              end: curEnd.toLocal(),
              durationMinutes: total,
              sourceName: curSource,
              deepMinutes: curDeep > 0 ? curDeep : null,
              lightMinutes: curLight > 0 ? curLight : null,
              remMinutes: curRem > 0 ? curRem : null,
            ),
          );
        }
        curStart = pStart;
        curEnd = pEnd;
        curSource = p.sourceName;
        final mins = pEnd.difference(pStart).inMinutes;
        curDeep = p.type == HealthDataType.SLEEP_DEEP ? mins : 0;
        curLight = p.type == HealthDataType.SLEEP_LIGHT ? mins : 0;
        curRem = p.type == HealthDataType.SLEEP_REM ? mins : 0;
      }
    }

    final finalTotal = curEnd.difference(curStart).inMinutes;
    if (finalTotal > 0) {
      merged.add(
        HealthSleepSession(
          start: curStart.toLocal(),
          end: curEnd.toLocal(),
          durationMinutes: finalTotal,
          sourceName: curSource,
          deepMinutes: curDeep > 0 ? curDeep : null,
          lightMinutes: curLight > 0 ? curLight : null,
          remMinutes: curRem > 0 ? curRem : null,
        ),
      );
    }
    return merged;
  }

  Future<HealthBodySummary> _fetchBody({
    required DateTime start,
    required DateTime end,
    required bool isAndroid,
  }) async {
    final lookbackStart = start.subtract(const Duration(days: 365));
    final weights = List<HealthDataPoint>.of(
      await _safeReadTypes(
        const [HealthDataType.WEIGHT],
        lookbackStart,
        end,
        limit: 60,
      ),
    );
    final heights = List<HealthDataPoint>.of(
      await _safeReadTypes(
        const [HealthDataType.HEIGHT],
        lookbackStart,
        end,
        limit: 10,
      ),
    );
    final bmis = isAndroid
        ? <HealthDataPoint>[]
        : List<HealthDataPoint>.of(
            await _safeReadTypes(
              const [HealthDataType.BODY_MASS_INDEX],
              lookbackStart,
              end,
              limit: 10,
            ),
          );

    if (weights.length > 1) {
      weights.sort((a, b) => a.dateTo.compareTo(b.dateTo));
    }
    if (heights.length > 1) {
      heights.sort((a, b) => a.dateTo.compareTo(b.dateTo));
    }
    if (bmis.length > 1) {
      bmis.sort((a, b) => a.dateTo.compareTo(b.dateTo));
    }

    final weightHistory = <HealthWeightSample>[];
    for (final w in weights) {
      final kg = _numericValue(w);
      if (kg <= 0) continue;
      if (!w.dateTo.isBefore(start) || weights.last == w) {
        weightHistory.add(
          HealthWeightSample(
            timestamp: w.dateTo.toLocal(),
            weightKg: kg,
            sourceName: w.sourceName,
          ),
        );
      }
    }

    final latestWeight = weights.isEmpty ? null : weights.last;
    final latestHeight = heights.isEmpty ? null : heights.last;
    final rawHeight = latestHeight != null ? _numericValue(latestHeight) : null;
    // Health package unit is METER (<3m) -> convert to cm if in meters.
    final heightCm = rawHeight == null || rawHeight <= 0
        ? null
        : (rawHeight < 3.5 ? rawHeight * 100.0 : rawHeight);

    final latestBmi = bmis.isEmpty ? null : _numericValue(bmis.last);

    return HealthBodySummary(
      latestWeightKg:
          latestWeight != null && _numericValue(latestWeight) > 0
              ? _numericValue(latestWeight)
              : null,
      latestWeightAt: latestWeight?.dateTo.toLocal(),
      latestHeightCm: heightCm,
      latestHeightAt: latestHeight?.dateTo.toLocal(),
      nativeBmi: latestBmi != null && latestBmi > 0 ? latestBmi : null,
      weightHistory: weightHistory,
    );
  }

  Future<List<HealthVitalReading>> _fetchVitals({
    required DateTime start,
    required DateTime end,
  }) async {
    final points = await _safeReadTypes(
      const [
        HealthDataType.BLOOD_OXYGEN,
        HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
        HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
        HealthDataType.BLOOD_GLUCOSE,
        HealthDataType.BODY_TEMPERATURE,
        HealthDataType.RESPIRATORY_RATE,
      ],
      start,
      end,
      limit: 30,
    );
    if (points.isEmpty) return const [];

    HealthDataPoint? latestFor(HealthDataType t) {
      final list = points.where((p) => p.type == t).toList()
        ..sort((a, b) => a.dateTo.compareTo(b.dateTo));
      return list.isEmpty ? null : list.last;
    }

    final readings = <HealthVitalReading>[];

    final spo2 = latestFor(HealthDataType.BLOOD_OXYGEN);
    if (spo2 != null) {
      var val = _numericValue(spo2);
      if (val > 0 && val <= 1.0) val *= 100.0;
      if (val > 0) {
        readings.add(
          HealthVitalReading(
            label: 'Blood Oxygen (SpO2)',
            formattedValue: val.toStringAsFixed(val == val.roundToDouble() ? 0 : 1),
            unit: '%',
            timestamp: spo2.dateTo.toLocal(),
            sourceName: spo2.sourceName,
          ),
        );
      }
    }

    final sys = latestFor(HealthDataType.BLOOD_PRESSURE_SYSTOLIC);
    final dia = latestFor(HealthDataType.BLOOD_PRESSURE_DIASTOLIC);
    if (sys != null && dia != null) {
      final sVal = _numericValue(sys).round();
      final dVal = _numericValue(dia).round();
      if (sVal > 0 && dVal > 0) {
        readings.add(
          HealthVitalReading(
            label: 'Blood Pressure',
            formattedValue: '$sVal / $dVal',
            unit: 'mmHg',
            timestamp: sys.dateTo.toLocal(),
            sourceName: sys.sourceName,
          ),
        );
      }
    }

    final glucose = latestFor(HealthDataType.BLOOD_GLUCOSE);
    if (glucose != null) {
      final g = _numericValue(glucose);
      if (g > 0) {
        readings.add(
          HealthVitalReading(
            label: 'Blood Glucose',
            formattedValue: g.toStringAsFixed(g < 25 ? 1 : 0),
            unit: 'mg/dL',
            timestamp: glucose.dateTo.toLocal(),
            sourceName: glucose.sourceName,
          ),
        );
      }
    }

    final temp = latestFor(HealthDataType.BODY_TEMPERATURE);
    if (temp != null) {
      final t = _numericValue(temp);
      if (t > 0) {
        readings.add(
          HealthVitalReading(
            label: 'Body Temperature',
            formattedValue: t.toStringAsFixed(1),
            unit: '°C',
            timestamp: temp.dateTo.toLocal(),
            sourceName: temp.sourceName,
          ),
        );
      }
    }

    final resp = latestFor(HealthDataType.RESPIRATORY_RATE);
    if (resp != null) {
      final r = _numericValue(resp);
      if (r > 0) {
        readings.add(
          HealthVitalReading(
            label: 'Respiratory Rate',
            formattedValue: r.toStringAsFixed(r == r.roundToDouble() ? 0 : 1),
            unit: 'br/min',
            timestamp: resp.dateTo.toLocal(),
            sourceName: resp.sourceName,
          ),
        );
      }
    }

    return readings;
  }

  Future<List<HealthExerciseRecord>> _fetchWorkouts({
    required DateTime start,
    required DateTime end,
  }) async {
    final points = await _safeReadTypes(
      const [HealthDataType.WORKOUT],
      start,
      end,
      limit: 40,
    );
    final workouts = <HealthExerciseRecord>[];
    for (final p in points) {
      final mins = p.dateTo.difference(p.dateFrom).inMinutes;
      final val = p.value;
      String name = 'Workout';
      int? cal;
      double? dist;
      int? steps;
      if (val is WorkoutHealthValue) {
        name = _formatWorkoutTypeName(val.workoutActivityType.name);
        cal = val.totalEnergyBurned;
        dist = val.totalDistance?.toDouble();
        steps = val.totalSteps;
      }
      workouts.add(
        HealthExerciseRecord(
          activityName: name,
          start: p.dateFrom.toLocal(),
          end: p.dateTo.toLocal(),
          durationMinutes: mins < 1 ? 1 : mins,
          sourceName: p.sourceName,
          caloriesKcal: cal,
          distanceMeters: dist,
          steps: steps,
        ),
      );
    }
    workouts.sort((a, b) => b.start.compareTo(a.start));
    return workouts;
  }

  Future<List<HealthDataPoint>> _safeReadTypes(
    List<HealthDataType> types,
    DateTime start,
    DateTime end, {
    int? limit,
  }) async {
    final available = types
        .where((t) => _health.isDataTypeAvailable(t))
        .toList(growable: false);
    if (available.isEmpty) return <HealthDataPoint>[];

    final collected = <HealthDataPoint>[];
    for (final t in available) {
      try {
        final raw = await _health.getHealthDataFromTypes(
          types: [t],
          startTime: start,
          endTime: end,
          limit: limit,
        );
        collected.addAll(raw);
      } catch (_) {
        // Keep partial data when individual types lack permission or support.
      }
    }
    return _dedupPoints(collected);
  }

  List<HealthDataPoint> _dedupPoints(List<HealthDataPoint> points) {
    if (points.isEmpty) return <HealthDataPoint>[];
    final cleaned = _health.removeDuplicates(points);
    final seen = <String>{};
    final out = <HealthDataPoint>[];
    for (final p in cleaned) {
      final key = p.uuid.isNotEmpty
          ? '${p.type.name}:${p.uuid}'
          : '${p.type.name}:${p.dateFrom.millisecondsSinceEpoch}:${p.dateTo.millisecondsSinceEpoch}:${p.value}:${p.sourceId}';
      if (seen.add(key)) {
        out.add(p);
      }
    }
    return out;
  }

  double _numericValue(HealthDataPoint point) {
    final val = point.value;
    if (val is NumericHealthValue) {
      return val.numericValue.toDouble();
    }
    return 0.0;
  }

  String _formatWorkoutTypeName(String enumName) {
    final words = enumName
        .toLowerCase()
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}');
    final joined = words.join(' ');
    return joined.isEmpty ? 'Workout' : joined;
  }
}
