// ignore_for_file: prefer_initializing_formals
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/data/services/health_service.dart';

/// Repository coordinating native health synchronization, user connection
/// preferences, and short-lived in-memory snapshot caching.
///
/// Health readings remain strictly in local volatile memory and are never
/// uploaded to any remote backend or persisted silently when disconnected.
class HealthRepository {
  HealthRepository({
    required HealthService service,
    required SharedPreferences prefs,
  }) : _service = service,
       _prefs = prefs,
       connectedNotifier = ValueNotifier<bool>(
         prefs.getBool(AppConstants.prefHealthConnected) ?? false,
       );

  final HealthService _service;
  final SharedPreferences _prefs;
  final ValueNotifier<bool> connectedNotifier;

  static const Duration _cacheTtl = Duration(minutes: 5);
  static const Duration _todayCacheTtl = Duration(minutes: 2);
  final Map<String, ({DateTime fetchedAt, HealthSyncSnapshot snapshot})>
      _memoryCache = {};
  ({DateTime fetchedAt, TodayHealthSummary summary})? _todayCache;
  Future<TodayHealthSummary?>? _inFlightToday;

  NativeHealthPlatform get platform => _service.currentPlatform;

  bool get isConnected => _prefs.getBool(AppConstants.prefHealthConnected) ?? false;

  int get stepGoal => _prefs.getInt(AppConstants.prefHealthStepGoal) ?? 10000;

  int get calorieGoalKcal =>
      _prefs.getInt(AppConstants.prefHealthCalorieGoal) ?? 600;

  int get sleepGoalMinutes =>
      _prefs.getInt(AppConstants.prefHealthSleepGoalMin) ?? 480;

  DateTime? get lastSyncAt {
    final ms = _prefs.getInt(AppConstants.prefHealthLastSyncMs);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Set<HealthCategory> get enabledCategories {
    final stored = _prefs.getStringList(AppConstants.prefHealthEnabledCategories);
    if (stored == null || stored.isEmpty) {
      return HealthCategory.defaultEnabled;
    }
    final mapped = stored
        .map(HealthCategory.fromId)
        .whereType<HealthCategory>()
        .toSet();
    return mapped.isEmpty ? HealthCategory.defaultEnabled : mapped;
  }

  Future<void> setEnabledCategories(Set<HealthCategory> categories) async {
    final target = categories.isEmpty ? {HealthCategory.activity} : categories;
    await _prefs.setStringList(
      AppConstants.prefHealthEnabledCategories,
      target.map((c) => c.id).toList(growable: false),
    );
    _memoryCache.clear();
    _todayCache = null;
  }

  Future<void> setStepGoal(int goal) async {
    await _prefs.setInt(AppConstants.prefHealthStepGoal, goal.clamp(1000, 50000));
    _memoryCache.clear();
    _todayCache = null;
  }

  Future<void> setCalorieGoal(int goal) async {
    await _prefs.setInt(
      AppConstants.prefHealthCalorieGoal,
      goal.clamp(100, 5000),
    );
    _todayCache = null;
  }

  Future<void> setSleepGoal(int minutes) async {
    await _prefs.setInt(
      AppConstants.prefHealthSleepGoalMin,
      minutes.clamp(240, 720),
    );
    _todayCache = null;
  }

  Future<HealthPlatformAvailability> checkAvailability() =>
      _service.checkAvailability();

  Future<void> installOrUpdateHealthConnect() =>
      _service.installOrUpdateHealthConnect();

  Future<bool> openNativeHealthSettings() =>
      _service.openNativeHealthSettings();

  Future<HealthPermissionReport> inspectPermissions(
    Set<HealthCategory> categories,
  ) => _service.inspectPermissions(categories);

  Future<HealthPermissionReport> connectAndRequestPermissions(
    Set<HealthCategory> categories,
  ) async {
    await setEnabledCategories(categories);
    final report = await _service.requestPermissions(categories);
    final connected = report.isReadStatusOpaque
        ? report.hasRequestedBefore
        : report.anyGranted;
    await _prefs.setBool(AppConstants.prefHealthConnected, connected);
    connectedNotifier.value = connected;
    if (!connected) {
      _memoryCache.clear();
    }
    return report;
  }

  /// Fetches fresh or short-cached data ONLY when the integration is connected.
  Future<HealthSyncSnapshot?> syncRange(
    HealthDateRange range, {
    bool forceRefresh = false,
  }) async {
    if (!isConnected) return null;

    final categories = enabledCategories;
    final catKey = (categories.map((c) => c.id).toList()..sort()).join(',');
    final key = '${range.cacheKey}|$catKey|$stepGoal';

    if (!forceRefresh) {
      final cached = _memoryCache[key];
      if (cached != null &&
          DateTime.now().difference(cached.fetchedAt) <= _cacheTtl) {
        return cached.snapshot.copyWith(isFromCache: true);
      }
    }

    if (forceRefresh) {
      _todayCache = null;
    }

    final snapshot = await _service.fetchSnapshot(
      range: range,
      enabledCategories: categories,
      stepGoal: stepGoal,
    );
    _memoryCache[key] = (fetchedAt: snapshot.syncedAt, snapshot: snapshot);
    await _prefs.setInt(
      AppConstants.prefHealthLastSyncMs,
      snapshot.syncedAt.millisecondsSinceEpoch,
    );
    return snapshot;
  }

  /// Fetches today's aggregated health summary with short-lived caching and
  /// overlapping-request coalescing so Home rebuilds never spam native APIs.
  Future<TodayHealthSummary?> syncToday({
    HealthPermissionReport? permissionReport,
    bool forceRefresh = false,
  }) async {
    if (!isConnected) return null;

    final now = DateTime.now();
    final cached = _todayCache;
    if (!forceRefresh &&
        cached != null &&
        cached.summary.date.year == now.year &&
        cached.summary.date.month == now.month &&
        cached.summary.date.day == now.day &&
        now.difference(cached.fetchedAt) <= _todayCacheTtl) {
      return cached.summary.copyWith(isFromCache: true);
    }

    final pending = _inFlightToday;
    if (!forceRefresh && pending != null) {
      return pending;
    }

    final categories = enabledCategories;
    final future = () async {
      final report = permissionReport ?? await inspectPermissions(categories);
      if (!report.isReadStatusOpaque && !report.anyGranted) {
        return null;
      }
      final summary = await _service.fetchTodaySummary(
        enabledCategories: categories,
        permissionReport: report,
        stepGoal: stepGoal,
        calorieGoalKcal: calorieGoalKcal,
        sleepGoalMinutes: sleepGoalMinutes,
      );
      _todayCache = (fetchedAt: summary.syncedAt, summary: summary);
      await _prefs.setInt(
        AppConstants.prefHealthLastSyncMs,
        summary.syncedAt.millisecondsSinceEpoch,
      );
      return summary;
    }();

    _inFlightToday = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightToday, future)) {
        _inFlightToday = null;
      }
    }
  }

  /// Disconnects health integration inside the app without deleting records
  /// in Apple Health or Google Health Connect.
  Future<void> disconnect({bool revokeAndroid = false}) async {
    _memoryCache.clear();
    _todayCache = null;
    await _prefs.setBool(AppConstants.prefHealthConnected, false);
    connectedNotifier.value = false;
    await _prefs.remove(AppConstants.prefHealthLastSyncMs);
    if (revokeAndroid) {
      await _service.revokeAndroidPermissions();
    }
  }
}
