import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health/health.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_event.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_state.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';
import 'package:ultimateworkouttracker/features/health/data/repositories/health_repository.dart';

class HealthBloc extends Bloc<HealthEvent, HealthState> {
  HealthBloc({required HealthRepository repository})
    : _repo = repository,
      super(
        HealthState(
          platform: repository.platform,
          enabledCategories: repository.enabledCategories,
          stepGoal: repository.stepGoal,
          calorieGoalKcal: repository.calorieGoalKcal,
          sleepGoalMinutes: repository.sleepGoalMinutes,
          lastSyncedAt: repository.lastSyncAt,
          isConnected: repository.isConnected,
          dateRange: HealthDateRange.fromPreset(HealthDateFilterPreset.today),
        ),
      ) {
    on<InitializeHealth>(_onInitialize);
    on<RefreshHealthOnResume>(_onRefreshOnResume);
    on<LoadTodayHealth>(_onLoadTodayHealth);
    on<ToggleHealthCategory>(_onToggleCategory);
    on<UpdateStepGoal>(_onUpdateStepGoal);
    on<UpdateCalorieGoal>(_onUpdateCalorieGoal);
    on<UpdateSleepGoal>(_onUpdateSleepGoal);
    on<ConnectHealth>(_onConnect);
    on<DisconnectHealth>(_onDisconnect);
    on<InstallHealthConnect>(_onInstallHealthConnect);
    on<OpenHealthSettings>(_onOpenSettings);
    on<SelectDateFilter>(_onSelectDateFilter);
    on<SyncHealthNow>(_onSyncNow);
    on<ClearHealthMessage>(_onClearMessage);
  }

  final HealthRepository _repo;

  Future<void> _onInitialize(
    InitializeHealth event,
    Emitter<HealthState> emit,
  ) async {
    emit(
      state.copyWith(
        phase: HealthSyncPhase.checkingAvailability,
        platform: _repo.platform,
        enabledCategories: _repo.enabledCategories,
        stepGoal: _repo.stepGoal,
        lastSyncedAt: _repo.lastSyncAt,
        clearErrorMessage: true,
        clearStatusMessage: true,
      ),
    );
    await _evaluateAvailabilityAndSync(emit, forceRefresh: false);
  }

  Future<void> _onRefreshOnResume(
    RefreshHealthOnResume event,
    Emitter<HealthState> emit,
  ) async {
    if (state.phase == HealthSyncPhase.requestingPermissions) return;
    await _evaluateAvailabilityAndSync(emit, forceRefresh: _repo.isConnected);
  }

  Future<void> _evaluateAvailabilityAndSync(
    Emitter<HealthState> emit, {
    required bool forceRefresh,
  }) async {
    try {
      final availability = await _repo.checkAvailability();
      if (availability == HealthPlatformAvailability.unavailable) {
        emit(
          state.copyWith(
            phase: HealthSyncPhase.platformUnavailable,
            availability: availability,
            isConnected: false,
            isSyncing: false,
            clearSnapshot: true,
          ),
        );
        return;
      }

      if (availability == HealthPlatformAvailability.installOrUpdateRequired) {
        emit(
          state.copyWith(
            phase: HealthSyncPhase.healthConnectInstallRequired,
            availability: availability,
            isConnected: false,
            isSyncing: false,
            clearSnapshot: true,
          ),
        );
        return;
      }

      final categories = _repo.enabledCategories;
      final report = await _repo.inspectPermissions(categories);

      if (!_repo.isConnected) {
        emit(
          state.copyWith(
            phase: HealthSyncPhase.notConnected,
            availability: availability,
            enabledCategories: categories,
            permissionReport: report,
            isConnected: false,
            isSyncing: false,
            clearSnapshot: true,
          ),
        );
        return;
      }

      // On Android, check if the user revoked all permissions in system settings.
      if (!report.isReadStatusOpaque && !report.anyGranted) {
        await _repo.disconnect();
        emit(
          state.copyWith(
            phase: HealthSyncPhase.permissionDenied,
            availability: availability,
            enabledCategories: categories,
            permissionReport: report,
            isConnected: false,
            isSyncing: false,
            clearSnapshot: true,
            errorMessage:
                'Health permissions were revoked. Please grant access again to resume syncing.',
          ),
        );
        return;
      }

      await _syncCurrentRange(
        emit,
        availability: availability,
        report: report,
        forceRefresh: forceRefresh,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[HealthSync] availability/sync error (${e.runtimeType}): $e\n$st');
      }
      emit(
        state.copyWith(
          phase: HealthSyncPhase.error,
          isSyncing: false,
          errorMessage: _friendlyErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onToggleCategory(
    ToggleHealthCategory event,
    Emitter<HealthState> emit,
  ) async {
    final next = Set<HealthCategory>.from(state.enabledCategories);
    if (event.enabled) {
      next.add(event.category);
    } else if (next.length > 1) {
      next.remove(event.category);
    } else {
      emit(
        state.copyWith(
          statusMessage: 'Select at least one health category to sync.',
        ),
      );
      return;
    }

    await _repo.setEnabledCategories(next);
    emit(state.copyWith(enabledCategories: next, clearStatusMessage: true));
    if (state.isConnected) {
      await _syncCurrentRange(
        emit,
        availability: state.availability,
        report: state.permissionReport,
        forceRefresh: true,
      );
    }
  }

  Future<void> _onUpdateStepGoal(
    UpdateStepGoal event,
    Emitter<HealthState> emit,
  ) async {
    await _repo.setStepGoal(event.stepGoal);
    emit(
      state.copyWith(
        stepGoal: _repo.stepGoal,
        statusMessage: 'Daily step goal updated to ${_repo.stepGoal} steps.',
      ),
    );
    if (state.isConnected) {
      await _syncCurrentRange(
        emit,
        availability: state.availability,
        report: state.permissionReport,
        forceRefresh: true,
      );
    }
  }

  Future<void> _onUpdateCalorieGoal(
    UpdateCalorieGoal event,
    Emitter<HealthState> emit,
  ) async {
    await _repo.setCalorieGoal(event.calorieGoalKcal);
    emit(
      state.copyWith(
        calorieGoalKcal: _repo.calorieGoalKcal,
        statusMessage:
            'Daily calorie goal updated to ${_repo.calorieGoalKcal} kcal.',
      ),
    );
    if (state.isConnected) {
      await _refreshTodayInternal(
        emit,
        report: state.permissionReport,
        forceRefresh: true,
      );
    }
  }

  Future<void> _onUpdateSleepGoal(
    UpdateSleepGoal event,
    Emitter<HealthState> emit,
  ) async {
    await _repo.setSleepGoal(event.sleepGoalMinutes);
    emit(
      state.copyWith(
        sleepGoalMinutes: _repo.sleepGoalMinutes,
        statusMessage: 'Daily sleep goal updated.',
      ),
    );
    if (state.isConnected) {
      await _refreshTodayInternal(
        emit,
        report: state.permissionReport,
        forceRefresh: true,
      );
    }
  }

  Future<void> _onLoadTodayHealth(
    LoadTodayHealth event,
    Emitter<HealthState> emit,
  ) async {
    if (state.isSyncingToday && !event.forceRefresh) return;

    emit(
      state.copyWith(
        isSyncingToday: true,
        platform: _repo.platform,
        enabledCategories: _repo.enabledCategories,
        stepGoal: _repo.stepGoal,
        calorieGoalKcal: _repo.calorieGoalKcal,
        sleepGoalMinutes: _repo.sleepGoalMinutes,
        clearTodayErrorMessage: true,
      ),
    );

    try {
      final availability = await _repo.checkAvailability();
      if (availability != HealthPlatformAvailability.available) {
        emit(
          state.copyWith(
            availability: availability,
            phase: availability ==
                    HealthPlatformAvailability.installOrUpdateRequired
                ? HealthSyncPhase.healthConnectInstallRequired
                : HealthSyncPhase.platformUnavailable,
            isConnected: false,
            isSyncingToday: false,
            todayPermissionDenied: false,
            clearTodaySummary: true,
          ),
        );
        return;
      }

      final categories = _repo.enabledCategories;
      final report = await _repo.inspectPermissions(categories);

      if (!_repo.isConnected) {
        emit(
          state.copyWith(
            availability: availability,
            phase: HealthSyncPhase.notConnected,
            permissionReport: report,
            isConnected: false,
            isSyncingToday: false,
            todayPermissionDenied: false,
            clearTodaySummary: true,
          ),
        );
        return;
      }

      if (!report.isReadStatusOpaque && !report.anyGranted) {
        await _repo.disconnect();
        emit(
          state.copyWith(
            availability: availability,
            phase: HealthSyncPhase.permissionDenied,
            permissionReport: report,
            isConnected: false,
            isSyncingToday: false,
            todayPermissionDenied: true,
            clearTodaySummary: true,
          ),
        );
        return;
      }

      await _refreshTodayInternal(
        emit,
        availability: availability,
        report: report,
        forceRefresh: event.forceRefresh,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[HealthSync] today sync error (${e.runtimeType}): $e\n$st');
      }
      emit(
        state.copyWith(
          isSyncingToday: false,
          todayErrorMessage: _friendlyErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onConnect(
    ConnectHealth event,
    Emitter<HealthState> emit,
  ) async {
    emit(
      state.copyWith(
        phase: HealthSyncPhase.requestingPermissions,
        isSyncing: true,
        clearErrorMessage: true,
        clearStatusMessage: true,
      ),
    );

    try {
      final availability = await _repo.checkAvailability();
      if (availability != HealthPlatformAvailability.available) {
        emit(
          state.copyWith(
            phase: availability ==
                    HealthPlatformAvailability.installOrUpdateRequired
                ? HealthSyncPhase.healthConnectInstallRequired
                : HealthSyncPhase.platformUnavailable,
            availability: availability,
            isSyncing: false,
            isConnected: false,
          ),
        );
        return;
      }

      final categories = state.enabledCategories.isEmpty
          ? HealthCategory.defaultEnabled
          : state.enabledCategories;

      final report = await _repo.connectAndRequestPermissions(categories);
      final connected = _repo.isConnected;

      if (!connected) {
        emit(
          state.copyWith(
            phase: HealthSyncPhase.permissionDenied,
            availability: availability,
            permissionReport: report,
            isConnected: false,
            isSyncing: false,
            errorMessage:
                'Permission was not granted. You can allow read access anytime in ${state.platform.label} settings.',
          ),
        );
        return;
      }

      await _syncCurrentRange(
        emit,
        availability: availability,
        report: report,
        forceRefresh: true,
      );
    } catch (e) {
      emit(
        state.copyWith(
          phase: HealthSyncPhase.error,
          isSyncing: false,
          errorMessage: _friendlyErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onDisconnect(
    DisconnectHealth event,
    Emitter<HealthState> emit,
  ) async {
    await _repo.disconnect(revokeAndroid: event.revokeAndroidPermissions);
    emit(
      state.copyWith(
        phase: HealthSyncPhase.notConnected,
        isConnected: false,
        isSyncing: false,
        isSyncingToday: false,
        todayPermissionDenied: false,
        clearSnapshot: true,
        clearTodaySummary: true,
        clearLastSyncedAt: true,
        clearPermissionReport: true,
        clearErrorMessage: true,
        clearTodayErrorMessage: true,
        statusMessage:
            '${state.platform.label} disconnected. Your health records remain untouched on your device.',
      ),
    );
  }

  Future<void> _onInstallHealthConnect(
    InstallHealthConnect event,
    Emitter<HealthState> emit,
  ) async {
    try {
      await _repo.installOrUpdateHealthConnect();
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: _friendlyErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onOpenSettings(
    OpenHealthSettings event,
    Emitter<HealthState> emit,
  ) async {
    final opened = await _repo.openNativeHealthSettings();
    if (!opened) {
      emit(
        state.copyWith(
          statusMessage:
              'Please open your device Settings app and manage permissions for ${state.platform.label}.',
        ),
      );
    }
  }

  Future<void> _onSelectDateFilter(
    SelectDateFilter event,
    Emitter<HealthState> emit,
  ) async {
    final range = HealthDateRange.fromPreset(
      event.preset,
      customRange: event.customRange,
    );
    emit(
      state.copyWith(
        selectedFilter: event.preset,
        dateRange: range,
        clearErrorMessage: true,
        clearStatusMessage: true,
      ),
    );
    if (!state.isConnected) return;

    await _syncCurrentRange(
      emit,
      availability: state.availability,
      report: state.permissionReport,
      forceRefresh: false,
    );
  }

  Future<void> _onSyncNow(
    SyncHealthNow event,
    Emitter<HealthState> emit,
  ) async {
    if (!state.isConnected) {
      add(const ConnectHealth());
      return;
    }
    await _syncCurrentRange(
      emit,
      availability: state.availability,
      report: state.permissionReport,
      forceRefresh: true,
    );
  }

  Future<void> _syncCurrentRange(
    Emitter<HealthState> emit, {
    required HealthPlatformAvailability availability,
    required HealthPermissionReport? report,
    required bool forceRefresh,
  }) async {
    final range = state.dateRange ??
        HealthDateRange.fromPreset(state.selectedFilter);

    emit(
      state.copyWith(
        phase: state.snapshot == null
            ? HealthSyncPhase.fetchingData
            : state.phase,
        availability: availability,
        permissionReport: report,
        isConnected: true,
        isSyncing: true,
        clearErrorMessage: true,
      ),
    );

    try {
      final snapshot = await _repo.syncRange(
        range,
        forceRefresh: forceRefresh,
      );
      if (snapshot == null) {
        emit(
          state.copyWith(
            phase: HealthSyncPhase.notConnected,
            isConnected: false,
            isSyncing: false,
            clearSnapshot: true,
          ),
        );
        return;
      }

      final partial = report?.isPartiallyAuthorized ?? false;
      final phase = snapshot.isEmpty
          ? (partial
                ? HealthSyncPhase.partiallyAuthorized
                : HealthSyncPhase.empty)
          : (partial
                ? HealthSyncPhase.partiallyAuthorized
                : HealthSyncPhase.dataLoaded);

      emit(
        state.copyWith(
          phase: phase,
          availability: availability,
          permissionReport: report,
          isConnected: true,
          isSyncing: false,
          todayPermissionDenied: false,
          snapshot: snapshot,
          lastSyncedAt: _repo.lastSyncAt ?? snapshot.syncedAt,
          dateRange: range,
        ),
      );
      await _refreshTodayInternal(
        emit,
        availability: availability,
        report: report,
        forceRefresh: forceRefresh,
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[HealthSync] range sync error (${e.runtimeType}): $e\n$st');
      }
      emit(
        state.copyWith(
          phase: HealthSyncPhase.error,
          isSyncing: false,
          errorMessage: _friendlyErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _refreshTodayInternal(
    Emitter<HealthState> emit, {
    HealthPlatformAvailability? availability,
    required HealthPermissionReport? report,
    required bool forceRefresh,
  }) async {
    try {
      final summary = await _repo.syncToday(
        permissionReport: report,
        forceRefresh: forceRefresh,
      );
      if (summary == null) {
        emit(
          state.copyWith(
            isSyncingToday: false,
            clearTodaySummary: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          availability: availability ?? state.availability,
          permissionReport: report ?? state.permissionReport,
          isConnected: true,
          isSyncingToday: false,
          todayPermissionDenied: false,
          todaySummary: summary,
          lastSyncedAt: _repo.lastSyncAt ?? summary.syncedAt,
          clearTodayErrorMessage: true,
        ),
      );
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[HealthSync] today internal error (${e.runtimeType}): $e\n$st');
      }
      emit(
        state.copyWith(
          isSyncingToday: false,
          todayErrorMessage: _friendlyErrorMessage(e),
        ),
      );
    }
  }

  void _onClearMessage(ClearHealthMessage event, Emitter<HealthState> emit) {
    emit(
      state.copyWith(
        clearStatusMessage: true,
        clearErrorMessage: true,
        clearTodayErrorMessage: true,
      ),
    );
  }

  String _friendlyErrorMessage(Object error) {
    if (error is HealthException) {
      return switch (error.errorCode) {
        HealthErrorCode.permissionDenied =>
          'Health permissions are required to sync data. Open Settings to allow access.',
        HealthErrorCode.notSupported =>
          'Some requested health metrics are not supported on this device.',
        HealthErrorCode.rateLimitExceeded =>
          'Too many sync requests right now. Please wait a moment and try again.',
        _ =>
          'Could not synchronize health records right now. Please try again.',
      };
    }
    if (error is PlatformException) {
      return 'Unable to reach ${state.platform.label}. Please verify permissions and try again.';
    }
    return 'Something went wrong while synchronizing health data. Please try again.';
  }
}
