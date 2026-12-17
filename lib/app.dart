import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';
import 'package:ultimateworkouttracker/features/body/view/body_screen.dart';
import 'package:ultimateworkouttracker/features/body/view/choose_fields_screen.dart';
import 'package:ultimateworkouttracker/features/body/view/measurement_form_screen.dart';
import 'package:ultimateworkouttracker/features/categories/view/categories_screen.dart';
import 'package:ultimateworkouttracker/features/data_management/view/data_management_screen.dart';
import 'package:ultimateworkouttracker/features/data_management/view/import_page.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercise_detail_page.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercise_form_page.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercises_screen.dart';
import 'package:ultimateworkouttracker/features/health/bloc/health_bloc.dart';
import 'package:ultimateworkouttracker/features/health/view/health_screen.dart';
import 'package:ultimateworkouttracker/features/history/view/day_detail_page.dart';
import 'package:ultimateworkouttracker/features/history/view/exercise_timeline_page.dart';
import 'package:ultimateworkouttracker/features/history/view/history_screen.dart';
import 'package:ultimateworkouttracker/features/home/view/home_screen.dart';
import 'package:ultimateworkouttracker/features/my_body/view/my_body_screen.dart';
import 'package:ultimateworkouttracker/features/onboarding/view/onboarding_screen.dart';
import 'package:ultimateworkouttracker/features/routines/view/routines_screen.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/account_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/settings_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/theme_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/view/faq_page.dart';
import 'package:ultimateworkouttracker/features/settings/view/guide_page.dart';
import 'package:ultimateworkouttracker/features/settings/view/settings_screen.dart';
import 'package:ultimateworkouttracker/features/splash/view/splash_screen.dart';

class GymTrackerApp extends StatelessWidget {
  const GymTrackerApp({super.key, this.initialRoute = AppRoutes.home});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
        BlocProvider<SettingsCubit>.value(value: getIt<SettingsCubit>()),
        BlocProvider<AccountCubit>.value(value: getIt<AccountCubit>()),
        if (getIt.isRegistered<HealthBloc>())
          BlocProvider<HealthBloc>.value(value: getIt<HealthBloc>()),
      ],
      child: BlocBuilder<ThemeCubit, AppThemeType>(
        builder: (context, themeType) {
          SizeConfig.instance.init(context);
          return MaterialApp(
            title: 'Gym Tracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.fromType(themeType),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            initialRoute: initialRoute,
            onGenerateRoute: (settings) {
              final name = settings.name ?? '';
              final isReplacement =
                  settings.arguments == kDrawerReplaceRouteArg;

              final Map<String, WidgetBuilder> staticRoutes = {
                AppRoutes.splash: (_) => const SplashScreen(),
                AppRoutes.onboarding: (_) => const OnboardingScreen(),
                AppRoutes.home: (_) => const HomeScreen(),
                AppRoutes.routines: (_) => const RoutinesScreen(),
                AppRoutes.categories: (_) => const CategoriesScreen(),
                AppRoutes.exercises: (_) => const ExercisesScreen(),
                AppRoutes.history: (_) => const HistoryScreen(),
                AppRoutes.myBody: (_) => const MyBodyScreen(),
                '/body': (_) => const BodyScreen(),
                '/body/add': (_) => const MeasurementFormScreen(),
                '/body/fields': (_) => const ChooseFieldsScreen(),
                AppRoutes.settings: (_) => const SettingsScreen(),
                AppRoutes.health: (_) => const HealthScreen(),
                AppRoutes.dataManagement: (_) => const DataManagementScreen(),
                '/settings/data': (_) => const DataManagementScreen(),
                '/settings/data/import': (_) => const ImportPage(),
                '/settings/guide': (_) => const GuidePage(),
                '/settings/faq': (_) => const FaqPage(),
              };

              final matched = staticRoutes[name];
              if (matched != null) {
                return AppPageRoute<void>(
                  builder: matched,
                  settings: settings,
                  isReplacement: isReplacement,
                );
              }
              if (name == '${AppRoutes.exercises}/new') {
                return AppPageRoute<String>(
                  builder: (_) => const ExerciseFormPage(),
                  settings: settings,
                );
              }
              if (name.startsWith('${AppRoutes.exercises}/')) {
                final rest = name.substring('${AppRoutes.exercises}/'.length);
                if (rest.endsWith('/edit')) {
                  final id = rest.substring(0, rest.length - '/edit'.length);
                  return AppPageRoute<String>(
                    builder: (_) => ExerciseFormPage(exerciseId: id),
                    settings: settings,
                  );
                }
                return AppPageRoute<void>(
                  builder: (_) => ExerciseDetailPage(exerciseId: rest),
                  settings: settings,
                );
              }
              if (name.startsWith('${AppRoutes.history}/session/')) {
                final id = name.substring(
                  '${AppRoutes.history}/session/'.length,
                );
                return AppPageRoute<bool>(
                  builder: (_) => DayDetailPage(sessionId: id),
                  settings: settings,
                );
              }
              if (name.startsWith('${AppRoutes.history}/exercise/')) {
                final id = name.substring(
                  '${AppRoutes.history}/exercise/'.length,
                );
                return AppPageRoute<void>(
                  builder: (_) => ExerciseTimelinePage(exerciseId: id),
                  settings: settings,
                );
              }
              if (name.startsWith('/body/') && name.endsWith('/edit')) {
                final id = name.substring(
                  '/body/'.length,
                  name.length - '/edit'.length,
                );
                return AppPageRoute<bool>(
                  builder: (_) => MeasurementFormScreen(entryId: id),
                  settings: settings,
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
