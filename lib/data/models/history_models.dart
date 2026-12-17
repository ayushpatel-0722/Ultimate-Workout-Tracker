import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';

enum HistoryDatePreset {
  last7Days('Last 7 days'),
  thisMonth('This month'),
  custom('Custom');

  const HistoryDatePreset(this.label);
  final String label;
}

enum TimeOfDayFilter {
  morning('Morning (before 12)'),
  afternoon('Afternoon'),
  evening('Evening');

  const TimeOfDayFilter(this.label);
  final String label;
}

class HistoryFilter extends Equatable {
  const HistoryFilter({
    this.searchQuery = '',
    this.datePreset,
    this.fromDate,
    this.toDate,
    this.exerciseId,
    this.exerciseName,
    this.categoryIds = const {},
    this.timesOfDay = const {},
  });

  final String searchQuery;
  final HistoryDatePreset? datePreset;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? exerciseId;
  final String? exerciseName;
  final Set<String> categoryIds;
  final Set<TimeOfDayFilter> timesOfDay;

  bool get hasActiveFilters =>
      datePreset != null ||
      exerciseId != null ||
      (exerciseName != null && exerciseName!.isNotEmpty) ||
      categoryIds.isNotEmpty ||
      timesOfDay.isNotEmpty;

  HistoryFilter copyWith({
    String? searchQuery,
    HistoryDatePreset? datePreset,
    bool clearDatePreset = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    String? exerciseId,
    bool clearExerciseId = false,
    String? exerciseName,
    bool clearExerciseName = false,
    Set<String>? categoryIds,
    Set<TimeOfDayFilter>? timesOfDay,
  }) {
    return HistoryFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      datePreset: clearDatePreset ? null : (datePreset ?? this.datePreset),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      exerciseId: clearExerciseId ? null : (exerciseId ?? this.exerciseId),
      exerciseName: clearExerciseName
          ? null
          : (exerciseName ?? this.exerciseName),
      categoryIds: categoryIds ?? this.categoryIds,
      timesOfDay: timesOfDay ?? this.timesOfDay,
    );
  }

  @override
  List<Object?> get props => [
    searchQuery,
    datePreset,
    fromDate,
    toDate,
    exerciseId,
    exerciseName,
    categoryIds,
    timesOfDay,
  ];
}

class SessionSummary extends Equatable {
  const SessionSummary({
    required this.id,
    required this.subtitle,
    required this.startedAt,
    required this.completedAt,
    required this.duration,
    required this.exerciseCount,
    required this.totalVolumeKg,
    required this.cardioDurationSec,
    required this.cardioDistanceKm,
    this.cardioLabel,
    required this.prCount,
    this.notes,
  });

  final String id;
  final String subtitle;
  final DateTime startedAt;
  final DateTime completedAt;
  final Duration duration;
  final int exerciseCount;
  final double totalVolumeKg;
  final int cardioDurationSec;
  final double cardioDistanceKm;
  final String? cardioLabel;
  final int prCount;
  final String? notes;

  @override
  List<Object?> get props => [
    id,
    subtitle,
    startedAt,
    completedAt,
    duration,
    exerciseCount,
    totalVolumeKg,
    cardioDurationSec,
    cardioDistanceKm,
    cardioLabel,
    prCount,
    notes,
  ];
}

/// All finished workouts on a single local calendar date, ordered earliest first.
class HistoryDayGroup extends Equatable {
  const HistoryDayGroup({
    required this.date,
    required this.sessions,
  });

  final DateTime date;
  final List<SessionSummary> sessions;

  int get sessionCount => sessions.length;

  Duration get totalDuration => sessions.fold(
    Duration.zero,
    (sum, s) => sum + (s.duration.isNegative ? Duration.zero : s.duration),
  );

  int get totalExercises =>
      sessions.fold<int>(0, (sum, s) => sum + s.exerciseCount);

  double get totalVolumeKg =>
      sessions.fold<double>(0, (sum, s) => sum + s.totalVolumeKg);

  int get totalCardioDurationSec =>
      sessions.fold<int>(0, (sum, s) => sum + s.cardioDurationSec);

  double get totalCardioDistanceKm =>
      sessions.fold<double>(0, (sum, s) => sum + s.cardioDistanceKm);

  String? get cardioLabel {
    for (final s in sessions) {
      if (s.cardioLabel != null && s.cardioLabel!.isNotEmpty) {
        return s.cardioLabel;
      }
    }
    return null;
  }

  int get totalPrCount => sessions.fold<int>(0, (sum, s) => sum + s.prCount);

  String get subtitle {
    final seen = <String>{};
    final parts = <String>[];
    for (final s in sessions) {
      final sub = s.subtitle.trim();
      if (sub.isNotEmpty && seen.add(sub)) {
        parts.add(sub);
      }
    }
    return parts.isEmpty ? 'Workout' : parts.join(' · ');
  }

  /// Groups [sessions] by local calendar date, preserving newest-date-first
  /// order while sorting sessions within each date chronologically.
  static List<HistoryDayGroup> groupByDate(List<SessionSummary> sessions) {
    final byDay = <DateTime, List<SessionSummary>>{};
    for (final s in sessions) {
      final day = DateTime(
        s.startedAt.year,
        s.startedAt.month,
        s.startedAt.day,
      );
      byDay.putIfAbsent(day, () => []).add(s);
    }

    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final day in days)
        HistoryDayGroup(
          date: day,
          sessions: (byDay[day]!..sort((a, b) => a.startedAt.compareTo(b.startedAt))),
        ),
    ];
  }

  @override
  List<Object?> get props => [date, sessions];
}

class LoggedSetDetail extends Equatable {
  const LoggedSetDetail({required this.setLog, this.isPr = false});

  final SetLog setLog;
  final bool isPr;

  @override
  List<Object?> get props => [setLog, isPr];
}

class LoggedExercise extends Equatable {
  const LoggedExercise({
    required this.exerciseLogId,
    required this.exerciseId,
    required this.exerciseName,
    required this.trackingType,
    required this.sortOrder,
    required this.sets,
  });

  final String exerciseLogId;
  final String exerciseId;
  final String exerciseName;
  final TrackingType trackingType;
  final int sortOrder;
  final List<LoggedSetDetail> sets;

  @override
  List<Object?> get props => [
    exerciseLogId,
    exerciseId,
    exerciseName,
    trackingType,
    sortOrder,
    sets,
  ];
}

class SessionDetail extends Equatable {
  const SessionDetail({
    required this.id,
    required this.subtitle,
    required this.startedAt,
    required this.completedAt,
    required this.exercises,
    required this.totalVolumeKg,
    required this.totalSets,
    required this.totalCalories,
    this.notes,
  });

  final String id;
  final String subtitle;
  final DateTime startedAt;
  final DateTime completedAt;
  final List<LoggedExercise> exercises;
  final double totalVolumeKg;
  final int totalSets;
  final int totalCalories;
  final String? notes;

  bool get hasInvalidTimes => completedAt.isBefore(startedAt);

  Duration get duration =>
      hasInvalidTimes ? Duration.zero : completedAt.difference(startedAt);

  @override
  List<Object?> get props => [
    id,
    subtitle,
    startedAt,
    completedAt,
    exercises,
    totalVolumeKg,
    totalSets,
    totalCalories,
    notes,
  ];
}

class StreakInfo extends Equatable {
  const StreakInfo({required this.currentStreak, required this.longestStreak});

  final int currentStreak;
  final int longestStreak;

  @override
  List<Object?> get props => [currentStreak, longestStreak];
}

/// One calendar day inside the current Mon–Sun week for streak display.
class StreakWeekDay extends Equatable {
  const StreakWeekDay({
    required this.date,
    required this.weekday,
    required this.workedOut,
    required this.isRestDay,
    required this.isToday,
    required this.isFuture,
  });

  final DateTime date;
  final int weekday;
  final bool workedOut;
  final bool isRestDay;
  final bool isToday;
  final bool isFuture;

  @override
  List<Object?> get props => [
    date,
    weekday,
    workedOut,
    isRestDay,
    isToday,
    isFuture,
  ];
}

enum TimelineMetric {
  maxWeight('Max weight'),
  est1Rm('Est. 1RM'),
  volume('Volume'),
  maxReps('Max reps'),
  totalReps('Total reps'),
  longestSet('Longest set'),
  totalTime('Total time'),
  duration('Duration'),
  distance('Distance'),
  speed('Speed'),
  calories('Calories'),
  level('Level'),
  floors('Floors');

  const TimelineMetric(this.label);
  final String label;
}

class TimelinePoint extends Equatable {
  const TimelinePoint({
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

class TimelineSession extends Equatable {
  const TimelineSession({
    required this.sessionId,
    required this.date,
    required this.summary,
    this.topValueLabel,
    this.isPr = false,
  });

  final String sessionId;
  final DateTime date;
  final String summary;
  final String? topValueLabel;
  final bool isPr;

  @override
  List<Object?> get props => [sessionId, date, summary, topValueLabel, isPr];
}
