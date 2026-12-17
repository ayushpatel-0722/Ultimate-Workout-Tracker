import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';

enum HomeStatus {
  loading,
  running,
  finished,
  restDay,
  noRoutine,
  notStarted,
}

class HomeSetEntry extends Equatable {
  const HomeSetEntry({
    required this.setNumber,
    this.setLogId,
    this.lastReps,
    this.lastWeightKg,
    this.lastDurationSec,
    this.lastDistanceM,
    this.reps,
    this.weightKg,
    this.durationSec,
    this.distanceM,
    this.speedKmh,
    this.inclinePct,
    this.caloriesKcal,
    this.level,
    this.floors,
    this.isCompleted = false,
    this.isExtra = false,
    this.isTimerRunning = false,
    this.elapsedTimerSec = 0,
  });

  final int setNumber;
  final String? setLogId;
  final int? lastReps;
  final double? lastWeightKg;
  final int? lastDurationSec;
  final double? lastDistanceM;
  final int? reps;
  final double? weightKg;
  final int? durationSec;
  final double? distanceM;
  final double? speedKmh;
  final double? inclinePct;
  final int? caloriesKcal;
  final int? level;
  final int? floors;
  final bool isCompleted;
  final bool isExtra;
  final bool isTimerRunning;
  final int elapsedTimerSec;

  int get effectiveDurationSec => durationSec ?? reps ?? 0;

  HomeSetEntry copyWith({
    int? setNumber,
    String? setLogId,
    int? lastReps,
    double? lastWeightKg,
    int? lastDurationSec,
    double? lastDistanceM,
    int? reps,
    bool clearReps = false,
    double? weightKg,
    bool clearWeightKg = false,
    int? durationSec,
    bool clearDurationSec = false,
    double? distanceM,
    bool clearDistanceM = false,
    double? speedKmh,
    bool clearSpeedKmh = false,
    double? inclinePct,
    bool clearInclinePct = false,
    int? caloriesKcal,
    bool clearCaloriesKcal = false,
    int? level,
    bool clearLevel = false,
    int? floors,
    bool clearFloors = false,
    bool? isCompleted,
    bool? isExtra,
    bool? isTimerRunning,
    int? elapsedTimerSec,
  }) {
    return HomeSetEntry(
      setNumber: setNumber ?? this.setNumber,
      setLogId: setLogId ?? this.setLogId,
      lastReps: lastReps ?? this.lastReps,
      lastWeightKg: lastWeightKg ?? this.lastWeightKg,
      lastDurationSec: lastDurationSec ?? this.lastDurationSec,
      lastDistanceM: lastDistanceM ?? this.lastDistanceM,
      reps: clearReps ? null : (reps ?? this.reps),
      weightKg: clearWeightKg ? null : (weightKg ?? this.weightKg),
      durationSec: clearDurationSec ? null : (durationSec ?? this.durationSec),
      distanceM: clearDistanceM ? null : (distanceM ?? this.distanceM),
      speedKmh: clearSpeedKmh ? null : (speedKmh ?? this.speedKmh),
      inclinePct: clearInclinePct ? null : (inclinePct ?? this.inclinePct),
      caloriesKcal:
          clearCaloriesKcal ? null : (caloriesKcal ?? this.caloriesKcal),
      level: clearLevel ? null : (level ?? this.level),
      floors: clearFloors ? null : (floors ?? this.floors),
      isCompleted: isCompleted ?? this.isCompleted,
      isExtra: isExtra ?? this.isExtra,
      isTimerRunning: isTimerRunning ?? this.isTimerRunning,
      elapsedTimerSec: elapsedTimerSec ?? this.elapsedTimerSec,
    );
  }

  @override
  List<Object?> get props => [
        setNumber,
        setLogId,
        lastReps,
        lastWeightKg,
        lastDurationSec,
        lastDistanceM,
        reps,
        weightKg,
        durationSec,
        distanceM,
        speedKmh,
        inclinePct,
        caloriesKcal,
        level,
        floors,
        isCompleted,
        isExtra,
        isTimerRunning,
        elapsedTimerSec,
      ];
}

class HomeExerciseItem extends Equatable {
  const HomeExerciseItem({
    required this.id,
    this.exerciseLogId,
    required this.name,
    required this.category,
    this.equipment,
    this.trackingType = TrackingType.weightReps,
    this.defaultDurationSec,
    this.defaultDistanceM,
    this.targetText,
    this.lastSummary = 'Last: —',
    this.hintPill,
    this.activeTimerLabel,
    this.isDone = false,
    this.isExtra = false,
    this.fromEarlierSession = false,
    this.sets = const [],
  });

  final String id;
  final String? exerciseLogId;
  final String name;
  final String category;
  final String? equipment;
  final TrackingType trackingType;
  final int? defaultDurationSec;
  final int? defaultDistanceM;
  final String? targetText;
  final String lastSummary;
  final String? hintPill;
  final String? activeTimerLabel;
  final bool isDone;
  final bool isExtra;
  final bool fromEarlierSession;
  final List<HomeSetEntry> sets;

  bool get hasLoggedActivity =>
      isDone ||
      sets.any(
        (s) =>
            s.isCompleted ||
            s.isTimerRunning ||
            s.elapsedTimerSec > 0 ||
            (s.reps != null && s.reps! > 0) ||
            (s.weightKg != null && s.weightKg! > 0) ||
            (s.durationSec != null && s.durationSec! > 0) ||
            (s.distanceM != null && s.distanceM! > 0) ||
            (s.speedKmh != null && s.speedKmh! > 0) ||
            (s.inclinePct != null && s.inclinePct! > 0) ||
            (s.caloriesKcal != null && s.caloriesKcal! > 0) ||
            (s.level != null && s.level! > 0) ||
            (s.floors != null && s.floors! > 0),
      );

  bool get canRemoveExtra =>
      isExtra && !fromEarlierSession && !hasLoggedActivity;

  HomeExerciseItem copyWith({
    String? exerciseLogId,
    TrackingType? trackingType,
    int? defaultDurationSec,
    int? defaultDistanceM,
    String? targetText,
    String? activeTimerLabel,
    bool clearActiveTimerLabel = false,
    bool? isDone,
    bool? isExtra,
    bool? fromEarlierSession,
    List<HomeSetEntry>? sets,
  }) {
    return HomeExerciseItem(
      id: id,
      exerciseLogId: exerciseLogId ?? this.exerciseLogId,
      name: name,
      category: category,
      equipment: equipment,
      trackingType: trackingType ?? this.trackingType,
      defaultDurationSec: defaultDurationSec ?? this.defaultDurationSec,
      defaultDistanceM: defaultDistanceM ?? this.defaultDistanceM,
      targetText: targetText ?? this.targetText,
      lastSummary: lastSummary,
      hintPill: hintPill,
      activeTimerLabel: clearActiveTimerLabel
          ? null
          : (activeTimerLabel ?? this.activeTimerLabel),
      isDone: isDone ?? this.isDone,
      isExtra: isExtra ?? this.isExtra,
      fromEarlierSession: fromEarlierSession ?? this.fromEarlierSession,
      sets: sets ?? this.sets,
    );
  }

  @override
  List<Object?> get props => [
        id,
        exerciseLogId,
        name,
        category,
        equipment,
        trackingType,
        defaultDurationSec,
        defaultDistanceM,
        targetText,
        lastSummary,
        hintPill,
        activeTimerLabel,
        isDone,
        isExtra,
        fromEarlierSession,
        sets,
      ];
}

class StreakCelebrationData extends Equatable {
  const StreakCelebrationData({
    required this.previousStreak,
    required this.currentStreak,
    required this.longestStreak,
    required this.isNewRecord,
    required this.duration,
    required this.doneExercises,
    required this.totalExercises,
    required this.completedSets,
    required this.totalVolumeKg,
    this.weekDays = const [],
  });

  final int previousStreak;
  final int currentStreak;
  final int longestStreak;
  final bool isNewRecord;
  final Duration duration;
  final int doneExercises;
  final int totalExercises;
  final int completedSets;
  final double totalVolumeKg;
  final List<StreakWeekDay> weekDays;

  bool get streakIncreased => currentStreak > previousStreak;

  @override
  List<Object?> get props => [
        previousStreak,
        currentStreak,
        longestStreak,
        isNewRecord,
        duration,
        doneExercises,
        totalExercises,
        completedSets,
        totalVolumeKg,
        weekDays,
      ];
}

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.weekday = 1,
    this.dayTitle = '',
    this.routineName = '',
    this.isQuickWorkout = false,
    this.activeSessionId,
    this.startedAt,
    this.elapsedSeconds = 0,
    this.startedAtLabel = '',
    this.finishedSummaryLabel = '',
    this.earlierSessionsLabels = const [],
    this.showRestStrip = false,
    this.restRemainingSeconds = 0,
    this.expandedExerciseId,
    this.expandedDoneIds = const {},
    this.selectedCategory,
    this.exercises = const [],
    this.availableCategories = const [],
    this.availableExercises = const [],
    this.autoStartedNotice,
    this.showAllDonePrompt = false,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.streakCelebration,
  });

  final HomeStatus status;
  final int weekday;
  final String dayTitle;
  final String routineName;
  final bool isQuickWorkout;
  final String? activeSessionId;
  final DateTime? startedAt;
  final int elapsedSeconds;
  final String startedAtLabel;
  final String finishedSummaryLabel;
  final List<String> earlierSessionsLabels;
  final bool showRestStrip;
  final int restRemainingSeconds;
  final String? expandedExerciseId;
  final Set<String> expandedDoneIds;
  final String? selectedCategory;
  final List<HomeExerciseItem> exercises;
  final List<Category> availableCategories;
  final List<Exercise> availableExercises;
  final String? autoStartedNotice;
  final bool showAllDonePrompt;
  final int currentStreak;
  final int longestStreak;
  final StreakCelebrationData? streakCelebration;

  bool get isWorkoutRunning => status == HomeStatus.running;
  int get totalCount => exercises.length;
  int get doneCount => exercises.where((e) => e.isDone).length;
  int get totalSetsCount =>
      exercises.fold<int>(0, (sum, e) => sum + e.sets.length);
  int get completedSetsCount => exercises.fold<int>(
        0,
        (sum, e) => sum + e.sets.where((s) => s.isCompleted).length,
      );
  double get totalVolumeKg => exercises
      .where((e) => e.trackingType.usesWeight)
      .fold<double>(
        0,
        (sum, e) =>
            sum +
            e.sets
                .where((s) => s.isCompleted)
                .fold<double>(
                  0,
                  (sSum, s) => sSum + (s.reps ?? 0) * (s.weightKg ?? 0),
                ),
      );
  List<HomeExerciseItem> get reportedExercises => exercises
      .where((e) => e.isDone || e.sets.any((s) => s.isCompleted))
      .toList();
  double get progress => totalCount == 0 ? 0.0 : doneCount / totalCount;
  int get categoryCount =>
      exercises.map((e) => e.category).where((c) => c.isNotEmpty).toSet().length;
  int get estimatedMinutes {
    final totalSets = exercises.fold<int>(0, (sum, e) => sum + e.sets.length);
    return (totalSets * 3).clamp(10, 180);
  }

  List<HomeExerciseItem> get activeExercises =>
      exercises.where((e) => !e.isDone).toList();
  List<HomeExerciseItem> get doneExercises =>
      exercises.where((e) => e.isDone).toList();

  HomeState copyWith({
    HomeStatus? status,
    int? weekday,
    String? dayTitle,
    String? routineName,
    bool? isQuickWorkout,
    String? activeSessionId,
    bool clearActiveSession = false,
    DateTime? startedAt,
    bool clearStartedAt = false,
    int? elapsedSeconds,
    String? startedAtLabel,
    String? finishedSummaryLabel,
    List<String>? earlierSessionsLabels,
    bool? showRestStrip,
    int? restRemainingSeconds,
    String? expandedExerciseId,
    bool clearExpanded = false,
    Set<String>? expandedDoneIds,
    String? selectedCategory,
    bool clearSelectedCategory = false,
    List<HomeExerciseItem>? exercises,
    List<Category>? availableCategories,
    List<Exercise>? availableExercises,
    String? autoStartedNotice,
    bool clearAutoStartedNotice = false,
    bool? showAllDonePrompt,
    int? currentStreak,
    int? longestStreak,
    StreakCelebrationData? streakCelebration,
    bool clearStreakCelebration = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      weekday: weekday ?? this.weekday,
      dayTitle: dayTitle ?? this.dayTitle,
      routineName: routineName ?? this.routineName,
      isQuickWorkout: isQuickWorkout ?? this.isQuickWorkout,
      activeSessionId: clearActiveSession
          ? null
          : (activeSessionId ?? this.activeSessionId),
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      startedAtLabel: startedAtLabel ?? this.startedAtLabel,
      finishedSummaryLabel: finishedSummaryLabel ?? this.finishedSummaryLabel,
      earlierSessionsLabels:
          earlierSessionsLabels ?? this.earlierSessionsLabels,
      showRestStrip: showRestStrip ?? this.showRestStrip,
      restRemainingSeconds: restRemainingSeconds ?? this.restRemainingSeconds,
      expandedExerciseId: clearExpanded
          ? null
          : (expandedExerciseId ?? this.expandedExerciseId),
      expandedDoneIds: expandedDoneIds ?? this.expandedDoneIds,
      selectedCategory: clearSelectedCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      exercises: exercises ?? this.exercises,
      availableCategories: availableCategories ?? this.availableCategories,
      availableExercises: availableExercises ?? this.availableExercises,
      autoStartedNotice: clearAutoStartedNotice
          ? null
          : (autoStartedNotice ?? this.autoStartedNotice),
      showAllDonePrompt: showAllDonePrompt ?? this.showAllDonePrompt,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      streakCelebration: clearStreakCelebration
          ? null
          : (streakCelebration ?? this.streakCelebration),
    );
  }

  @override
  List<Object?> get props => [
        status,
        weekday,
        dayTitle,
        routineName,
        isQuickWorkout,
        activeSessionId,
        startedAt,
        elapsedSeconds,
        startedAtLabel,
        finishedSummaryLabel,
        earlierSessionsLabels,
        showRestStrip,
        restRemainingSeconds,
        expandedExerciseId,
        expandedDoneIds,
        selectedCategory,
        exercises,
        availableCategories,
        availableExercises,
        autoStartedNotice,
        showAllDonePrompt,
        currentStreak,
        longestStreak,
        streakCelebration,
      ];
}
