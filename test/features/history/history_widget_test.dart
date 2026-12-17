import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/features/history/bloc/day_detail_cubit.dart';
import 'package:ultimateworkouttracker/features/history/bloc/exercise_timeline_cubit.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_bloc.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_filter_cubit.dart';
import 'package:ultimateworkouttracker/features/history/view/history_page.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class MockHistoryRepo extends Mock implements HistoryRepository {}

class MockCategoryRepo extends Mock implements CategoryRepository {}

class MockExerciseRepo extends Mock implements ExerciseRepository {}

void main() {
  late MockHistoryRepo historyRepo;
  late MockCategoryRepo categoryRepo;
  late MockExerciseRepo exerciseRepo;

  final now = DateTime(2026, 12, 18, 18, 30);
  final chestCat = Category(
    id: 'cat_chest',
    name: 'Chest',
    sortOrder: 1,
    createdAt: now,
  );
  final deadlift = Exercise(
    id: 'ex_deadlift',
    name: 'Deadlift',
    categoryId: 'cat_back',
    createdAt: now,
    updatedAt: now,
  );
  final sessionSummary = SessionSummary(
    id: 's_1',
    subtitle: 'Chest & Back',
    startedAt: now,
    completedAt: now.add(const Duration(minutes: 60)),
    duration: const Duration(minutes: 60),
    exerciseCount: 1,
    totalVolumeKg: 400,
    cardioDurationSec: 0,
    cardioDistanceKm: 0,
    prCount: 1,
  );
  final sessionDetail = SessionDetail(
    id: 's_1',
    subtitle: 'Chest & Back',
    startedAt: now,
    completedAt: now.add(const Duration(minutes: 60)),
    exercises: const [
      LoggedExercise(
        exerciseLogId: 'el_1',
        exerciseId: 'ex_deadlift',
        exerciseName: 'Deadlift',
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
    registerFallbackValue(DateTime(2026, 12, 18));
    registerFallbackValue(deadlift);
    registerFallbackValue(TimelineMetric.maxWeight);
    registerFallbackValue(ProgressRange.m1);
  });

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    historyRepo = MockHistoryRepo();
    categoryRepo = MockCategoryRepo();
    exerciseRepo = MockExerciseRepo();

    when(() => categoryRepo.getAllCategories())
        .thenAnswer((_) async => [chestCat]);
    when(
      () => historyRepo.getSessions(
        any(),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => [sessionSummary]);
    when(() => historyRepo.countSessions(any())).thenAnswer((_) async => 1);
    when(() => historyRepo.getSessionDates(any()))
        .thenAnswer((_) async => {DateTime(2026, 12, 18)});
    when(() => historyRepo.getSessionsForDate(any()))
        .thenAnswer((_) async => [sessionSummary]);
    when(() => historyRepo.getStreak()).thenAnswer(
      (_) async => const StreakInfo(currentStreak: 1, longestStreak: 1),
    );
    when(() => historyRepo.getSessionDetail('s_1'))
        .thenAnswer((_) async => sessionDetail);
    when(() => exerciseRepo.getExerciseById('ex_deadlift'))
        .thenAnswer((_) async => deadlift);
    when(() => historyRepo.getExerciseTimeline(any(), any(), any())).thenAnswer(
      (_) async => (
        points: [
          TimelinePoint(
            date: now,
            value: 100,
            tooltipLabel: '18 Dec 2026 · 100 kg',
            isPr: true,
          ),
        ],
        availableMetrics: {
          TimelineMetric.maxWeight,
          TimelineMetric.est1Rm,
          TimelineMetric.volume,
        },
      ),
    );
    when(() => historyRepo.getExerciseSessions(any())).thenAnswer(
      (_) async => [
        TimelineSession(
          sessionId: 's_1',
          date: now,
          summary: '18 Dec 2026 · 1 × 4 @ 100 kg',
          topValueLabel: 'top 100 kg',
          isPr: true,
        ),
      ],
    );

    getIt
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<HistoryRepository>(historyRepo)
      ..registerSingleton<CategoryRepository>(categoryRepo)
      ..registerSingleton<ExerciseRepository>(exerciseRepo)
      ..registerLazySingleton<HistoryFilterCubit>(
        () => HistoryFilterCubit(
          historyRepository: historyRepo,
          categoryRepository: categoryRepo,
        ),
      )
      ..registerFactory<HistoryBloc>(
        () => HistoryBloc(historyRepository: historyRepo),
      )
      ..registerFactory<DayDetailCubit>(
        () => DayDetailCubit(historyRepository: historyRepo),
      )
      ..registerFactory<ExerciseTimelineCubit>(
        () => ExerciseTimelineCubit(
          exerciseRepository: exerciseRepo,
          historyRepository: historyRepo,
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'History filter -> Show 1 session -> tap card -> Day detail -> tap Deadlift -> Timeline shows PR marker',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HistoryPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Open FilterSheet
      await tester.tap(find.byIcon(Icons.tune_outlined));
      await tester.pumpAndSettle();

      await tester.tap(find.text('This month'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Chest'));
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Show 1 session'), findsOneWidget);
      await tester.tap(find.text('Show 1 session'));
      await tester.pumpAndSettle();

      // Card count matches 1
      expect(find.text('Chest & Back'), findsOneWidget);

      // Tap card -> Day detail
      await tester.tap(find.text('Chest & Back'));
      await tester.pumpAndSettle();

      expect(find.text('Deadlift'), findsOneWidget);

      // Tap Deadlift -> Exercise timeline shows PR marker
      // First verify tapping info icon opens PR explanation dialog
      await tester.tap(find.byIcon(Icons.info_outline).first);
      await tester.pumpAndSettle();
      expect(find.text('Personal Record (🏆)'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Deadlift'));
      await tester.pumpAndSettle();

      expect(find.text('top 100 kg 🏆'), findsOneWidget);
    },
  );

  testWidgets(
    'Same-date multiple workouts merge into one History card and open DayDetail session switcher',
    (tester) async {
      final morningStart = DateTime(2026, 12, 25, 12, 34);
      final morningEnd = DateTime(2026, 12, 25, 12, 37);
      final eveningStart = DateTime(2026, 12, 25, 12, 37);
      final eveningEnd = DateTime(2026, 12, 25, 13, 16);

      final sAm = SessionSummary(
        id: 's_am',
        subtitle: 'Morning Chest',
        startedAt: morningStart,
        completedAt: morningEnd,
        duration: const Duration(minutes: 3),
        exerciseCount: 7,
        totalVolumeKg: 510,
        cardioDurationSec: 0,
        cardioDistanceKm: 0,
        prCount: 1,
      );
      final sPm = SessionSummary(
        id: 's_pm',
        subtitle: 'Evening Push',
        startedAt: eveningStart,
        completedAt: eveningEnd,
        duration: const Duration(minutes: 39),
        exerciseCount: 5,
        totalVolumeKg: 3830,
        cardioDurationSec: 0,
        cardioDistanceKm: 0,
        prCount: 4,
      );

      when(
        () => historyRepo.getSessions(
          any(),
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        ),
      ).thenAnswer((_) async => [sPm, sAm]);
      when(() => historyRepo.countSessions(any())).thenAnswer((_) async => 2);
      when(() => historyRepo.getSessionsForDate(any()))
          .thenAnswer((_) async => [sAm, sPm]);
      when(() => historyRepo.getSessionDetail('s_am')).thenAnswer(
        (_) async => SessionDetail(
          id: 's_am',
          subtitle: 'Morning Chest',
          startedAt: morningStart,
          completedAt: morningEnd,
          exercises: const [
            LoggedExercise(
              exerciseLogId: 'el_am',
              exerciseId: 'ex_bench',
              exerciseName: 'Barbell Bench Press',
              trackingType: TrackingType.weightReps,
              sortOrder: 0,
              sets: [],
            ),
          ],
          totalVolumeKg: 510,
          totalSets: 7,
          totalCalories: 0,
        ),
      );
      when(() => historyRepo.getSessionDetail('s_pm')).thenAnswer(
        (_) async => SessionDetail(
          id: 's_pm',
          subtitle: 'Evening Push',
          startedAt: eveningStart,
          completedAt: eveningEnd,
          exercises: const [
            LoggedExercise(
              exerciseLogId: 'el_pm',
              exerciseId: 'ex_fly',
              exerciseName: 'Cable Fly (Mid)',
              trackingType: TrackingType.weightReps,
              sortOrder: 0,
              sets: [],
            ),
          ],
          totalVolumeKg: 3830,
          totalSets: 5,
          totalCalories: 0,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HistoryPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Single merged card for Fri, 25 Dec
      expect(find.text('Fri, 25 Dec'), findsOneWidget);
      expect(find.text('2 sessions'), findsOneWidget);
      expect(find.text('42 min'), findsOneWidget);
      expect(find.text('12 exercises · 4,340 kg'), findsOneWidget);
      expect(find.text('🏆 5 PRs'), findsOneWidget);

      // Tap merged date card -> DayDetailPage manages both sessions
      await tester.tap(find.text('Fri, 25 Dec'));
      await tester.pumpAndSettle();

      expect(find.text('2 workouts on this day'), findsOneWidget);
      expect(find.text('Session 1 · 12:34 PM'), findsOneWidget);
      expect(find.text('Session 2 · 12:37 PM'), findsOneWidget);
      expect(find.text('Cable Fly (Mid)'), findsOneWidget);

      await tester.tap(find.text('Session 1 · 12:34 PM'));
      await tester.pumpAndSettle();
      expect(find.text('Barbell Bench Press'), findsOneWidget);
    },
  );
}
