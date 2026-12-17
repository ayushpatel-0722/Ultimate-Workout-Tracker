import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/history_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_bloc.dart';
import 'package:ultimateworkouttracker/features/history/bloc/history_filter_cubit.dart';
import 'package:ultimateworkouttracker/features/history/view/history_page.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/account_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/theme_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/view/settings_page.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class MockHistoryRepo extends Mock implements HistoryRepository {}

class MockCategoryRepo extends Mock implements CategoryRepository {}

void main() {
  late SettingsCubit settingsCubit;
  late ThemeCubit themeCubit;
  late AccountCubit accountCubit;
  late MockHistoryRepo historyRepo;
  late MockCategoryRepo categoryRepo;

  setUpAll(() {
    registerFallbackValue(const HistoryFilter());
    registerFallbackValue(DateTime(2026, 12, 18));
  });

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settingsRepo = SettingsRepository(prefs);

    settingsCubit = SettingsCubit(settingsRepo);
    themeCubit = ThemeCubit(prefs);
    accountCubit = AccountCubit(prefs);
    historyRepo = MockHistoryRepo();
    categoryRepo = MockCategoryRepo();

    final now = DateTime(2026, 12, 18, 18, 0);
    final session = SessionSummary(
      id: 's1',
      subtitle: 'Push',
      startedAt: now,
      completedAt: now.add(const Duration(minutes: 45)),
      duration: const Duration(minutes: 45),
      exerciseCount: 1,
      totalVolumeKg: 100, // 100 kg = 220 lb
      cardioDurationSec: 0,
      cardioDistanceKm: 0,
      prCount: 0,
    );

    when(() => categoryRepo.getAllCategories()).thenAnswer((_) async => []);
    when(
      () => historyRepo.getSessions(
        any(),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => [session]);
    when(() => historyRepo.countSessions(any())).thenAnswer((_) async => 1);
    when(() => historyRepo.getSessionDates(any()))
        .thenAnswer((_) async => {DateTime(2026, 12, 18)});
    when(() => historyRepo.getSessionsForDate(any()))
        .thenAnswer((_) async => [session]);
    when(() => historyRepo.getStreak()).thenAnswer(
      (_) async => const StreakInfo(currentStreak: 1, longestStreak: 1),
    );

    getIt
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<SettingsCubit>(settingsCubit)
      ..registerSingleton<ThemeCubit>(themeCubit)
      ..registerSingleton<AccountCubit>(accountCubit)
      ..registerSingleton<HistoryRepository>(historyRepo)
      ..registerSingleton<CategoryRepository>(categoryRepo)
      ..registerLazySingleton<HistoryFilterCubit>(
        () => HistoryFilterCubit(
          historyRepository: historyRepo,
          categoryRepository: categoryRepo,
        ),
      )
      ..registerFactory<HistoryBloc>(
        () => HistoryBloc(historyRepository: historyRepo),
      );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('Changing kg to lb in Settings updates History display to lb', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<SettingsCubit>.value(value: settingsCubit),
          BlocProvider<AccountCubit>.value(value: accountCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap "lb" in Settings
    await tester.tap(find.text('lb'));
    await tester.pumpAndSettle();

    // Render HistoryPage under same SettingsCubit
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<SettingsCubit>.value(value: settingsCubit),
          BlocProvider<AccountCubit>.value(value: accountCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HistoryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 exercise · 220 lb'), findsOneWidget);
  });
}
