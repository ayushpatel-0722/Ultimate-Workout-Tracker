import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';

class ExerciseListItem extends Equatable {
  const ExerciseListItem({
    required this.exercise,
    required this.categoryName,
    required this.categorySortOrder,
  });

  final Exercise exercise;
  final String categoryName;
  final int categorySortOrder;

  @override
  List<Object?> get props => [exercise, categoryName, categorySortOrder];
}

enum ProgressMetric {
  maxWeight('Max weight'),
  est1Rm('Est. 1RM'),
  volume('Volume'),
  duration('Time'),
  distance('Distance');

  const ProgressMetric(this.label);
  final String label;
}

enum ProgressRange {
  m1('1M', 30),
  m3('3M', 90),
  m6('6M', 180),
  y1('1Y', 365),
  all('All', null);

  const ProgressRange(this.label, this.days);
  final String label;
  final int? days;
}

class ExerciseStats extends Equatable {
  const ExerciseStats({
    required this.bestSetValue,
    required this.secondStatLabel,
    required this.secondStatValue,
    required this.lastDoneValue,
    required this.hasHistory,
  });

  const ExerciseStats.empty({String secondLabel = 'Est. 1RM'})
    : this(
        bestSetValue: '—',
        secondStatLabel: secondLabel,
        secondStatValue: '—',
        lastDoneValue: '—',
        hasHistory: false,
      );

  final String bestSetValue;
  final String secondStatLabel;
  final String secondStatValue;
  final String lastDoneValue;
  final bool hasHistory;

  @override
  List<Object?> get props => [
    bestSetValue,
    secondStatLabel,
    secondStatValue,
    lastDoneValue,
    hasHistory,
  ];
}

class ProgressPoint extends Equatable {
  const ProgressPoint({
    required this.date,
    required this.value,
    required this.tooltipLabel,
    this.isPr = false,
  });

  final DateTime date;
  final double value;
  final String tooltipLabel;
  final bool isPr;

  @override
  List<Object?> get props => [date, value, tooltipLabel, isPr];
}

class ExerciseSessionSummary extends Equatable {
  const ExerciseSessionSummary({
    required this.sessionId,
    required this.date,
    required this.summary,
    this.isPr = false,
  });

  final String sessionId;
  final DateTime date;
  final String summary;
  final bool isPr;

  @override
  List<Object?> get props => [sessionId, date, summary, isPr];
}
