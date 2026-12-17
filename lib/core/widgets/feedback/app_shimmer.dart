import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Drives a subtle, theme-aware left-to-right shimmer sweep for loading
/// placeholders while respecting `MediaQuery.disableAnimationsOf`.
///
/// ```dart
/// AppShimmer(
///   child: Column(
///     children: const [
///       AppSkeletonLine(widthFactor: 0.5, height: 18),
///       AppSizedBox.h8,
///       AppSkeletonCard(height: 80),
///     ],
///   ),
/// )
/// ```
class AppShimmer extends StatefulWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDimens.revealDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }

    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHigh;
    final highlight = Color.lerp(base, scheme.onSurface, 0.08) ?? base;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value * 3 - 1; // sweeps -1.0 -> +2.0
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(t - 0.8, -0.2),
              end: Alignment(t + 0.8, 0.2),
              colors: [base, highlight, base],
              stops: const [0.15, 0.5, 0.85],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

/// Rectangular skeleton placeholder styled from `Theme.of(context).colorScheme`.
class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius,
  });

  final double? width;
  final double height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final r = borderRadius ?? sc.radius(AppDimens.radiusInput);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }
}

/// Pill-shaped text line placeholder sized proportionally to its parent width.
class AppSkeletonLine extends StatelessWidget {
  const AppSkeletonLine({
    super.key,
    this.widthFactor = 1.0,
    this.height = 14,
  });

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor.clamp(0.05, 1.0),
      child: AppSkeletonBox(
        height: height,
        borderRadius: AppDimens.radiusPill,
      ),
    );
  }
}

/// Card-shaped skeleton placeholder matching [AppCard] radius and borders.
class AppSkeletonCard extends StatelessWidget {
  const AppSkeletonCard({
    super.key,
    this.titleWidthFactor = 0.55,
    this.subtitleWidthFactor = 0.35,
    this.showTrailingPill = true,
    this.extraLines = 0,
  });

  final double titleWidthFactor;
  final double subtitleWidthFactor;
  final bool showTrailingPill;
  final int extraLines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return Container(
      padding: EdgeInsets.all(sc.setWidth(AppSpacing.cardPadding)),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(sc.radius(AppDimens.radiusCard)),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppDimens.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeletonLine(
                      widthFactor: titleWidthFactor,
                      height: sc.setHeight(15),
                    ),
                    SizedBox(height: sc.setHeight(AppSpacing.sm)),
                    AppSkeletonLine(
                      widthFactor: subtitleWidthFactor,
                      height: sc.setHeight(11),
                    ),
                  ],
                ),
              ),
              if (showTrailingPill) ...[
                SizedBox(width: sc.setWidth(AppSpacing.md)),
                AppSkeletonBox(
                  width: sc.setWidth(48),
                  height: sc.setHeight(26),
                  borderRadius: AppDimens.radiusPill,
                ),
              ],
            ],
          ),
          for (var i = 0; i < extraLines; i++) ...[
            SizedBox(height: sc.setHeight(AppSpacing.sm)),
            AppSkeletonLine(
              widthFactor: i.isEven ? 0.82 : 0.64,
              height: sc.setHeight(12),
            ),
          ],
        ],
      ),
    );
  }
}
