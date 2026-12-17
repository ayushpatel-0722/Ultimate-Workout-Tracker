import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/data/repositories/body_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/settings_repository.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_bloc.dart';
import 'package:ultimateworkouttracker/features/body/view/body_screen.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class MockBodyRepo extends Mock implements BodyRepository {}

void main() {
  late MockBodyRepo bodyRepo;
  late SettingsCubit settingsCubit;

  final now = DateTime(2026, 12, 18);
  final entry1 = BodyMeasurement(
    id: 'b1',
    date: '2026-12-01',
    heightCm: 175,
    weightKg: 76.0,
    createdAt: now,
    updatedAt: now,
  );
  final entry2 = BodyMeasurement(
    id: 'b2',
    date: '2026-12-15',
    heightCm: 175,
    weightKg: 75.0,
    createdAt: now,
    updatedAt: now,
  );

  setUpAll(() {
    registerFallbackValue(BodyMetric.weight);
  });

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsCubit = SettingsCubit(SettingsRepository(prefs));
    bodyRepo = MockBodyRepo();

    when(() => bodyRepo.getAll()).thenAnswer((_) async => [entry2, entry1]);
    when(() => bodyRepo.latestHeight()).thenAnswer((_) async => 175);
    when(() => bodyRepo.getSeries(any(), any())).thenAnswer(
      (_) async => [
        (date: entry1.parsedDate, value: 76.0),
        (date: entry2.parsedDate, value: 75.0),
      ],
    );

    getIt
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<SettingsCubit>(settingsCubit)
      ..registerSingleton<BodyRepository>(bodyRepo)
      ..registerFactory<BodyBloc>(() => BodyBloc(bodyRepository: bodyRepo));
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'Two entries show change arrow on Overview; History Select two -> Compare shows Weight CHG and %',
    (tester) async {
      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: settingsCubit,
          child: MaterialApp(
            theme: AppTheme.fromType(AppThemeType.darkGym),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const BodyScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Overview shows change arrow
      expect(find.text('↓ 1.0 kg'), findsOneWidget);

      // Switch to History tab
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      // Enter Select mode, pick both entries, tap Compare
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('15 Dec 2026'));
      await tester.pump();
      await tester.tap(find.text('1 Dec 2026'));
      await tester.pump();

      await tester.tap(find.text('Compare').last);
      await tester.pumpAndSettle();

      // Compare table shows Weight row with CHG -1.0 and -1.3%
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('−1.0'), findsOneWidget);
      expect(find.text('−1.3%'), findsNWidgets(2));
    },
  );
}
