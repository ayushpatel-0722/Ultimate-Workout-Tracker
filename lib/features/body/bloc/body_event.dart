import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';

sealed class BodyEvent extends Equatable {
  const BodyEvent();

  @override
  List<Object?> get props => [];
}

final class LoadBody extends BodyEvent {
  const LoadBody();
}

final class AddMeasurement extends BodyEvent {
  const AddMeasurement(this.entry);

  final BodyMeasurement entry;

  @override
  List<Object?> get props => [entry];
}

final class UpdateMeasurement extends BodyEvent {
  const UpdateMeasurement(this.entry);

  final BodyMeasurement entry;

  @override
  List<Object?> get props => [entry];
}

final class DeleteMeasurement extends BodyEvent {
  const DeleteMeasurement(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class ChangeChartMetric extends BodyEvent {
  const ChangeChartMetric(this.metric);

  final BodyMetric metric;

  @override
  List<Object?> get props => [metric];
}

final class ChangeChartRange extends BodyEvent {
  const ChangeChartRange(this.range);

  final ProgressRange range;

  @override
  List<Object?> get props => [range];
}

final class ToggleSelectMode extends BodyEvent {
  const ToggleSelectMode();
}

final class ToggleSelect extends BodyEvent {
  const ToggleSelect(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
