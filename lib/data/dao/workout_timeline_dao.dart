import 'dart:convert';

import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/one_rm.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';

/// Timeline and PR calculation queries for [WorkoutDao].
class WorkoutTimelineDao {
  WorkoutTimelineDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<({List<TimelinePoint> points, Set<TimelineMetric> availableMetrics})>
  getExerciseTimeline(
    Exercise exercise,
    TimelineMetric metric,
    ProgressRange range, {
    WeightUnit unit = WeightUnit.kg,
  }) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        sl.*,
        el.notes AS log_notes,
        ws.id AS session_id,
        ws.started_at
      FROM set_logs sl
      INNER JOIN exercise_logs el ON el.id = sl.exercise_log_id
      INNER JOIN workout_sessions ws ON ws.id = el.session_id
      WHERE el.exercise_id = ?
        AND ws.completed_at IS NOT NULL
        AND sl.is_warmup = 0
      ORDER BY ws.started_at ASC, sl.set_number ASC
      ''',
      [exercise.id],
    );

    final available = <TimelineMetric>{};
    if (exercise.trackingType.usesWeight) {
      available.addAll([
        TimelineMetric.maxWeight,
        TimelineMetric.est1Rm,
        TimelineMetric.volume,
      ]);
    } else if (exercise.trackingType == TrackingType.repsOnly) {
      available.addAll([TimelineMetric.maxReps, TimelineMetric.totalReps]);
    } else if (exercise.trackingType == TrackingType.setsTime) {
      available.addAll([TimelineMetric.longestSet, TimelineMetric.totalTime]);
    } else if (exercise.trackingType == TrackingType.time) {
      available.add(TimelineMetric.duration);
    } else if (exercise.trackingType == TrackingType.distanceTime) {
      available.addAll([TimelineMetric.duration, TimelineMetric.distance]);
    } else {
      available.add(TimelineMetric.duration);
    }

    final cutoff = range.days != null
        ? DateTime.now().subtract(Duration(days: range.days!))
        : null;

    final bySession = <String, List<({DateTime date, SetLog set})>>{};
    for (final row in rows) {
      final date = DateTime.fromMillisecondsSinceEpoch(
        row['started_at']! as int,
      );
      final extra = parseSetMeta(row['log_notes'] as String?);
      final s = SetLog.fromMap(row)
          .withExtraMeta(extra[row['set_number'] as int]);
      if (s.isEmpty) continue;

      if (s.effectiveDistanceKm > 0 && exercise.trackingType.isCardio) {
        available.add(TimelineMetric.distance);
      }
      if ((s.speedKmh ?? 0) > 0) available.add(TimelineMetric.speed);
      if ((s.caloriesKcal ?? 0) > 0) available.add(TimelineMetric.calories);
      if ((s.level ?? 0) > 0) available.add(TimelineMetric.level);
      if ((s.floors ?? 0) > 0) available.add(TimelineMetric.floors);

      if (cutoff != null && date.isBefore(cutoff)) continue;
      final sessionId = row['session_id']! as String;
      bySession.putIfAbsent(sessionId, () => []).add((date: date, set: s));
    }

    final points = <TimelinePoint>[];
    var runningBest = -1.0;

    for (final entries in bySession.values) {
      final date = entries.first.date;
      var value = 0.0;

      for (final e in entries) {
        final s = e.set;
        switch (metric) {
          case TimelineMetric.maxWeight:
            final w = UnitConverter.toDisplay(s.weightKg, unit);
            if (w > value) value = w;
          case TimelineMetric.est1Rm:
            final rm = UnitConverter.toDisplay(
              OneRmCalculator.estimateEpley(weightKg: s.weightKg, reps: s.reps),
              unit,
            );
            if (rm > value) value = rm;
          case TimelineMetric.volume:
            value += UnitConverter.toDisplay(s.weightKg, unit) * s.reps;
          case TimelineMetric.maxReps:
            if (s.reps > value) value = s.reps.toDouble();
          case TimelineMetric.totalReps:
            value += s.reps;
          case TimelineMetric.longestSet:
            if (s.effectiveDurationSec > value) {
              value = s.effectiveDurationSec.toDouble();
            }
          case TimelineMetric.totalTime:
          case TimelineMetric.duration:
            value += s.effectiveDurationSec;
          case TimelineMetric.distance:
            value += s.effectiveDistanceKm;
          case TimelineMetric.speed:
            if ((s.speedKmh ?? 0) > value) value = s.speedKmh!;
          case TimelineMetric.calories:
            value += (s.caloriesKcal ?? 0);
          case TimelineMetric.level:
            if ((s.level ?? 0) > value) value = s.level!.toDouble();
          case TimelineMetric.floors:
            value += (s.floors ?? 0);
        }
      }

      final isPr = value > runningBest && value > 0;
      if (isPr) runningBest = value;

      final dateStr = AppDateUtils.formatFullDate(date);
      final unitSuffix = unit == WeightUnit.kg ? 'kg' : 'lb';
      final tooltip = switch (metric) {
        TimelineMetric.maxWeight ||
        TimelineMetric.est1Rm ||
        TimelineMetric.volume =>
          '$dateStr · ${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)} $unitSuffix',
        TimelineMetric.maxReps ||
        TimelineMetric.totalReps => '$dateStr · ${value.toInt()} reps',
        TimelineMetric.longestSet ||
        TimelineMetric.totalTime ||
        TimelineMetric.duration =>
          '$dateStr · ${DurationFormat.formatTimerSeconds(value.toInt())}',
        TimelineMetric.distance => '$dateStr · ${value.toStringAsFixed(2)} km',
        TimelineMetric.speed => '$dateStr · ${value.toStringAsFixed(1)} km/h',
        TimelineMetric.calories => '$dateStr · ${value.toInt()} kcal',
        TimelineMetric.level => '$dateStr · Level ${value.toInt()}',
        TimelineMetric.floors => '$dateStr · ${value.toInt()} floors',
      };

      points.add(
        TimelinePoint(
          date: date,
          value: value,
          tooltipLabel: tooltip,
          isPr: isPr,
        ),
      );
    }

    return (points: points, availableMetrics: available);
  }

  Future<List<TimelineSession>> getExerciseSessions(
    Exercise exercise, {
    WeightUnit unit = WeightUnit.kg,
  }) async {
    final db = await _appDatabase.database;
    final prSetIds = await computeAllPrSetIds(exerciseIdFilter: exercise.id);

    final rows = await db.rawQuery(
      '''
      SELECT
        sl.*,
        el.notes AS log_notes,
        ws.id AS session_id,
        ws.started_at
      FROM set_logs sl
      INNER JOIN exercise_logs el ON el.id = sl.exercise_log_id
      INNER JOIN workout_sessions ws ON ws.id = el.session_id
      WHERE el.exercise_id = ?
        AND ws.completed_at IS NOT NULL
      ORDER BY ws.started_at ASC, sl.set_number ASC
      ''',
      [exercise.id],
    );

    final bySession = <String, ({DateTime date, List<SetLog> sets})>{};
    for (final row in rows) {
      final sessionId = row['session_id']! as String;
      final date = DateTime.fromMillisecondsSinceEpoch(
        row['started_at']! as int,
      );
      final extra = parseSetMeta(row['log_notes'] as String?);
      final s = SetLog.fromMap(row)
          .withExtraMeta(extra[row['set_number'] as int]);
      bySession
          .putIfAbsent(sessionId, () => (date: date, sets: []))
          .sets
          .add(s);
    }

    final result = <TimelineSession>[];
    for (final entry in bySession.entries) {
      final date = entry.value.date;
      final sets = entry.value.sets;
      final formatted = formatLoggedExercise(
        exercise.trackingType,
        sets,
        unit: unit,
      );
      final dateLabel = AppDateUtils.formatFullDate(date);
      final hasPr = sets.any((s) => !s.isWarmup && prSetIds.contains(s.id));

      String? topLabel;
      if (hasPr && exercise.trackingType.usesWeight) {
        final topW = sets
            .where((s) => !s.isWarmup && !s.isEmpty)
            .map((s) => s.weightKg)
            .fold<double>(0, (a, b) => a > b ? a : b);
        if (topW > 0) {
          topLabel = 'top ${UnitConverter.formatWeight(topW, unit)}';
        }
      }

      result.add(
        TimelineSession(
          sessionId: entry.key,
          date: date,
          summary: '$dateLabel · $formatted',
          topValueLabel: topLabel,
          isPr: hasPr,
        ),
      );
    }

    return result.reversed.toList();
  }

  /// Autocomplete for FilterSheet (max 5 rows, includes archived exercises
  /// that have history).
  Future<List<({String id, String name, String categoryName})>>
  searchExerciseNames(String query) async {
    final db = await _appDatabase.database;
    final q = query.trim().toLowerCase();
    final rows = await db.rawQuery(
      '''
      SELECT DISTINCT e.id, e.name, c.name AS category_name
      FROM exercises e
      INNER JOIN categories c ON c.id = e.category_id
      INNER JOIN exercise_logs el ON el.exercise_id = e.id
      INNER JOIN workout_sessions ws ON ws.id = el.session_id AND ws.completed_at IS NOT NULL
      ${q.isEmpty ? '' : 'WHERE LOWER(e.name) LIKE ?'}
      ORDER BY LOWER(e.name) ASC
      LIMIT 5
      ''',
      [if (q.isNotEmpty) '%$q%'],
    );
    return [
      for (final r in rows)
        (
          id: r['id']! as String,
          name: r['name']! as String,
          categoryName: r['category_name']! as String,
        ),
    ];
  }

  double _combinedPrScore(double weightKg, int reps) {
    if (weightKg <= 0 || reps <= 0) return 0;
    if (reps == 1) return weightKg;
    return weightKg * (1 + reps / 30.0);
  }

  /// Computes PR set IDs on read in chronological session order.
  ///
  /// Within each exercise of a workout session, sets are compared by weight and
  /// reps first so weaker sets in the same exercise never receive a trophy.
  /// Across sessions, a set is a PR when it beats all prior sessions' best
  /// weight, best reps at the top weight, combined weight+reps score, or
  /// longest duration / farthest distance.
  Future<Set<String>> computeAllPrSetIds({String? exerciseIdFilter}) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT
        sl.*,
        el.session_id,
        el.exercise_id,
        el.notes AS log_notes,
        e.name AS exercise_name,
        e.category_id,
        e.notes AS ex_notes,
        e.is_custom,
        e.created_at,
        e.updated_at
      FROM set_logs sl
      INNER JOIN exercise_logs el ON el.id = sl.exercise_log_id
      INNER JOIN workout_sessions ws ON ws.id = el.session_id
      INNER JOIN exercises e ON e.id = el.exercise_id
      WHERE ws.completed_at IS NOT NULL
        AND sl.is_warmup = 0
        ${exerciseIdFilter != null ? 'AND el.exercise_id = ?' : ''}
      ORDER BY ws.started_at ASC, el.sort_order ASC, sl.set_number ASC
      ''',
      [if (exerciseIdFilter != null) exerciseIdFilter],
    );

    final prIds = <String>{};
    final bestWeightByEx = <String, double>{};
    final bestRepsAtWeightByEx = <String, Map<double, int>>{};
    final bestScoreByEx = <String, double>{};
    final bestRepsOnlyByEx = <String, int>{};
    final bestDurationByEx = <String, int>{};
    final bestDistanceByEx = <String, double>{};

    // Preserve chronological order grouped by (session_id, exercise_id).
    final groups = <String, ({Exercise ex, List<SetLog> sets})>{};
    for (final row in rows) {
      final exId = row['exercise_id']! as String;
      final sessionId = row['session_id']! as String;
      final ex = Exercise.fromMap({
        'id': exId,
        'name': row['exercise_name']!,
        'category_id': row['category_id']!,
        'notes': row['ex_notes'],
        'is_custom': row['is_custom']!,
        'created_at': row['created_at']!,
        'updated_at': row['updated_at']!,
      });
      final extra = parseSetMeta(row['log_notes'] as String?);
      final s = SetLog.fromMap(row)
          .withExtraMeta(extra[row['set_number'] as int]);
      if (s.isEmpty) continue;

      final key = '$sessionId|$exId';
      groups.putIfAbsent(key, () => (ex: ex, sets: <SetLog>[])).sets.add(s);
    }

    for (final group in groups.values) {
      final ex = group.ex;
      final exId = ex.id;
      final sets = group.sets;
      if (sets.isEmpty) continue;

      if (ex.trackingType.usesWeight) {
        final prevBestWeight = bestWeightByEx[exId] ?? 0.0;
        final prevBestScore = bestScoreByEx[exId] ?? 0.0;
        final repsMap = bestRepsAtWeightByEx.putIfAbsent(exId, () => {});

        // Compare all sets in this exercise within the session first.
        SetLog? bestWeightSet;
        SetLog? bestScoreSet;
        var bestSessionScore = -1.0;

        for (final s in sets) {
          if (s.weightKg <= 0) continue;
          if (bestWeightSet == null ||
              s.weightKg > bestWeightSet.weightKg ||
              (s.weightKg == bestWeightSet.weightKg &&
                  s.reps > bestWeightSet.reps)) {
            bestWeightSet = s;
          }
          final score = _combinedPrScore(s.weightKg, s.reps);
          if (bestScoreSet == null ||
              score > bestSessionScore + 1e-9 ||
              ((score - bestSessionScore).abs() <= 1e-9 &&
                  (s.weightKg > bestScoreSet.weightKg ||
                      (s.weightKg == bestScoreSet.weightKg &&
                          s.reps > bestScoreSet.reps)))) {
            bestScoreSet = s;
            bestSessionScore = score;
          }
        }

        if (bestWeightSet != null) {
          final isHeaviestWeight = bestWeightSet.weightKg > prevBestWeight;
          final isMoreRepsAtTopWeight =
              bestWeightSet.weightKg == prevBestWeight &&
                  bestWeightSet.reps > (repsMap[bestWeightSet.weightKg] ?? 0);
          if (isHeaviestWeight || isMoreRepsAtTopWeight) {
            prIds.add(bestWeightSet.id);
          }
        }

        if (bestScoreSet != null && bestSessionScore > prevBestScore + 1e-9) {
          prIds.add(bestScoreSet.id);
        }

        // Update all-time records after evaluating the full exercise group.
        if (bestWeightSet != null && bestWeightSet.weightKg > prevBestWeight) {
          bestWeightByEx[exId] = bestWeightSet.weightKg;
        }
        if (bestScoreSet != null && bestSessionScore > prevBestScore) {
          bestScoreByEx[exId] = bestSessionScore;
        }
        for (final s in sets) {
          final prevAtW = repsMap[s.weightKg] ?? 0;
          if (s.reps > prevAtW) repsMap[s.weightKg] = s.reps;
        }
      } else if (ex.trackingType == TrackingType.repsOnly) {
        SetLog? bestRepsSet;
        for (final s in sets) {
          if (s.reps > 0 &&
              (bestRepsSet == null || s.reps > bestRepsSet.reps)) {
            bestRepsSet = s;
          }
        }
        final prevBest = bestRepsOnlyByEx[exId] ?? 0;
        if (bestRepsSet != null && bestRepsSet.reps > prevBest) {
          bestRepsOnlyByEx[exId] = bestRepsSet.reps;
          prIds.add(bestRepsSet.id);
        }
      } else {
        SetLog? bestDurSet;
        SetLog? bestDistSet;
        for (final s in sets) {
          if (s.effectiveDurationSec > 0 &&
              (bestDurSet == null ||
                  s.effectiveDurationSec > bestDurSet.effectiveDurationSec)) {
            bestDurSet = s;
          }
          if (s.effectiveDistanceKm > 0 &&
              (bestDistSet == null ||
                  s.effectiveDistanceKm > bestDistSet.effectiveDistanceKm)) {
            bestDistSet = s;
          }
        }
        final prevDur = bestDurationByEx[exId] ?? 0;
        if (bestDurSet != null && bestDurSet.effectiveDurationSec > prevDur) {
          bestDurationByEx[exId] = bestDurSet.effectiveDurationSec;
          prIds.add(bestDurSet.id);
        }
        final prevDist = bestDistanceByEx[exId] ?? 0.0;
        if (bestDistSet != null && bestDistSet.effectiveDistanceKm > prevDist) {
          bestDistanceByEx[exId] = bestDistSet.effectiveDistanceKm;
          prIds.add(bestDistSet.id);
        }
      }
    }

    return prIds;
  }

  Map<int, Map<String, dynamic>> parseSetMeta(String? raw) {
    if (raw == null || !raw.trim().startsWith('{')) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          if (int.tryParse(entry.key) != null && entry.value is Map)
            int.parse(entry.key): Map<String, dynamic>.from(entry.value as Map),
      };
    } catch (_) {
      return const {};
    }
  }
}
