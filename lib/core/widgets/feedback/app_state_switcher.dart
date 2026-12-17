import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';

/// Smooth 1-second cross-fade and subtle upward glide between distinct screen
/// phases (e.g. loading -> loaded / empty / error).
///
/// Key [child] by state phase (not mutable form/timer values) so the
/// entrance animates only on major state transitions.
///
/// ```dart
/// AppStateSwitcher(
///   child: KeyedSubtree(
///     key: ValueKey(phase),
///     child: content,
///   ),
/// )
/// ```
class AppStateSwitcher extends StatelessWidget {
  const AppStateSwitcher({
    super.key,
    required this.child,
    this.duration = AppDimens.revealDuration,
    this.reverseDuration = const Duration(milliseconds: 350),
  });

  final Widget child;
  final Duration duration;
  final Duration reverseDuration;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final effectiveDuration = disableAnimations ? Duration.zero : duration;
    final effectiveReverse =
        disableAnimations ? Duration.zero : reverseDuration;

    return AnimatedSwitcher(
      duration: effectiveDuration,
      reverseDuration: effectiveReverse,
      switchInCurve: AppDimens.smoothCurve,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            ...previousChildren,
            ?currentChild,
          ],
        );
      },
      transitionBuilder: (child, animation) {
        if (disableAnimations) return child;
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(animation);
        final fade = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
        );
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: child,
    );
  }
}
