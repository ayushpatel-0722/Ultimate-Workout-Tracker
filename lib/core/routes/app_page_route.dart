import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';

/// Argument marker passed by `AppDrawer` to signal a top-level replacement
/// cross-glide rather than a forward push slide.
const String kDrawerReplaceRouteArg = 'drawer_replace';

/// Smooth, 1-second route transition used across all screen navigation in
/// Gym Tracker, respecting reduced-motion preferences.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({
    required WidgetBuilder builder,
    super.settings,
    super.transitionDuration = AppDimens.transitionDuration,
    super.reverseTransitionDuration = const Duration(milliseconds: 550),
    this.isReplacement = false,
  }) : super(
         pageBuilder: (context, _, _) => builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return _buildSmoothTransition(
             context: context,
             animation: animation,
             secondaryAnimation: secondaryAnimation,
             child: child,
             isReplacement: isReplacement,
           );
         },
       );

  final bool isReplacement;
}

/// Theme-level [PageTransitionsBuilder] matching [AppPageRoute] motion.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final isReplacement = route.settings.arguments == kDrawerReplaceRouteArg;
    return _buildSmoothTransition(
      context: context,
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
      isReplacement: isReplacement,
    );
  }
}

Widget _buildSmoothTransition({
  required BuildContext context,
  required Animation<double> animation,
  required Animation<double> secondaryAnimation,
  required Widget child,
  required bool isReplacement,
}) {
  if (MediaQuery.disableAnimationsOf(context)) {
    return child;
  }

  final primary = CurvedAnimation(
    parent: animation,
    curve: AppDimens.smoothCurve,
    reverseCurve: Curves.easeInCubic,
  );

  final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    ),
  );

  final slide = Tween<Offset>(
    begin: isReplacement
        ? const Offset(0.0, 0.025)
        : const Offset(0.06, 0.0),
    end: Offset.zero,
  ).animate(primary);

  final secondary = CurvedAnimation(
    parent: secondaryAnimation,
    curve: AppDimens.smoothCurve,
  );

  final secondaryFade = Tween<double>(begin: 1.0, end: 0.92).animate(secondary);
  final secondarySlide = Tween<Offset>(
    begin: Offset.zero,
    end: const Offset(-0.02, 0.0),
  ).animate(secondary);

  return FadeTransition(
    opacity: secondaryFade,
    child: SlideTransition(
      position: secondarySlide,
      child: FadeTransition(
        opacity: fade,
        child: SlideTransition(position: slide, child: child),
      ),
    ),
  );
}
