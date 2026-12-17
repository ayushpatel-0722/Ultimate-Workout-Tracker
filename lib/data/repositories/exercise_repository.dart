import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/one_rm.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/dao/exercise_dao.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';

class ExerciseRepository {
  ExerciseRepository(this._dao, [this._workoutDao]);

  final ExerciseDao _dao;
  final WorkoutDao? _workoutDao;

  Future<List<Exercise>> getAllExercises() => _dao.getAll();

  Future<List<ExerciseListItem>> getAllItems({
    String? categoryId,
    String? query,
    bool includeArchived = false,
  }) => _dao.getAllItems(
    categoryId: categoryId,
    query: query,
    includeArchived: includeArchived,
  );

  Future<List<Exercise>> getExercisesByCategory(String categoryId) =>
      _dao.getByCategory(categoryId);

  Future<Exercise?> getExerciseById(String id) => _dao.getById(id);

  Future<void> createExercise(Exercise exercise) => _dao.insert(exercise);

  Future<int> updateExercise(Exercise exercise) => _dao.update(exercise);

  Future<void> archiveExercise(String id) => _dao.archive(id);

  Future<void> unarchiveExercise(String id) => _dao.unarchive(id);

  Future<bool> existsByName(
    String name,
    String categoryId, {
    String? excludeId,
  }) => _dao.existsByName(name, categoryId, excludeId: excludeId);

  Future<bool> hasHistory(String id) => _dao.hasHistory(id);

  Future<bool> isInAnyRoutine(String id) => _dao.isInAnyRoutine(id);

  Future<bool> deleteIfUnused(String id) => _dao.deleteIfUnused(id);

  Future<int> deleteExercise(String id) => _dao.delete(id);

  Future<ExerciseStats> getStats(Exercise exercise, WeightUnit unit) async {
    final workoutDao = _workoutDao;
    if (workoutDao == null) {
      return ExerciseStats.empty(
        secondLabel: exercise.trackingType.usesWeight ? 'Est. 1RM' : 'Longest',
      );
    }

    final rows = await workoutDao.getWorkingSetsForExercise(exercise.id);
    if (rows.isEmpty) {
      return ExerciseStats.empty(
        secondLabel: exercise.trackingType.usesWeight ? 'Est. 1RM' : 'Longest',
      );
    }

    double bestWeightKg = -1;
    int bestReps = -1;
    double best1RmKg = 0;
    DateTime? latestDate;

    for (final row in rows) {
      final weightKg = (row['weight_kg']! as num).toDouble();
      final reps = row['reps']! as int;
      final startedAt = DateTime.fromMillisecondsSinceEpoch(
        row['started_at']! as int,
      );
      if (latestDate == null || startedAt.isAfter(latestDate)) {
        latestDate = startedAt;
      }

      if (exercise.trackingType.usesWeight) {
        if (weightKg > bestWeightKg ||
            (weightKg == bestWeightKg && reps > bestReps)) {
          bestWeightKg = weightKg;
          bestReps = reps;
        }
        final epley = OneRmCalculator.estimateEpley(
          weightKg: weightKg,
          reps: reps,
        );
        if (epley > best1RmKg) best1RmKg = epley;
      } else {
        if (reps > bestReps) {
          bestReps = reps;
          bestWeightKg = weightKg;
        }
      }
    }

    final String bestSetLabel;
    final String secondLabel;
    final String secondValue;

    if (exercise.trackingType.usesWeight) {
      bestSetLabel =
          '${UnitConverter.formatWeight(bestWeightKg, unit)} × $bestReps';
      secondLabel = 'Est. 1RM';
      secondValue = best1RmKg > 0
          ? UnitConverter.formatWeight(best1RmKg, unit)
          : '—';
    } else if (exercise.trackingType == TrackingType.repsOnly) {
      bestSetLabel = '$bestReps reps';
      secondLabel = 'Best reps';
      secondValue = '$bestReps';
    } else if (exercise.trackingType.isCardio) {
      bestSetLabel = _formatSeconds(bestReps);
      secondLabel = 'Farthest';
      secondValue = '${bestWeightKg.toStringAsFixed(2)} km';
    } else {
      bestSetLabel = _formatSeconds(bestReps);
      secondLabel = 'Longest';
      secondValue = _formatSeconds(bestReps);
    }

    return ExerciseStats(
      bestSetValue: bestSetLabel,
      secondStatLabel: secondLabel,
      secondStatValue: secondValue,
      lastDoneValue: latestDate != null
          ? AppDateUtils.formatFullDate(latestDate)
          : '—',
      hasHistory: true,
    );
  }

  Future<List<ProgressPoint>> getProgress(
    Exercise exercise,
    ProgressMetric metric,
    ProgressRange range,
    WeightUnit unit,
  ) async {
    final workoutDao = _workoutDao;
    if (workoutDao == null) return const [];

    final rows = await workoutDao.getWorkingSetsForExercise(exercise.id);
    if (rows.isEmpty) return const [];

    final cutoff = range.days != null
        ? DateTime.now().subtract(Duration(days: range.days!))
        : null;

    final bySession = <String, List<Map<String, Object?>>>{};
    for (final row in rows) {
      final startedAt = DateTime.fromMillisecondsSinceEpoch(
        row['started_at']! as int,
      );
      if (cutoff != null && startedAt.isBefore(cutoff)) continue;
      final sessionId = row['session_id']! as String;
      bySession.putIfAbsent(sessionId, () => []).add(row);
    }

    final points = <ProgressPoint>[];
    var runningMax = -1.0;

    for (final sessionRows in bySession.values) {
      final date = DateTime.fromMillisecondsSinceEpoch(
        sessionRows.first['started_at']! as int,
      );
      var value = 0.0;
      var bestWeightKg = 0.0;
      var bestReps = 0;

      for (final r in sessionRows) {
        final w = (r['weight_kg']! as num).toDouble();
        final reps = r['reps']! as int;
        switch (metric) {
          case ProgressMetric.maxWeight:
            if (w > bestWeightKg || (w == bestWeightKg && reps > bestReps)) {
              bestWeightKg = w;
              bestReps = reps;
            }
            value = UnitConverter.toDisplay(bestWeightKg, unit);
          case ProgressMetric.est1Rm:
            final rm = OneRmCalculator.estimateEpley(weightKg: w, reps: reps);
            final displayRm = UnitConverter.toDisplay(rm, unit);
            if (displayRm > value) {
              value = displayRm;
              bestWeightKg = w;
              bestReps = reps;
            }
          case ProgressMetric.volume:
            value += UnitConverter.toDisplay(w, unit) * reps;
          case ProgressMetric.duration:
            if (reps > value) value = reps.toDouble();
          case ProgressMetric.distance:
            if (w > value) value = w;
        }
      }

      final isPr = value > runningMax && value > 0;
      if (isPr) runningMax = value;

      final shortDate = AppDateUtils.formatFullDate(date);
      final tooltip = switch (metric) {
        ProgressMetric.maxWeight =>
          '$shortDate · ${UnitConverter.formatWeight(bestWeightKg, unit)} × $bestReps',
        ProgressMetric.est1Rm =>
          '$shortDate · ${value.toStringAsFixed(1)} ${unit == WeightUnit.kg ? 'kg' : 'lb'}',
        ProgressMetric.volume =>
          '$shortDate · ${value.toStringAsFixed(0)} ${unit == WeightUnit.kg ? 'kg' : 'lb'}',
        ProgressMetric.duration =>
          '$shortDate · ${_formatSeconds(value.toInt())}',
        ProgressMetric.distance =>
          '$shortDate · ${value.toStringAsFixed(2)} km',
      };

      points.add(
        ProgressPoint(
          date: date,
          value: value,
          tooltipLabel: tooltip,
          isPr: isPr,
        ),
      );
    }

    return points;
  }

  Future<List<ExerciseSessionSummary>> getRecentSessions(
    Exercise exercise,
    WeightUnit unit, {
    int limit = 10,
  }) async {
    final workoutDao = _workoutDao;
    if (workoutDao == null) return const [];

    final rows = await workoutDao.getWorkingSetsForExercise(exercise.id);
    if (rows.isEmpty) return const [];

    final bySession = <String, List<Map<String, Object?>>>{};
    for (final row in rows) {
      final sessionId = row['session_id']! as String;
      bySession.putIfAbsent(sessionId, () => []).add(row);
    }

    final summaries = <ExerciseSessionSummary>[];
    var bestWeightSoFar = -1.0;
    var bestScoreSoFar = -1.0;
    final bestRepsAtWeight = <double, int>{};

    for (final entry in bySession.entries) {
      final sessionRows = entry.value;
      final date = DateTime.fromMillisecondsSinceEpoch(
        sessionRows.first['started_at']! as int,
      );
      final setsCount = sessionRows.length;

      var bestWeightKg = 0.0;
      var bestReps = 0;
      var bestScore = -1.0;
      var allEqual = true;
      final firstWeight = (sessionRows.first['weight_kg']! as num).toDouble();
      final firstReps = sessionRows.first['reps']! as int;

      for (final r in sessionRows) {
        final w = (r['weight_kg']! as num).toDouble();
        final reps = r['reps']! as int;
        if (w != firstWeight || reps != firstReps) {
          allEqual = false;
        }
        if (exercise.trackingType.usesWeight) {
          if (w > bestWeightKg || (w == bestWeightKg && reps > bestReps)) {
            bestWeightKg = w;
            bestReps = reps;
          }
          final s = reps == 1 ? w : w * (1 + reps / 30.0);
          if (s > bestScore) bestScore = s;
        } else {
          if (reps > bestReps) {
            bestReps = reps;
            bestWeightKg = w;
          }
        }
      }

      var isPr = false;
      if (exercise.trackingType.usesWeight) {
        final weightPr = bestWeightKg > bestWeightSoFar ||
            (bestWeightKg == bestWeightSoFar &&
                bestReps > (bestRepsAtWeight[bestWeightKg] ?? 0));
        final scorePr = bestScore > bestScoreSoFar + 1e-9;
        isPr = (weightPr || scorePr) && (bestWeightKg > 0 && bestReps > 0);
        if (bestWeightKg > bestWeightSoFar) bestWeightSoFar = bestWeightKg;
        if (bestScore > bestScoreSoFar) bestScoreSoFar = bestScore;
        for (final r in sessionRows) {
          final w = (r['weight_kg']! as num).toDouble();
          final reps = r['reps']! as int;
          if (reps > (bestRepsAtWeight[w] ?? 0)) bestRepsAtWeight[w] = reps;
        }
      } else {
        isPr = bestReps > bestScoreSoFar && bestReps > 0;
        if (bestReps > bestScoreSoFar) bestScoreSoFar = bestReps.toDouble();
      }

      final String summary;
      if (exercise.trackingType.usesWeight) {
        final weightText = UnitConverter.formatWeight(bestWeightKg, unit);
        summary = allEqual
            ? '${AppDateUtils.formatFullDate(date)} · $setsCount × $bestReps @ $weightText'
            : '${AppDateUtils.formatFullDate(date)} · $setsCount sets · best $bestReps × $weightText';
      } else if (exercise.trackingType == TrackingType.repsOnly) {
        summary = allEqual
            ? '${AppDateUtils.formatFullDate(date)} · $setsCount × $bestReps reps'
            : '${AppDateUtils.formatFullDate(date)} · $setsCount sets · best $bestReps reps';
      } else {
        summary =
            '${AppDateUtils.formatFullDate(date)} · ${_formatSeconds(bestReps)}';
      }

      summaries.add(
        ExerciseSessionSummary(
          sessionId: entry.key,
          date: date,
          summary: summary,
          isPr: isPr,
        ),
      );
    }

    return summaries.reversed.take(limit).toList();
  }

  String _formatSeconds(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
