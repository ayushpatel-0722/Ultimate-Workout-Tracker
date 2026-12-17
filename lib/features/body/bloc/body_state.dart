import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';

class LeftRightRowData extends Equatable {
  const LeftRightRowData({
    required this.label,
    required this.rightValue,
    required this.leftValue,
    required this.diffPct,
    required this.balance,
    required this.isWeight,
  });

  final String label;
  final double rightValue;
  final double leftValue;
  final double diffPct;
  final BalanceCategory balance;
  final bool isWeight;

  @override
  List<Object?> get props => [
    label,
    rightValue,
    leftValue,
    diffPct,
    balance,
    isWeight,
  ];
}

class BodyRatiosData extends Equatable {
  const BodyRatiosData({this.whr, this.whtr, this.leanMassKg});

  final double? whr;
  final double? whtr;
  final double? leanMassKg;

  bool get isEmpty => whr == null && whtr == null && leanMassKg == null;

  @override
  List<Object?> get props => [whr, whtr, leanMassKg];
}

sealed class BodyState extends Equatable {
  const BodyState();

  @override
  List<Object?> get props => [];
}

final class BodyLoading extends BodyState {
  const BodyLoading();
}

final class BodyEmpty extends BodyState {
  const BodyEmpty();
}

final class BodyLoaded extends BodyState {
  const BodyLoaded({
    required this.entries,
    required this.latest,
    this.previous,
    this.fallbackHeightCm,
    required this.chartMetric,
    required this.chartRange,
    required this.availableChartMetrics,
    required this.series,
    required this.leftRightRows,
    required this.ratios,
    this.selectMode = false,
    this.selectedIds = const [],
  });

  final List<BodyMeasurement> entries;
  final BodyMeasurement latest;
  final BodyMeasurement? previous;
  final double? fallbackHeightCm;
  final BodyMetric chartMetric;
  final ProgressRange chartRange;
  final List<BodyMetric> availableChartMetrics;
  final List<({DateTime date, double value})> series;
  final List<LeftRightRowData> leftRightRows;
  final BodyRatiosData ratios;
  final bool selectMode;
  final List<String> selectedIds;

  BodyLoaded copyWith({
    List<BodyMeasurement>? entries,
    BodyMeasurement? latest,
    BodyMeasurement? previous,
    double? fallbackHeightCm,
    BodyMetric? chartMetric,
    ProgressRange? chartRange,
    List<BodyMetric>? availableChartMetrics,
    List<({DateTime date, double value})>? series,
    List<LeftRightRowData>? leftRightRows,
    BodyRatiosData? ratios,
    bool? selectMode,
    List<String>? selectedIds,
  }) {
    return BodyLoaded(
      entries: entries ?? this.entries,
      latest: latest ?? this.latest,
      previous: previous ?? this.previous,
      fallbackHeightCm: fallbackHeightCm ?? this.fallbackHeightCm,
      chartMetric: chartMetric ?? this.chartMetric,
      chartRange: chartRange ?? this.chartRange,
      availableChartMetrics:
          availableChartMetrics ?? this.availableChartMetrics,
      series: series ?? this.series,
      leftRightRows: leftRightRows ?? this.leftRightRows,
      ratios: ratios ?? this.ratios,
      selectMode: selectMode ?? this.selectMode,
      selectedIds: selectedIds ?? this.selectedIds,
    );
  }

  @override
  List<Object?> get props => [
    entries,
    latest,
    previous,
    fallbackHeightCm,
    chartMetric,
    chartRange,
    availableChartMetrics,
    series,
    leftRightRows,
    ratios,
    selectMode,
    selectedIds,
  ];
}

final class BodyError extends BodyState {
  const BodyError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
