import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ultimateworkouttracker/core/database/app_database.dart';
import 'package:ultimateworkouttracker/data/dao/workout_dao.dart';
import 'package:ultimateworkouttracker/data/models/exercise_log.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/models/workout_session.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase appDatabase;
  late WorkoutDao workoutDao;

  setUp(() async {
    appDatabase = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    await appDatabase.database;
    workoutDao = WorkoutDao(appDatabase);
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test('getSessions returns only finished sessions, excludes warmups from volume, and filters accurately', () async {
    final mon = DateTime(2026, 12, 14, 8, 30); // morning
    final tue = DateTime(2026, 12, 15, 18, 30); // evening

    // Running session (should NOT appear)
    await workoutDao.insertSession(
      WorkoutSession(id: 'running', name: 'Live', startedAt: tue),
    );

    // Finished Chest session (morning)
    await workoutDao.insertSession(
      WorkoutSession(
        id: 's_chest',
        name: 'Chest Day',
        startedAt: mon,
        completedAt: mon.add(const Duration(minutes: 60)),
      ),
    );
    await workoutDao.insertExerciseLog(
      const ExerciseLog(
        id: 'el_bench',
        sessionId: 's_chest',
        exerciseId: 'ex_bench_press',
        sortOrder: 0,
      ),
    );
    await workoutDao.insertSetLog(
      const SetLog(
        id: 'set_w',
        exerciseLogId: 'el_bench',
        setNumber: 1,
        weightKg: 40,
        reps: 10,
        isWarmup: true,
      ),
    );
    await workoutDao.insertSetLog(
      const SetLog(
        id: 'set_1',
        exerciseLogId: 'el_bench',
        setNumber: 2,
        weightKg: 80,
        reps: 5,
      ),
    );
    await workoutDao.insertSetLog(
      const SetLog(
        id: 'set_empty',
        exerciseLogId: 'el_bench',
        setNumber: 3,
        weightKg: 0,
        reps: 0,
      ),
    );

    // Finished Back session (evening)
    await workoutDao.insertSession(
      WorkoutSession(
        id: 's_back',
        name: 'Back Day',
        startedAt: tue,
        completedAt: tue.add(const Duration(minutes: 75)),
      ),
    );
    await workoutDao.insertExerciseLog(
      const ExerciseLog(
        id: 'el_dl',
        sessionId: 's_back',
        exerciseId: 'ex_deadlift',
        sortOrder: 0,
      ),
    );
    await workoutDao.insertSetLog(
      const SetLog(
        id: 'set_dl1',
        exerciseLogId: 'el_dl',
        setNumber: 1,
        weightKg: 100,
        reps: 5,
      ),
    );

    final all = await workoutDao.getSessions(const HistoryFilter());
    expect(all.length, 2);
    expect(all.first.id, 's_back'); // newest first

    final chestOnly = await workoutDao.getSessions(
      const HistoryFilter(
        categoryIds: {'cat_chest'},
        timesOfDay: {TimeOfDayFilter.morning},
      ),
    );
    expect(chestOnly.length, 1);
    expect(chestOnly.first.id, 's_chest');
    expect(chestOnly.first.totalVolumeKg, 400); // 80 * 5, warmup excluded
  });

  test('PR detection detects weight, reps-at-weight, 1RM PRs and recomputes after edit', () async {
    final day1 = DateTime(2026, 12, 10, 18, 0);
    final day2 = DateTime(2026, 12, 12, 18, 0);

    await workoutDao.insertSession(
      WorkoutSession(
        id: 's1',
        name: 'Day 1',
        startedAt: day1,
        completedAt: day1.add(const Duration(minutes: 45)),
      ),
    );
    await workoutDao.insertExerciseLog(
      const ExerciseLog(
        id: 'el1',
        sessionId: 's1',
        exerciseId: 'ex_deadlift',
        sortOrder: 0,
      ),
    );
    await workoutDao.insertSetLog(
      const SetLog(
        id: 'set1',
        exerciseLogId: 'el1',
        setNumber: 1,
        weightKg: 100,
        reps: 5,
      ),
    );

    await workoutDao.insertSession(
      WorkoutSession(
        id: 's2',
        name: 'Day 2',
        startedAt: day2,
        completedAt: day2.add(const Duration(minutes: 45)),
      ),
    );
    await workoutDao.insertExerciseLog(
      const ExerciseLog(
        id: 'el2',
        sessionId: 's2',
        exerciseId: 'ex_deadlift',
        sortOrder: 0,
      ),
    );
    await workoutDao.insertSetLog(
      const SetLog(
        id: 'set2',
        exerciseLogId: 'el2',
        setNumber: 1,
        weightKg: 100,
        reps: 6, // reps-at-weight + 1RM PR
      ),
    );

    final d2Before = await workoutDao.getSessionDetail('s2');
    expect(d2Before!.exercises.first.sets.first.isPr, isTrue);

    // Edit day 2 down to 100 x 4 -> no longer a PR
    await workoutDao.saveSessionEdits(
      sessionId: 's2',
      startedAt: day2,
      completedAt: day2.add(const Duration(minutes: 45)),
      notes: null,
      exercises: [d2Before.exercises.first].map((e) {
        return LoggedExercise(
          exerciseLogId: e.exerciseLogId,
          exerciseId: e.exerciseId,
          exerciseName: e.exerciseName,
          trackingType: e.trackingType,
          sortOrder: e.sortOrder,
          sets: [
            LoggedSetDetail(setLog: e.sets.first.setLog.copyWith(reps: 4)),
          ],
        );
      }).toList(),
      deletedSetIds: const {},
    );

    final d2After = await workoutDao.getSessionDetail('s2');
    expect(d2After!.exercises.first.sets.first.isPr, isFalse);
  });

  test('getStreak handles rest days without breaking streak and deleteSession cascades', () async {
    // Saturday (6) workout, Sunday (7) is seeded rest day, Monday (1) workout
    final sat = DateTime(2026, 12, 12, 10, 0);
    final mon = DateTime(2026, 12, 14, 10, 0);

    await workoutDao.insertSession(
      WorkoutSession(
        id: 's_sat',
        name: 'Sat',
        startedAt: sat,
        completedAt: sat.add(const Duration(minutes: 30)),
      ),
    );
    await workoutDao.insertSession(
      WorkoutSession(
        id: 's_mon',
        name: 'Mon',
        startedAt: mon,
        completedAt: mon.add(const Duration(minutes: 30)),
      ),
    );

    final streak = await workoutDao.getStreak(todayOverride: mon);
    expect(streak.currentStreak, 2);
    expect(streak.longestStreak, 2);

    await workoutDao.deleteSession('s_mon');
    expect(await workoutDao.getSessionById('s_mon'), isNull);
  });

  test('PR comparison highlights only best weight+reps set per exercise session', () async {
    final day1 = DateTime(2026, 12, 23, 12, 12);
    final day2 = DateTime(2026, 12, 24, 12, 12);

    await workoutDao.insertSession(
      WorkoutSession(
        id: 's_a',
        name: 'Day A',
        startedAt: day1,
        completedAt: day1.add(const Duration(minutes: 60)),
      ),
    );
    await workoutDao.insertExerciseLog(
      const ExerciseLog(
        id: 'el_a',
        sessionId: 's_a',
        exerciseId: 'ex_deadlift',
        sortOrder: 0,
      ),
    );
    await workoutDao.insertSetLog(
      const SetLog(id: 'sa1', exerciseLogId: 'el_a', setNumber: 1, weightKg: 40, reps: 15),
    );
    await workoutDao.insertSetLog(
      const SetLog(id: 'sa2', exerciseLogId: 'el_a', setNumber: 2, weightKg: 40, reps: 15),
    );
    await workoutDao.insertSetLog(
      const SetLog(id: 'sa3', exerciseLogId: 'el_a', setNumber: 3, weightKg: 40, reps: 12),
    );

    await workoutDao.insertSession(
      WorkoutSession(
        id: 's_b',
        name: 'Day B',
        startedAt: day2,
        completedAt: day2.add(const Duration(minutes: 60)),
      ),
    );
    await workoutDao.insertExerciseLog(
      const ExerciseLog(
        id: 'el_b',
        sessionId: 's_b',
        exerciseId: 'ex_deadlift',
        sortOrder: 0,
      ),
    );
    await workoutDao.insertSetLog(
      const SetLog(id: 'sb1', exerciseLogId: 'el_b', setNumber: 1, weightKg: 45, reps: 12),
    );
    await workoutDao.insertSetLog(
      const SetLog(id: 'sb2', exerciseLogId: 'el_b', setNumber: 2, weightKg: 45, reps: 12),
    );
    await workoutDao.insertSetLog(
      const SetLog(id: 'sb3', exerciseLogId: 'el_b', setNumber: 3, weightKg: 50, reps: 10),
    );

    final detA = await workoutDao.getSessionDetail('s_a');
    final setsA = detA!.exercises.first.sets;
    expect(setsA[0].isPr, isTrue);
    expect(setsA[1].isPr, isFalse);
    expect(setsA[2].isPr, isFalse);

    final detB = await workoutDao.getSessionDetail('s_b');
    final setsB = detB!.exercises.first.sets;
    expect(setsB[0].isPr, isFalse);
    expect(setsB[1].isPr, isFalse);
    expect(setsB[2].isPr, isTrue);
  });

  test('getStreak counts multi-session dates once, handles rest days and getStreakWeekDays', () async {
    // Wed (3), Thu (4), Fri (5) with 2 sessions on Fri; Sun (7) is seeded rest day.
    final wed = DateTime(2026, 12, 23, 18, 0);
    final thu = DateTime(2026, 12, 24, 17, 0);
    final friMorning = DateTime(2026, 12, 25, 8, 30);
    final friEvening = DateTime(2026, 12, 25, 19, 0);

    for (final entry in [
      ('s_wed', wed),
      ('s_thu', thu),
      ('s_fri_1', friMorning),
      ('s_fri_2', friEvening),
    ]) {
      await workoutDao.insertSession(
        WorkoutSession(
          id: entry.$1,
          name: 'Workout',
          startedAt: entry.$2,
          completedAt: entry.$2.add(const Duration(minutes: 40)),
        ),
      );
    }

    final streak = await workoutDao.getStreak(todayOverride: friEvening);
    expect(streak.currentStreak, 3);
    expect(streak.longestStreak, 3);

    final weekDays = await workoutDao.getStreakWeekDays(
      todayOverride: friEvening,
    );
    expect(weekDays.length, 7);
    expect(weekDays[0].workedOut, isFalse); // Mon
    expect(weekDays[2].workedOut, isTrue); // Wed
    expect(weekDays[3].workedOut, isTrue); // Thu
    expect(weekDays[4].workedOut, isTrue); // Fri
    expect(weekDays[4].isToday, isTrue);
    expect(weekDays[6].isRestDay, isTrue); // Sun
    expect(weekDays[6].isFuture, isTrue);
  });
}
