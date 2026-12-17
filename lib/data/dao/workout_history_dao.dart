import 'dart:convert';
import 'dart:math' as math;

import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/dao/workout_timeline_dao.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';

/// History, calendar, streak, and session detail queries for [WorkoutDao].
class WorkoutHistoryDao {
  WorkoutHistoryDao(this._appDatabase, this._timelineDao);

  final AppDatabase _appDatabase;
  final WorkoutTimelineDao _timelineDao;

  Future<List<SessionSummary>> getSessions(
    HistoryFilter filter, {
    int limit = 30,
    int offset = 0,
  }) async {
    final allMatching = await _queryFilteredSessions(filter);
    final end = math.min(offset + limit, allMatching.length);
    if (offset >= allMatching.length) return const [];
    final pageSessions = allMatching.sublist(offset, end);

    final prSetIds = await _timelineDao.computeAllPrSetIds();
    final summaries = <SessionSummary>[];
    for (final session in pageSessions) {
      summaries.add(await _buildSessionSummary(session, prSetIds));
    }
    return summaries;
  }

  Future<int> countSessions(HistoryFilter filter) async {
    final allMatching = await _queryFilteredSessions(filter);
    return allMatching.length;
  }

  Future<List<WorkoutSession>> _queryFilteredSessions(
    HistoryFilter filter,
  ) async {
    final db = await _appDatabase.database;
    final whereParts = <String>['ws.completed_at IS NOT NULL'];
    final args = <Object?>[];

    final now = DateTime.now();
    DateTime? start;
    DateTime? end;
    switch (filter.datePreset) {
      case HistoryDatePreset.last7Days:
        start = _dateOnly(now).subtract(const Duration(days: 6));
        end = _dateOnly(now).add(const Duration(days: 1));
      case HistoryDatePreset.thisMonth:
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 1);
      case HistoryDatePreset.custom:
        if (filter.fromDate != null) start = _dateOnly(filter.fromDate!);
        if (filter.toDate != null) {
          end = _dateOnly(filter.toDate!).add(const Duration(days: 1));
        }
      case null:
        break;
    }

    if (start != null) {
      whereParts.add('ws.started_at >= ?');
      args.add(start.millisecondsSinceEpoch);
    }
    if (end != null) {
      whereParts.add('ws.started_at < ?');
      args.add(end.millisecondsSinceEpoch);
    }

    final q = filter.searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      whereParts.add('''
        EXISTS (
          SELECT 1 FROM exercise_logs el
          JOIN exercises e ON e.id = el.exercise_id
          WHERE el.session_id = ws.id AND LOWER(e.name) LIKE ?
        )
      ''');
      args.add('%$q%');
    }

    if (filter.exerciseId != null) {
      whereParts.add('''
        EXISTS (
          SELECT 1 FROM exercise_logs el
          WHERE el.session_id = ws.id AND el.exercise_id = ?
        )
      ''');
      args.add(filter.exerciseId);
    }

    if (filter.categoryIds.isNotEmpty) {
      final placeholders = List.filled(
        filter.categoryIds.length,
        '?',
      ).join(', ');
      whereParts.add('''
        EXISTS (
          SELECT 1 FROM exercise_logs el
          JOIN exercises e ON e.id = el.exercise_id
          WHERE el.session_id = ws.id AND e.category_id IN ($placeholders)
        )
      ''');
      args.addAll(filter.categoryIds);
    }

    final rows = await db.rawQuery('''
      SELECT ws.*
      FROM workout_sessions ws
      WHERE ${whereParts.join(' AND ')}
      ORDER BY ws.started_at DESC
    ''', args);

    var sessions = rows.map(WorkoutSession.fromMap).toList();
    if (filter.timesOfDay.isNotEmpty) {
      sessions = sessions.where((s) {
        final hour = s.startedAt.hour;
        final bucket = hour < 12
            ? TimeOfDayFilter.morning
            : (hour < 17 ? TimeOfDayFilter.afternoon : TimeOfDayFilter.evening);
        return filter.timesOfDay.contains(bucket);
      }).toList();
    }
    return sessions;
  }

  Future<SessionSummary> _buildSessionSummary(
    WorkoutSession session,
    Set<String> prSetIds,
  ) async {
    final db = await _appDatabase.database;
    final exRows = await db.rawQuery(
      '''
      SELECT el.id AS exercise_log_id, el.exercise_id, el.notes AS ex_notes,
             e.name AS exercise_name, e.category_id, e.notes AS exercise_notes
      FROM exercise_logs el
      JOIN exercises e ON e.id = el.exercise_id
      WHERE el.session_id = ?
      ORDER BY el.sort_order ASC
    ''',
      [session.id],
    );

    var totalVolumeKg = 0.0;
    var cardioDurationSec = 0;
    var cardioDistanceKm = 0.0;
    String? cardioLabel;
    var prCount = 0;

    for (final exRow in exRows) {
      final exLogId = exRow['exercise_log_id']! as String;
      final type = Exercise.fromMap({
        'id': exRow['exercise_id']! as String,
        'name': exRow['exercise_name']! as String,
        'category_id': exRow['category_id']! as String,
        'notes': exRow['exercise_notes'],
        'is_custom': 0,
        'created_at': 0,
        'updated_at': 0,
      }).trackingType;
      final metaBySet = _timelineDao.parseSetMeta(exRow['ex_notes'] as String?);
      final setRows = await db.query(
        'set_logs',
        where: 'exercise_log_id = ?',
        whereArgs: [exLogId],
        orderBy: 'set_number ASC',
      );
      for (final sRow in setRows) {
        final rawSet = SetLog.fromMap(sRow);
        final s = rawSet.withExtraMeta(metaBySet[rawSet.setNumber]);
        if (s.isWarmup || s.isEmpty) continue;
        if (prSetIds.contains(s.id)) prCount++;
        if (type.usesWeight) {
          totalVolumeKg += s.weightKg * s.reps;
        } else if (type.isCardio || type == TrackingType.time) {
          cardioDurationSec += s.effectiveDurationSec;
          cardioDistanceKm += s.effectiveDistanceKm;
          cardioLabel ??= exRow['exercise_name'] as String?;
        }
      }
    }

    final duration = session.completedAt != null
        ? session.completedAt!.difference(session.startedAt)
        : Duration(seconds: session.durationSeconds);

    return SessionSummary(
      id: session.id,
      subtitle: session.routineDayId == null && session.name.trim().isEmpty
          ? 'Quick workout'
          : session.name,
      startedAt: session.startedAt,
      completedAt: session.completedAt ?? session.startedAt,
      duration: duration,
      exerciseCount: exRows.length,
      totalVolumeKg: totalVolumeKg,
      cardioDurationSec: cardioDurationSec,
      cardioDistanceKm: cardioDistanceKm,
      cardioLabel: cardioLabel,
      prCount: prCount,
      notes: session.notes,
    );
  }

  Future<Set<DateTime>> getSessionDates(DateTime month) async {
    final db = await _appDatabase.database;
    final start = DateTime(month.year, month.month, 1).millisecondsSinceEpoch;
    final end = DateTime(month.year, month.month + 1, 1).millisecondsSinceEpoch;
    final rows = await db.rawQuery(
      '''
      SELECT started_at FROM workout_sessions
      WHERE completed_at IS NOT NULL AND started_at >= ? AND started_at < ?
    ''',
      [start, end],
    );
    return rows.map((r) {
      final dt = DateTime.fromMillisecondsSinceEpoch(r['started_at']! as int);
      return _dateOnly(dt);
    }).toSet();
  }

  Future<List<SessionSummary>> getSessionsForDate(DateTime date) async {
    final dayStart = _dateOnly(date);
    final filter = HistoryFilter(
      datePreset: HistoryDatePreset.custom,
      fromDate: dayStart,
      toDate: dayStart,
    );
    return getSessions(filter, limit: 50);
  }

  Future<({Set<DateTime> workoutDates, Set<int> restWeekdays})>
  _loadStreakInputs() async {
    final db = await _appDatabase.database;
    final sessionRows = await db.rawQuery('''
      SELECT started_at FROM workout_sessions
      WHERE completed_at IS NOT NULL
      ORDER BY started_at ASC
    ''');
    final workoutDates = <DateTime>{
      for (final r in sessionRows)
        _dateOnly(DateTime.fromMillisecondsSinceEpoch(r['started_at']! as int)),
    };

    final restRows = await db.query(
      'routine_days',
      columns: ['day_of_week'],
      where: 'is_rest_day = 1',
    );
    final restWeekdays = {for (final r in restRows) r['day_of_week']! as int};

    return (workoutDates: workoutDates, restWeekdays: restWeekdays);
  }

  Future<StreakInfo> getStreak({DateTime? todayOverride}) async {
    final inputs = await _loadStreakInputs();
    final today = _dateOnly(todayOverride ?? DateTime.now());
    final validWorkoutDates = inputs.workoutDates
        .where((d) => !d.isAfter(today))
        .toSet();
    if (validWorkoutDates.isEmpty) {
      return const StreakInfo(currentStreak: 0, longestStreak: 0);
    }

    final restWeekdays = inputs.restWeekdays;
    final firstDate = validWorkoutDates.reduce((a, b) => a.isBefore(b) ? a : b);

    // Longest streak across history: consecutive days with workouts (rest days bridge).
    var longest = 0;
    var run = 0;
    var cursor = firstDate;
    while (!cursor.isAfter(today)) {
      if (validWorkoutDates.contains(cursor)) {
        run++;
        if (run > longest) longest = run;
      } else if (!restWeekdays.contains(cursor.weekday)) {
        run = 0;
      }
      cursor = _nextDay(cursor);
    }

    // Current streak walking backwards from today.
    var current = 0;
    var back = today;
    if (!validWorkoutDates.contains(back) &&
        !restWeekdays.contains(back.weekday)) {
      back = _prevDay(back);
    }
    while (!back.isBefore(firstDate)) {
      if (validWorkoutDates.contains(back)) {
        current++;
      } else if (!restWeekdays.contains(back.weekday)) {
        break;
      }
      back = _prevDay(back);
    }

    return StreakInfo(currentStreak: current, longestStreak: longest);
  }

  Future<List<StreakWeekDay>> getStreakWeekDays({
    DateTime? todayOverride,
  }) async {
    final inputs = await _loadStreakInputs();
    final today = _dateOnly(todayOverride ?? DateTime.now());
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    return [
      for (var i = 0; i < 7; i++)
        () {
          final day = DateTime(
            weekStart.year,
            weekStart.month,
            weekStart.day + i,
          );
          return StreakWeekDay(
            date: day,
            weekday: day.weekday,
            workedOut: inputs.workoutDates.contains(day),
            isRestDay: inputs.restWeekdays.contains(day.weekday),
            isToday: day == today,
            isFuture: day.isAfter(today),
          );
        }(),
    ];
  }

  Future<SessionDetail?> getSessionDetail(String sessionId) async {
    final db = await _appDatabase.database;
    final sessionRows = await db.query(
      'workout_sessions',
      where: 'id = ?',
      whereArgs: [sessionId],
      limit: 1,
    );
    if (sessionRows.isEmpty) return null;
    final session = WorkoutSession.fromMap(sessionRows.first);

    final prSetIds = await _timelineDao.computeAllPrSetIds();
    final exRows = await db.rawQuery(
      '''
      SELECT el.id AS exercise_log_id, el.exercise_id, el.sort_order, el.notes AS ex_notes,
             e.name AS exercise_name, e.category_id, e.notes AS exercise_notes
      FROM exercise_logs el
      JOIN exercises e ON e.id = el.exercise_id
      WHERE el.session_id = ?
      ORDER BY el.sort_order ASC
    ''',
      [sessionId],
    );

    final loggedExercises = <LoggedExercise>[];
    var totalVolumeKg = 0.0;
    var totalSets = 0;
    var totalCalories = 0;

    for (final exRow in exRows) {
      final exLogId = exRow['exercise_log_id']! as String;
      final type = Exercise.fromMap({
        'id': exRow['exercise_id']! as String,
        'name': exRow['exercise_name']! as String,
        'category_id': exRow['category_id']! as String,
        'notes': exRow['exercise_notes'],
        'is_custom': 0,
        'created_at': 0,
        'updated_at': 0,
      }).trackingType;
      final metaBySet = _timelineDao.parseSetMeta(exRow['ex_notes'] as String?);
      final setRows = await db.query(
        'set_logs',
        where: 'exercise_log_id = ?',
        whereArgs: [exLogId],
        orderBy: 'set_number ASC',
      );
      final sets = <LoggedSetDetail>[];
      for (final sRow in setRows) {
        final rawSet = SetLog.fromMap(sRow);
        final s = rawSet.withExtraMeta(metaBySet[rawSet.setNumber]);
        final isPr = !s.isWarmup && !s.isEmpty && prSetIds.contains(s.id);
        sets.add(LoggedSetDetail(setLog: s, isPr: isPr));
        if (!s.isWarmup && !s.isEmpty) {
          totalSets++;
          if (type.usesWeight) totalVolumeKg += s.weightKg * s.reps;
          if (s.caloriesKcal != null) totalCalories += s.caloriesKcal!;
        }
      }
      loggedExercises.add(
        LoggedExercise(
          exerciseLogId: exLogId,
          exerciseId: exRow['exercise_id']! as String,
          exerciseName: exRow['exercise_name']! as String,
          trackingType: type,
          sortOrder: exRow['sort_order']! as int,
          sets: sets,
        ),
      );
    }

    return SessionDetail(
      id: session.id,
      subtitle: session.routineDayId == null && session.name.trim().isEmpty
          ? 'Quick workout'
          : session.name,
      startedAt: session.startedAt,
      completedAt: session.completedAt ?? session.startedAt,
      exercises: loggedExercises,
      totalVolumeKg: totalVolumeKg,
      totalSets: totalSets,
      totalCalories: totalCalories,
      notes: session.notes,
    );
  }

  Future<void> saveSessionEdits({
    required String sessionId,
    required DateTime startedAt,
    required DateTime completedAt,
    required String? notes,
    required List<LoggedExercise> exercises,
    required Set<String> deletedSetIds,
  }) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      final durationSec = completedAt.difference(startedAt).inSeconds;
      await txn.update(
        'workout_sessions',
        {
          'started_at': startedAt.millisecondsSinceEpoch,
          'completed_at': completedAt.millisecondsSinceEpoch,
          'duration_seconds': durationSec < 0 ? 0 : durationSec,
          'notes': notes,
        },
        where: 'id = ?',
        whereArgs: [sessionId],
      );

      for (final id in deletedSetIds) {
        await txn.delete('set_logs', where: 'id = ?', whereArgs: [id]);
      }

      for (final ex in exercises) {
        final metaBySet = <String, dynamic>{};
        var setNum = 1;
        for (final detail in ex.sets) {
          final updated = detail.setLog.copyWith(setNumber: setNum);
          await txn.update(
            'set_logs',
            updated.toMap(),
            where: 'id = ?',
            whereArgs: [updated.id],
          );
          final extra = updated.toExtraMeta();
          if (extra.isNotEmpty) {
            metaBySet['$setNum'] = extra;
          }
          setNum++;
        }
        await txn.update(
          'exercise_logs',
          {'notes': metaBySet.isEmpty ? null : jsonEncode(metaBySet)},
          where: 'id = ?',
          whereArgs: [ex.exerciseLogId],
        );
      }
    });
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime _nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

  DateTime _prevDay(DateTime d) => DateTime(d.year, d.month, d.day - 1);
}
