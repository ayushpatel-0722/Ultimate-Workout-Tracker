import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_bloc.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_event.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';
import 'package:ultimateworkouttracker/features/home/view/home_screen.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

class _MockHomeBloc extends MockBloc<HomeEvent, HomeState>
    implements HomeBloc {}

void main() {
  testWidgets(
    'Home header earlier sessions banner and finished card render with no overflow on 360px screen',
    (tester) async {
      await getIt.reset();
      SharedPreferences.setMockInitialValues({});
      await configureDependencies();
      addTearDown(getIt.reset);

      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bloc = _MockHomeBloc();
      const homeState = HomeState(
        status: HomeStatus.running,
        weekday: 3,
        dayTitle: 'Wednesday',
        routineName: 'Back & Biceps',
        elapsedSeconds: 120,
        startedAtLabel: 'Started 4:00 PM',
        earlierSessionsLabels: [
          '7:00 AM – 9:00 AM · 2 h 0 min',
          '12:15 PM – 12:45 PM · 30 min',
        ],
        exercises: [
          HomeExerciseItem(
            id: 'ex_1',
            name: 'Lat Pulldown (Wide Grip)',
            category: 'Back',
            isDone: true,
            fromEarlierSession: true,
          ),
          HomeExerciseItem(
            id: 'ex_2',
            name: 'Treadmill Run / Walk',
            category: 'Cardio',
            isExtra: true,
          ),
        ],
      );
      whenListen(
        bloc,
        Stream<HomeState>.value(homeState),
        initialState: homeState,
      );

      getIt.unregister<HomeBloc>();
      getIt.registerFactory<HomeBloc>(() => bloc);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromType(AppThemeType.darkGym),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              SizeConfig.instance.init(context);
              return const HomeScreen();
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(tester.takeException(), isNull);
      expect(find.text('EARLIER SESSIONS TODAY'), findsOneWidget);
      expect(find.text('7:00 AM – 9:00 AM · 2 h 0 min'), findsOneWidget);
      expect(find.text('12:15 PM – 12:45 PM · 30 min'), findsOneWidget);
    },
  );
}
