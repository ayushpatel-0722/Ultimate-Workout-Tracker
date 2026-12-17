import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';

/// One-shot staggered fade-and-slide entrance across a 1-second choreography
/// for newly revealed cards and dashboard sections.
///
/// Honors `MediaQuery.disableAnimationsOf(context)` and never repeats after
/// mounting so interactive lists stay responsive.
///
/// ```dart
/// AppStaggeredReveal(
///   index: 0,
///   child: AppCard(child: content),
/// )
/// ```
class AppStaggeredReveal extends StatefulWidget {
  const AppStaggeredReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 760),
    this.stepDelay = const Duration(milliseconds: 60),
    this.maxDelay = const Duration(milliseconds: 240),
  });

  final Widget child;
  final int index;
  final Duration duration;
  final Duration stepDelay;
  final Duration maxDelay;

  @override
  State<AppStaggeredReveal> createState() => _AppStaggeredRevealState();
}

class _AppStaggeredRevealState extends State<AppStaggeredReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;
  Timer? _delayTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppDimens.smoothCurve,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }

    final delayMs = (widget.index * widget.stepDelay.inMilliseconds).clamp(
      0,
      widget.maxDelay.inMilliseconds,
    );
    if (delayMs == 0) {
      _controller.forward();
    } else {
      _delayTimer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _offset,
        child: widget.child,
      ),
    );
  }
}
