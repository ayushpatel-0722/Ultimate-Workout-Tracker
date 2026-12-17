import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_routes.dart';
import 'package:ultimateworkouttracker/features/home/view/home_screen.dart';
import 'package:ultimateworkouttracker/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:ultimateworkouttracker/features/onboarding/view/onboarding_screen.dart';

/// Full-screen launch splash that routes to Onboarding on first run or Home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.delay = const Duration(seconds: 2),
  });

  static const String posterAsset =
      'assets/images/Ultimate Workout Tracker Poster.png';

  final Duration delay;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, _navigateNext);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      precacheImage(const AssetImage(SplashScreen.posterAsset), context);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _navigateNext() {
    if (!mounted) return;
    final prefs = getIt<SharedPreferences>();
    final seen = OnboardingCubit.isOnboardingSeen(prefs);

    final Widget destination = seen
        ? const HomeScreen()
        : const OnboardingScreen(isReplay: false);
    final String routeName = seen ? AppRoutes.home : AppRoutes.onboarding;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: RouteSettings(name: routeName),
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SizedBox.expand(
        child: Image.asset(
          SplashScreen.posterAsset,
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
    );
  }
}
