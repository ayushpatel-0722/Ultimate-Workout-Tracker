import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/core/theme/app_theme.dart';
import 'package:ultimateworkouttracker/features/categories/view/categories_screen.dart';
import 'package:ultimateworkouttracker/features/data_management/view/data_management_screen.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercises_screen.dart';
import 'package:ultimateworkouttracker/features/history/view/history_screen.dart';
import 'package:ultimateworkouttracker/features/home/view/home_screen.dart';
import 'package:ultimateworkouttracker/features/my_body/view/my_body_screen.dart';
import 'package:ultimateworkouttracker/features/onboarding/view/onboarding_screen.dart';
import 'package:ultimateworkouttracker/features/routines/view/routines_screen.dart';
import 'package:ultimateworkouttracker/features/settings/cubit/theme_cubit.dart';
import 'package:ultimateworkouttracker/features/settings/view/settings_screen.dart';
import 'package:ultimateworkouttracker/features/splash/view/splash_screen.dart';

class GymTrackerApp extends StatelessWidget {
  const GymTrackerApp({super.key, this.initialRoute = AppRoutes.splash});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>.value(
      value: getIt<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, AppThemeType>(
        builder: (context, themeType) {
          return MaterialApp(
            title: 'Gym Tracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.fromType(themeType),
            initialRoute: initialRoute,
            routes: {
              AppRoutes.splash: (_) => const SplashScreen(),
              AppRoutes.onboarding: (_) => const OnboardingScreen(),
              AppRoutes.home: (_) => const HomeScreen(),
              AppRoutes.routines: (_) => const RoutinesScreen(),
              AppRoutes.categories: (_) => const CategoriesScreen(),
              AppRoutes.exercises: (_) => const ExercisesScreen(),
              AppRoutes.history: (_) => const HistoryScreen(),
              AppRoutes.myBody: (_) => const MyBodyScreen(),
              AppRoutes.settings: (_) => const SettingsScreen(),
              AppRoutes.dataManagement: (_) => const DataManagementScreen(),
            },
          );
        },
      ),
    );
  }
}
