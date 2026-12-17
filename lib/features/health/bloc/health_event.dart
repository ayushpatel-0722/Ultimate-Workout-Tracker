import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';

sealed class HealthEvent extends Equatable {
  const HealthEvent();

  @override
  List<Object?> get props => [];
}

final class InitializeHealth extends HealthEvent {
  const InitializeHealth();
}

final class RefreshHealthOnResume extends HealthEvent {
  const RefreshHealthOnResume();
}

final class ToggleHealthCategory extends HealthEvent {
  const ToggleHealthCategory(this.category, this.enabled);

  final HealthCategory category;
  final bool enabled;

  @override
  List<Object?> get props => [category, enabled];
}

final class UpdateStepGoal extends HealthEvent {
  const UpdateStepGoal(this.stepGoal);

  final int stepGoal;

  @override
  List<Object?> get props => [stepGoal];
}

final class UpdateCalorieGoal extends HealthEvent {
  const UpdateCalorieGoal(this.calorieGoalKcal);

  final int calorieGoalKcal;

  @override
  List<Object?> get props => [calorieGoalKcal];
}

final class UpdateSleepGoal extends HealthEvent {
  const UpdateSleepGoal(this.sleepGoalMinutes);

  final int sleepGoalMinutes;

  @override
  List<Object?> get props => [sleepGoalMinutes];
}

final class LoadTodayHealth extends HealthEvent {
  const LoadTodayHealth({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

final class ConnectHealth extends HealthEvent {
  const ConnectHealth();
}

final class DisconnectHealth extends HealthEvent {
  const DisconnectHealth({this.revokeAndroidPermissions = false});

  final bool revokeAndroidPermissions;

  @override
  List<Object?> get props => [revokeAndroidPermissions];
}

final class InstallHealthConnect extends HealthEvent {
  const InstallHealthConnect();
}

final class OpenHealthSettings extends HealthEvent {
  const OpenHealthSettings();
}

final class SelectDateFilter extends HealthEvent {
  const SelectDateFilter(this.preset, {this.customRange});

  final HealthDateFilterPreset preset;
  final DateTimeRange? customRange;

  @override
  List<Object?> get props => [preset, customRange];
}

final class SyncHealthNow extends HealthEvent {
  const SyncHealthNow();
}

final class ClearHealthMessage extends HealthEvent {
  const ClearHealthMessage();
}
