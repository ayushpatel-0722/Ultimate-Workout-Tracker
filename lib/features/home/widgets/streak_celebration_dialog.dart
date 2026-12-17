import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/history_models.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';

/// Celebratory modal dialog displayed after completing a workout, animating
/// the user's updated day streak, weekly consistency strip, and session stats.
class StreakCelebrationDialog extends StatefulWidget {
  const StreakCelebrationDialog({
    super.key,
    required this.data,
    this.weightUnit = WeightUnit.kg,
  });

  final StreakCelebrationData data;
  final WeightUnit weightUnit;

  static Future<void> show(
    BuildContext context, {
    required StreakCelebrationData data,
    WeightUnit weightUnit = WeightUnit.kg,
  }) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.72),
      transitionDuration:
          disableAnim ? Duration.zero : const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => StreakCelebrationDialog(
        data: data,
        weightUnit: weightUnit,
      ),
      transitionBuilder: (ctx, animation, _, child) {
        if (disableAnim) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<StreakCelebrationDialog> createState() =>
      _StreakCelebrationDialogState();
}

class _StreakCelebrationDialogState extends State<StreakCelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _ringSweep;
  late final Animation<double> _burstProgress;
  late final Animation<double> _flameScale;
  late final Animation<double> _counterProgress;
  late final Animation<double> _numberPopScale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _ringSweep = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.62, curve: Curves.easeOutCubic),
    );
    _burstProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.75, curve: Curves.easeOutCubic),
    );
    _flameScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.4, end: 1.18)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.18, end: 0.96)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.96, end: 1.08)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.08, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 23,
      ),
    ]).animate(_controller);
    _counterProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.68, curve: Curves.easeOutCubic),
    );
    _numberPopScale = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: 58),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.16)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 16,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.16, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 26,
      ),
    ]).animate(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _headlineText() {
    final data = widget.data;
    if (data.isNewRecord && data.currentStreak > 1) {
      return 'New personal best!';
    }
    if (data.streakIncreased) {
      return data.previousStreak == 0 ? 'Streak started!' : 'Streak extended!';
    }
    return 'Workout complete!';
  }

  String _badgeLabel() {
    final data = widget.data;
    if (data.isNewRecord && data.currentStreak > 1) {
      return '🏆 Record streak';
    }
    if (data.streakIncreased) {
      return '+1 day streak';
    }
    return 'Streak kept alive';
  }

  String _sessionSummaryText() {
    final data = widget.data;
    final dur = DurationFormat.formatWorkoutDuration(data.duration);
    if (data.totalVolumeKg > 0) {
      return '$dur · ${UnitConverter.formatWeight(data.totalVolumeKg, widget.weightUnit, decimals: 0)}';
    }
    if (data.completedSets > 0) {
      final setsWord = data.completedSets == 1 ? 'set' : 'sets';
      return '$dur · ${data.completedSets} $setsWord';
    }
    return dur;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final data = widget.data;

    return SafeArea(
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.xl),
              vertical: sc.setHeight(AppSpacing.lg),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: sc.setWidth(348)),
              child: Container(
                padding: EdgeInsets.all(sc.setWidth(AppSpacing.lg)),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(
                    sc.radius(AppSpacing.drawerRadius),
                  ),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.45),
                    width: AppSpacing.borderWidth,
                  ),
                ),
                child: SingleChildScrollView(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildEmblem(scheme, appColors, sc),
                        AppSizedBox.h8,
                        _buildBadge(scheme, appColors),
                        AppSizedBox.h8,
                        _buildHeadlineAndCount(scheme, sc, data),
                        if (data.weekDays.isNotEmpty) ...[
                          AppSizedBox.h12,
                          _buildWeekStrip(scheme, appColors, sc, data.weekDays),
                        ],
                        AppSizedBox.h12,
                        _buildStatsRow(scheme, sc, data),
                        AppSizedBox.h16,
                        AppButtonPrimary(
                          label: 'Awesome',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmblem(
    ColorScheme scheme,
    AppColorsExtension appColors,
    SizeConfig sc,
  ) {
    final size = sc.setWidth(108);
    final circleSize = sc.setWidth(64);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _StreakBurstPainter(
              sweepProgress: _ringSweep.value,
              burstProgress: _burstProgress.value,
              primaryColor: scheme.primary,
              successColor: appColors.success,
              trackColor: scheme.outlineVariant.withValues(alpha: 0.55),
              accentColor: scheme.onSecondaryContainer,
            ),
          ),
          Transform.scale(
            scale: _flameScale.value,
            child: Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
                border: Border.all(
                  color: scheme.primary,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.local_fire_department_rounded,
                size: sc.setWidth(36),
                color: scheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(ColorScheme scheme, AppColorsExtension appColors) {
    final increased = widget.data.streakIncreased;
    if (increased) {
      return AppChip(
        label: _badgeLabel(),
        useSecondaryContainer: true,
      );
    }
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.instance.setWidth(AppSpacing.md),
        vertical: SizeConfig.instance.setHeight(6),
      ),
      decoration: BoxDecoration(
        color: appColors.successContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(
          SizeConfig.instance.radius(AppSpacing.pillRadius),
        ),
        border: Border.all(
          color: appColors.success.withValues(alpha: 0.65),
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Text(
        _badgeLabel(),
        style: AppTextStyles.label(appColors.success),
      ),
    );
  }

  Widget _buildHeadlineAndCount(
    ColorScheme scheme,
    SizeConfig sc,
    StreakCelebrationData data,
  ) {
    final startCount = data.streakIncreased ? data.previousStreak : 0;
    final animatedCount = (startCount +
            ((data.currentStreak - startCount) * _counterProgress.value))
        .round()
        .clamp(0, math.max(data.currentStreak, startCount));

    final dayWord = animatedCount == 1 ? 'DAY STREAK' : 'DAYS STREAK';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _headlineText(),
          textAlign: TextAlign.center,
          style: AppTextStyles.headline(scheme.onSurface),
        ),
        AppSizedBox.h8,
        Transform.scale(
          scale: _numberPopScale.value,
          child: Text(
            '$animatedCount',
            style: AppTextStyles.display(scheme.primary).copyWith(
              fontFamily: AppTextStyles.monoFont,
              fontSize: sc.setSp(40),
              height: 1.0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        AppSizedBox.h4,
        Text(
          dayWord,
          style: AppTextStyles.label(scheme.onSurfaceVariant).copyWith(
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildWeekStrip(
    ColorScheme scheme,
    AppColorsExtension appColors,
    SizeConfig sc,
    List<StreakWeekDay> days,
  ) {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final dotSize = sc.setWidth(28);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.sm),
        vertical: sc.setHeight(AppSpacing.sm + 2),
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.cardRadius)),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < days.length; i++)
            _buildDayDot(
              scheme,
              appColors,
              sc,
              dotSize: dotSize,
              label: labels[(days[i].weekday - 1).clamp(0, 6)],
              day: days[i],
              index: i,
            ),
        ],
      ),
    );
  }

  Widget _buildDayDot(
    ColorScheme scheme,
    AppColorsExtension appColors,
    SizeConfig sc, {
    required double dotSize,
    required String label,
    required StreakWeekDay day,
    required int index,
  }) {
    final start = 0.42 + (index * 0.06);
    final end = (start + 0.16).clamp(0.0, 1.0);
    final t = ((_controller.value - start) / (end - start)).clamp(0.0, 1.0);
    final pop = Curves.easeOutBack.transform(t);

    final Color fillColor;
    final Color borderColor;
    final Widget iconChild;

    if (day.workedOut) {
      fillColor = day.isToday
          ? scheme.primary
          : appColors.successContainer.withValues(alpha: 0.75);
      borderColor = day.isToday ? scheme.primary : appColors.success;
      iconChild = Icon(
        Icons.check_rounded,
        size: sc.setWidth(16),
        color: day.isToday ? scheme.onPrimary : appColors.success,
      );
    } else if (day.isRestDay) {
      fillColor = scheme.surfaceContainer;
      borderColor = scheme.outlineVariant;
      iconChild = Icon(
        Icons.bedtime_outlined,
        size: sc.setWidth(13),
        color: scheme.onSurfaceVariant,
      );
    } else if (day.isFuture) {
      fillColor = Colors.transparent;
      borderColor = scheme.outlineVariant.withValues(alpha: 0.5);
      iconChild = const SizedBox.shrink();
    } else {
      fillColor = scheme.surfaceContainer;
      borderColor = scheme.outlineVariant;
      iconChild = Container(
        width: sc.setWidth(5),
        height: sc.setWidth(5),
        decoration: BoxDecoration(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.45),
          shape: BoxShape.circle,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.label(
            day.isToday ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        AppSizedBox.h4,
        Transform.scale(
          scale: day.workedOut ? (0.65 + 0.35 * pop) : 1.0,
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: fillColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor,
                width: day.isToday ? 1.5 : AppSpacing.borderWidth,
              ),
            ),
            alignment: Alignment.center,
            child: iconChild,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(
    ColorScheme scheme,
    SizeConfig sc,
    StreakCelebrationData data,
  ) {
    final bestWord = data.longestStreak == 1 ? 'day' : 'days';
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.md),
              vertical: sc.setHeight(AppSpacing.sm),
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(
                sc.radius(AppSpacing.inputRadius),
              ),
              border: Border.all(
                color: scheme.outlineVariant,
                width: AppSpacing.borderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Best streak',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
                AppSizedBox.h2,
                Text(
                  '🏆 ${data.longestStreak} $bestWord',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.numberSmall(scheme.onSurface),
                ),
              ],
            ),
          ),
        ),
        AppSizedBox.w8,
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.md),
              vertical: sc.setHeight(AppSpacing.sm),
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(
                sc.radius(AppSpacing.inputRadius),
              ),
              border: Border.all(
                color: scheme.outlineVariant,
                width: AppSpacing.borderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This workout',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
                AppSizedBox.h2,
                Text(
                  _sessionSummaryText(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.numberSmall(scheme.onSurface),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StreakBurstPainter extends CustomPainter {
  _StreakBurstPainter({
    required this.sweepProgress,
    required this.burstProgress,
    required this.primaryColor,
    required this.successColor,
    required this.trackColor,
    required this.accentColor,
  });

  final double sweepProgress;
  final double burstProgress;
  final Color primaryColor;
  final Color successColor;
  final Color trackColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringRadius = (size.width / 2) - 10;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawCircle(center, ringRadius, trackPaint);

    if (sweepProgress > 0) {
      final sweepPaint = Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringRadius),
        -math.pi / 2,
        math.pi * 2 * sweepProgress,
        false,
        sweepPaint,
      );
    }

    if (burstProgress > 0 && burstProgress < 1.0) {
      final fade = (1.0 - burstProgress).clamp(0.0, 1.0);
      const count = 12;
      for (var i = 0; i < count; i++) {
        final angle = (math.pi * 2 / count) * i - math.pi / 2;
        final dist = ringRadius - 2 + (16 * burstProgress);
        final pos = Offset(
          center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist,
        );
        final color = i.isEven
            ? primaryColor
            : (i % 3 == 0 ? successColor : accentColor);
        final dotPaint = Paint()
          ..color = color.withValues(alpha: fade * 0.9)
          ..style = PaintingStyle.fill;
        final r = (i.isEven ? 3.2 : 2.2) * (1.0 - burstProgress * 0.35);
        canvas.drawCircle(pos, r, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_StreakBurstPainter oldDelegate) {
    return oldDelegate.sweepProgress != sweepProgress ||
        oldDelegate.burstProgress != burstProgress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.successColor != successColor ||
        oldDelegate.trackColor != trackColor;
  }
}
