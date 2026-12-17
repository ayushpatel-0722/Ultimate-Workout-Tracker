import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';

/// Lifecycle & synchronization states for Health Integration.
enum HealthSyncPhase {
  initial,
  checkingAvailability,
  platformUnavailable,
  healthConnectInstallRequired,
  notConnected,
  requestingPermissions,
  permissionDenied,
  partiallyAuthorized,
  fetchingData,
  dataLoaded,
  empty,
  error,
}

class HealthState extends Equatable {
  const HealthState({
    this.phase = HealthSyncPhase.initial,
    this.platform = NativeHealthPlatform.unsupported,
    this.availability = HealthPlatformAvailability.unavailable,
    this.enabledCategories = const {},
    this.permissionReport,
    this.selectedFilter = HealthDateFilterPreset.today,
    this.dateRange,
    this.stepGoal = 10000,
    this.calorieGoalKcal = 600,
    this.sleepGoalMinutes = 480,
    this.snapshot,
    this.todaySummary,
    this.lastSyncedAt,
    this.isConnected = false,
    this.isSyncing = false,
    this.isSyncingToday = false,
    this.todayPermissionDenied = false,
    this.statusMessage,
    this.errorMessage,
    this.todayErrorMessage,
  });

  final HealthSyncPhase phase;
  final NativeHealthPlatform platform;
  final HealthPlatformAvailability availability;
  final Set<HealthCategory> enabledCategories;
  final HealthPermissionReport? permissionReport;
  final HealthDateFilterPreset selectedFilter;
  final HealthDateRange? dateRange;
  final int stepGoal;
  final int calorieGoalKcal;
  final int sleepGoalMinutes;
  final HealthSyncSnapshot? snapshot;
  final TodayHealthSummary? todaySummary;
  final DateTime? lastSyncedAt;
  final bool isConnected;
  final bool isSyncing;
  final bool isSyncingToday;
  final bool todayPermissionDenied;
  final String? statusMessage;
  final String? errorMessage;
  final String? todayErrorMessage;

  HealthState copyWith({
    HealthSyncPhase? phase,
    NativeHealthPlatform? platform,
    HealthPlatformAvailability? availability,
    Set<HealthCategory>? enabledCategories,
    HealthPermissionReport? permissionReport,
    bool clearPermissionReport = false,
    HealthDateFilterPreset? selectedFilter,
    HealthDateRange? dateRange,
    int? stepGoal,
    int? calorieGoalKcal,
    int? sleepGoalMinutes,
    HealthSyncSnapshot? snapshot,
    bool clearSnapshot = false,
    TodayHealthSummary? todaySummary,
    bool clearTodaySummary = false,
    DateTime? lastSyncedAt,
    bool clearLastSyncedAt = false,
    bool? isConnected,
    bool? isSyncing,
    bool? isSyncingToday,
    bool? todayPermissionDenied,
    String? statusMessage,
    bool clearStatusMessage = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? todayErrorMessage,
    bool clearTodayErrorMessage = false,
  }) {
    return HealthState(
      phase: phase ?? this.phase,
      platform: platform ?? this.platform,
      availability: availability ?? this.availability,
      enabledCategories: enabledCategories ?? this.enabledCategories,
      permissionReport: clearPermissionReport
          ? null
          : (permissionReport ?? this.permissionReport),
      selectedFilter: selectedFilter ?? this.selectedFilter,
      dateRange: dateRange ?? this.dateRange,
      stepGoal: stepGoal ?? this.stepGoal,
      calorieGoalKcal: calorieGoalKcal ?? this.calorieGoalKcal,
      sleepGoalMinutes: sleepGoalMinutes ?? this.sleepGoalMinutes,
      snapshot: clearSnapshot ? null : (snapshot ?? this.snapshot),
      todaySummary: clearTodaySummary
          ? null
          : (todaySummary ?? this.todaySummary),
      lastSyncedAt: clearLastSyncedAt
          ? null
          : (lastSyncedAt ?? this.lastSyncedAt),
      isConnected: isConnected ?? this.isConnected,
      isSyncing: isSyncing ?? this.isSyncing,
      isSyncingToday: isSyncingToday ?? this.isSyncingToday,
      todayPermissionDenied:
          todayPermissionDenied ?? this.todayPermissionDenied,
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      todayErrorMessage: clearTodayErrorMessage
          ? null
          : (todayErrorMessage ?? this.todayErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    phase,
    platform,
    availability,
    enabledCategories,
    permissionReport,
    selectedFilter,
    dateRange,
    stepGoal,
    calorieGoalKcal,
    sleepGoalMinutes,
    snapshot,
    todaySummary,
    lastSyncedAt,
    isConnected,
    isSyncing,
    isSyncingToday,
    todayPermissionDenied,
    statusMessage,
    errorMessage,
    todayErrorMessage,
  ];
}
