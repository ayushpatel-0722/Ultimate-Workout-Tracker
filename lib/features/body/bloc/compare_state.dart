import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';

enum ComparePreset {
  latestVsPrevious('Latest vs previous'),
  oneMonth('1 month'),
  threeMonths('3 months'),
  sixMonths('6 months'),
  oneYear('1 year'),
  first('First entry'),
  custom('Custom');

  const ComparePreset(this.label);
  final String label;
}

class CompareRow extends Equatable {
  const CompareRow({
    required this.label,
    this.metric,
    this.aValue,
    this.bValue,
    this.delta,
    this.pctChange,
    this.customChgText,
    this.tone = ChangeTone.neutral,
    this.isPercentage = false,
  });

  final String label;
  final BodyMetric? metric;
  final double? aValue;
  final double? bValue;
  final double? delta;
  final double? pctChange;
  final String? customChgText;
  final ChangeTone tone;
  final bool isPercentage;

  @override
  List<Object?> get props => [
    label,
    metric,
    aValue,
    bValue,
    delta,
    pctChange,
    customChgText,
    tone,
    isPercentage,
  ];
}

class CompareGroup extends Equatable {
  const CompareGroup({required this.title, required this.rows});

  final String title;
  final List<CompareRow> rows;

  @override
  List<Object?> get props => [title, rows];
}

class CompareState extends Equatable {
  const CompareState({
    this.preset = ComparePreset.threeMonths,
    this.entryA,
    this.entryB,
    this.days = 0,
    this.groups = const [],
    this.notMeasuredInBoth = const [],
    this.infoMessage,
    this.disabledReason,
    this.weightRatePerWeek,
    this.weightDelta,
    this.fatPctDelta,
    this.muscleDelta,
  });

  final ComparePreset preset;
  final BodyMeasurement? entryA;
  final BodyMeasurement? entryB;
  final int days;
  final List<CompareGroup> groups;
  final List<CompareRow> notMeasuredInBoth;
  final String? infoMessage;
  final String? disabledReason;
  final double? weightRatePerWeek;
  final double? weightDelta;
  final double? fatPctDelta;
  final double? muscleDelta;

  bool get isDisabled => disabledReason != null;

  @override
  List<Object?> get props => [
    preset,
    entryA,
    entryB,
    days,
    groups,
    notMeasuredInBoth,
    infoMessage,
    disabledReason,
    weightRatePerWeek,
    weightDelta,
    fatPctDelta,
    muscleDelta,
  ];
}
