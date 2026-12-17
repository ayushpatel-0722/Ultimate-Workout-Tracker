import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/features/history/bloc/day_detail_cubit.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_bloc.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_event.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_state.dart';

class MockHistoryRepo extends Mock implements HistoryRepository {}

void main() {
  late MockHistoryRepo historyRepo;
  final start = DateTime(2026, 12, 15, 18, 30);
  final end = DateTime(2026, 12, 15, 19, 45);

  final summary = SessionSummary(
    id: 's_1',
    subtitle: 'Back & Biceps',
    startedAt: start,
    completedAt: end,
    duration: const Duration(minutes: 75),
    exerciseCount: 1,
    totalVolumeKg: 400,
    cardioDurationSec: 0,
    cardioDistanceKm: 0,
    prCount: 1,
  );

  final detail = SessionDetail(
    id: 's_1',
    subtitle: 'Back & Biceps',
    startedAt: start,
    completedAt: end,
    exercises: const [
      LoggedExercise(
        exerciseLogId: 'el_1',
        exerciseId: 'ex_deadlift',
        exerciseName: 'Conventional Deadlift',
        trackingType: TrackingType.weightReps,
        sortOrder: 0,
        sets: [
          LoggedSetDetail(
            setLog: SetLog(
              id: 'set_1',
              exerciseLogId: 'el_1',
              setNumber: 1,
              weightKg: 100,
              reps: 4,
            ),
            isPr: true,
          ),
        ],
      ),
    ],
    totalVolumeKg: 400,
    totalSets: 1,
    totalCalories: 0,
  );

  setUpAll(() {
    registerFallbackValue(const HistoryFilter());
    registerFallbackValue(DateTime(2026, 12, 15));
  });

  setUp(() {
    historyRepo = MockHistoryRepo();
    when(
      () => historyRepo.getSessions(
        any(),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => [summary]);
    when(() => historyRepo.countSessions(any())).thenAnswer((_) async => 1);
    when(() => historyRepo.getSessionDates(any()))
        .thenAnswer((_) async => {DateTime(2026, 12, 15)});
    when(() => historyRepo.getSessionsForDate(any()))
        .thenAnswer((_) async => [summary]);
    when(() => historyRepo.getStreak()).thenAnswer(
      (_) async => const StreakInfo(currentStreak: 3, longestStreak: 5),
    );
    when(() => historyRepo.getSessionDetail('s_1'))
        .thenAnswer((_) async => detail);
    when(
      () => historyRepo.saveSessionEdits(
        sessionId: any(named: 'sessionId'),
        startedAt: any(named: 'startedAt'),
        completedAt: any(named: 'completedAt'),
        notes: any(named: 'notes'),
        exercises: any(named: 'exercises'),
        deletedSetIds: any(named: 'deletedSetIds'),
      ),
    ).thenAnswer((_) async {});
    when(() => historyRepo.deleteSession('s_1')).thenAnswer((_) async => 1);
  });

  blocTest<HistoryBloc, HistoryState>(
    'HistoryBloc toggles list/calendar view and applies filters',
    build: () => HistoryBloc(historyRepository: historyRepo),
    act: (bloc) async {
      bloc.add(const LoadHistory());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SwitchHistoryView(HistoryViewMode.calendar));
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const ApplyHistoryFilter(
          HistoryFilter(datePreset: HistoryDatePreset.thisMonth),
        ),
      );
    },
    expect: () => [
      isA<HistoryLoaded>().having(
        (s) => s.viewMode,
        'mode',
        HistoryViewMode.list,
      ),
      isA<HistoryLoaded>().having(
        (s) => s.viewMode,
        'mode',
        HistoryViewMode.calendar,
      ),
      isA<HistoryLoaded>().having(
        (s) => s.filter.datePreset,
        'preset',
        HistoryDatePreset.thisMonth,
      ),
    ],
  );

  blocTest<DayDetailCubit, DayDetailState>(
    'DayDetailCubit validates end > start time, saves edits, and deletes session',
    build: () => DayDetailCubit(historyRepository: historyRepo),
    act: (cubit) async {
      await cubit.load('s_1');
      cubit.enterEditMode();
      cubit.updateTimes(
        completedAt: start.subtract(const Duration(minutes: 5)),
      );
      expect(
        (cubit.state as DayDetailLoaded).timeError,
        'End time must be after start time',
      );
      cubit.updateTimes(completedAt: end);
      await cubit.saveEdits();
      await cubit.deleteSession();
    },
    verify: (_) {
      verify(
        () => historyRepo.saveSessionEdits(
          sessionId: 's_1',
          startedAt: start,
          completedAt: end,
          notes: '',
          exercises: any(named: 'exercises'),
          deletedSetIds: const {},
        ),
      ).called(1);
      verify(() => historyRepo.deleteSession('s_1')).called(1);
    },
  );

  test(
    'HistoryDayGroup.groupByDate merges same-day workouts and aggregates stats',
    () {
      final morning = SessionSummary(
        id: 's_am',
        subtitle: 'Chest & Triceps',
        startedAt: DateTime(2026, 12, 25, 12, 34),
        completedAt: DateTime(2026, 12, 25, 12, 37),
        duration: const Duration(minutes: 3),
        exerciseCount: 7,
        totalVolumeKg: 510,
        cardioDurationSec: 0,
        cardioDistanceKm: 0,
        prCount: 1,
      );
      final afternoon = SessionSummary(
        id: 's_pm',
        subtitle: 'Chest & Triceps',
        startedAt: DateTime(2026, 12, 25, 12, 37),
        completedAt: DateTime(2026, 12, 25, 13, 16),
        duration: const Duration(minutes: 39),
        exerciseCount: 5,
        totalVolumeKg: 3830,
        cardioDurationSec: 0,
        cardioDistanceKm: 0,
        prCount: 4,
      );
      final prevDay = SessionSummary(
        id: 's_prev',
        subtitle: 'Legs + Abs',
        startedAt: DateTime(2026, 12, 24, 17, 0),
        completedAt: DateTime(2026, 12, 24, 18, 9),
        duration: const Duration(minutes: 69),
        exerciseCount: 6,
        totalVolumeKg: 11060,
        cardioDurationSec: 0,
        cardioDistanceKm: 0,
        prCount: 6,
      );

      final groups = HistoryDayGroup.groupByDate([afternoon, morning, prevDay]);
      expect(groups.length, 2);
      expect(groups.first.date, DateTime(2026, 12, 25));
      expect(groups.first.sessionCount, 2);
      expect(groups.first.sessions.first.id, 's_am');
      expect(groups.first.sessions.last.id, 's_pm');
      expect(groups.first.totalDuration, const Duration(minutes: 42));
      expect(groups.first.totalExercises, 12);
      expect(groups.first.totalVolumeKg, 4340);
      expect(groups.first.totalPrCount, 5);
      expect(groups.first.subtitle, 'Chest & Triceps');
    },
  );

  test(
    'DayDetailCubit loads, switches, and deletes individual sessions on a multi-session date',
    () async {
      final s1Start = DateTime(2026, 12, 25, 12, 34);
      final s1End = DateTime(2026, 12, 25, 12, 37);
      final s2Start = DateTime(2026, 12, 25, 12, 37);
      final s2End = DateTime(2026, 12, 25, 13, 16);

      when(() => historyRepo.getSessionsForDate(DateTime(2026, 12, 25)))
          .thenAnswer(
            (_) async => [
              SessionSummary(
                id: 's_1',
                subtitle: 'Morning Chest',
                startedAt: s1Start,
                completedAt: s1End,
                duration: const Duration(minutes: 3),
                exerciseCount: 1,
                totalVolumeKg: 400,
                cardioDurationSec: 0,
                cardioDistanceKm: 0,
                prCount: 1,
              ),
              SessionSummary(
                id: 's_2',
                subtitle: 'Evening Push',
                startedAt: s2Start,
                completedAt: s2End,
                duration: const Duration(minutes: 39),
                exerciseCount: 1,
                totalVolumeKg: 800,
                cardioDurationSec: 0,
                cardioDistanceKm: 0,
                prCount: 2,
              ),
            ],
          );
      when(() => historyRepo.getSessionDetail('s_1')).thenAnswer(
        (_) async => SessionDetail(
          id: 's_1',
          subtitle: 'Morning Chest',
          startedAt: s1Start,
          completedAt: s1End,
          exercises: detail.exercises,
          totalVolumeKg: 400,
          totalSets: 1,
          totalCalories: 0,
        ),
      );
      when(() => historyRepo.getSessionDetail('s_2')).thenAnswer(
        (_) async => SessionDetail(
          id: 's_2',
          subtitle: 'Evening Push',
          startedAt: s2Start,
          completedAt: s2End,
          exercises: detail.exercises,
          totalVolumeKg: 800,
          totalSets: 1,
          totalCalories: 0,
        ),
      );

      final cubit = DayDetailCubit(historyRepository: historyRepo);
      await cubit.loadForDate(DateTime(2026, 12, 25));

      var loaded = cubit.state as DayDetailLoaded;
      expect(loaded.isMultiSession, isTrue);
      expect(loaded.sessions.length, 2);
      expect(loaded.detail.id, 's_2');
      expect(loaded.dayTotalVolumeKg, 1200);

      cubit.selectSession('s_1');
      loaded = cubit.state as DayDetailLoaded;
      expect(loaded.detail.id, 's_1');

      final deleted = await cubit.deleteSession();
      expect(deleted, isTrue);
      loaded = cubit.state as DayDetailLoaded;
      expect(loaded.sessions.length, 1);
      expect(loaded.detail.id, 's_2');
      expect(loaded.hasMutations, isTrue);

      await cubit.close();
    },
  );
}
