import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';
import 'package:ultimateworkouttracker/features/home/widgets/cardio_exercise_block.dart';
import 'package:ultimateworkouttracker/features/home/widgets/rest_timer_strip.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

typedef UpdateSetCallback = void Function(
  int setNum, {
  int? reps,
  bool clearReps,
  double? weightKg,
  bool clearWeightKg,
  int? durationSec,
  bool clearDurationSec,
  double? distanceM,
  bool clearDistanceM,
  double? speedKmh,
  bool clearSpeedKmh,
  double? inclinePct,
  bool clearInclinePct,
  int? caloriesKcal,
  bool clearCaloriesKcal,
  int? level,
  bool clearLevel,
  int? floors,
  bool clearFloors,
});

class ActiveExerciseCard extends StatefulWidget {
  const ActiveExerciseCard({
    super.key,
    required this.item,
    required this.showRestStrip,
    required this.restRemainingSeconds,
    this.weightUnit = WeightUnit.kg,
    this.isWorkoutRunning = true,
    this.onStartWorkout,
    required this.onCollapse,
    required this.onToggleSet,
    this.onToggleSetTimer,
    required this.onUpdateSet,
    required this.onAddSet,
    this.onRemoveSet,
    this.onRemoveExercise,
    required this.onDone,
    required this.onAddRest15,
    required this.onSkipRest,
  });

  final HomeExerciseItem item;
  final bool showRestStrip;
  final int restRemainingSeconds;
  final WeightUnit weightUnit;
  final bool isWorkoutRunning;
  final VoidCallback? onStartWorkout;
  final VoidCallback onCollapse;
  final ValueChanged<int> onToggleSet;
  final ValueChanged<int>? onToggleSetTimer;
  final UpdateSetCallback onUpdateSet;
  final VoidCallback onAddSet;
  final ValueChanged<int>? onRemoveSet;
  final VoidCallback? onRemoveExercise;
  final VoidCallback onDone;
  final VoidCallback onAddRest15;
  final VoidCallback onSkipRest;

  @override
  State<ActiveExerciseCard> createState() => _ActiveExerciseCardState();
}

class _ActiveExerciseCardState extends State<ActiveExerciseCard> {
  final Map<int, FocusNode> _primaryFocus = {};
  final Map<int, FocusNode> _secondaryFocus = {};
  bool _pendingFocusAdvance = false;

  bool get _isSingleBlockCardio {
    final type = widget.item.trackingType;
    if (type == TrackingType.time ||
        type == TrackingType.treadmill ||
        type == TrackingType.elliptical ||
        type == TrackingType.stairClimber) {
      return true;
    }
    // Single-block cardio distance+time (e.g. Outdoor Running/Cycling/Swimming)
    if (type == TrackingType.distanceTime &&
        widget.item.sets.length == 1 &&
        (widget.item.defaultDistanceM == null ||
            widget.item.defaultDistanceM! >= 500)) {
      return true;
    }
    return false;
  }

  @override
  void didUpdateWidget(covariant ActiveExerciseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_pendingFocusAdvance) return;
    final oldStep =
        oldWidget.item.sets.where((s) => !s.isCompleted).firstOrNull?.setNumber;
    final newStep =
        widget.item.sets.where((s) => !s.isCompleted).firstOrNull?.setNumber;
    if (newStep != oldStep) {
      _pendingFocusAdvance = false;
      final hadKeyboardFocus =
          _primaryFocus.values.any((n) => n.hasFocus) ||
          _secondaryFocus.values.any((n) => n.hasFocus);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (newStep != null && hadKeyboardFocus) {
          _primaryNode(newStep).requestFocus();
        } else {
          FocusScope.of(context).unfocus();
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    for (final node in _primaryFocus.values) {
      node.dispose();
    }
    for (final node in _secondaryFocus.values) {
      node.dispose();
    }
  }

  FocusNode _primaryNode(int setNumber) =>
      _primaryFocus.putIfAbsent(setNumber, FocusNode.new);

  FocusNode _secondaryNode(int setNumber) =>
      _secondaryFocus.putIfAbsent(setNumber, FocusNode.new);

  void _focusNextSet(int currentSetNumber) {
    final sets = widget.item.sets;
    final currentStep =
        sets.where((s) => !s.isCompleted).firstOrNull?.setNumber;
    final idx = sets.indexWhere((s) => s.setNumber == currentSetNumber);
    if (idx != -1 && idx + 1 < sets.length) {
      final next = sets[idx + 1];
      if (next.isCompleted || next.setNumber == currentStep) {
        _primaryNode(next.setNumber).requestFocus();
        return;
      }
    }
    FocusScope.of(context).unfocus();
  }

  String _fmtNumber(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final sets = widget.item.sets;
    final hasExtraSets = sets.any((s) => s.isExtra);
    final allSetsCompleted = sets.isNotEmpty && sets.every((s) => s.isCompleted);
    final canMarkDone = widget.isWorkoutRunning && allSetsCompleted;
    final currentSetNumber =
        sets.where((s) => !s.isCompleted).firstOrNull?.setNumber;
    final isCardioBlock = _isSingleBlockCardio;

    return AppCard(
      borderColor:
          widget.isWorkoutRunning ? scheme.primary : scheme.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, scheme),
          if (!widget.isWorkoutRunning) ...[
            AppSizedBox.h12,
            _buildReadOnlyLockBanner(context, scheme),
          ],
          AppSizedBox.h12,
          if (isCardioBlock && sets.isNotEmpty) ...[
            CardioExerciseBlock(
              item: widget.item,
              entry: sets.first,
              isWorkoutRunning: widget.isWorkoutRunning,
              onToggleTimer: () =>
                  widget.onToggleSetTimer?.call(sets.first.setNumber),
              onToggleDone: () => widget.onToggleSet(sets.first.setNumber),
              onUpdateSet: ({
                durationSec,
                clearDurationSec = false,
                distanceM,
                clearDistanceM = false,
                speedKmh,
                clearSpeedKmh = false,
                inclinePct,
                clearInclinePct = false,
                caloriesKcal,
                clearCaloriesKcal = false,
                level,
                clearLevel = false,
                floors,
                clearFloors = false,
              }) =>
                  widget.onUpdateSet(
                sets.first.setNumber,
                durationSec: durationSec,
                clearDurationSec: clearDurationSec,
                distanceM: distanceM,
                clearDistanceM: clearDistanceM,
                speedKmh: speedKmh,
                clearSpeedKmh: clearSpeedKmh,
                inclinePct: inclinePct,
                clearInclinePct: clearInclinePct,
                caloriesKcal: caloriesKcal,
                clearCaloriesKcal: clearCaloriesKcal,
                level: level,
                clearLevel: clearLevel,
                floors: floors,
                clearFloors: clearFloors,
              ),
            ),
          ] else ...[
            _buildTableHeader(scheme, l10n, hasExtraSets: hasExtraSets),
            AppSizedBox.h8,
            for (final setEntry in sets) ...[
              _SetRow(
                entry: setEntry,
                trackingType: widget.item.trackingType,
                defaultDurationSec: widget.item.defaultDurationSec,
                defaultDistanceM: widget.item.defaultDistanceM,
                weightUnit: widget.weightUnit,
                isWorkoutRunning: widget.isWorkoutRunning,
                isCurrentStep: setEntry.setNumber == currentSetNumber,
                hasExtraColumn: hasExtraSets,
                primaryFocusNode: _primaryNode(setEntry.setNumber),
                secondaryFocusNode: _secondaryNode(setEntry.setNumber),
                fmtNumber: _fmtNumber,
                onPrimarySubmitted: () {
                  if (widget.item.trackingType.usesWeight ||
                      widget.item.trackingType == TrackingType.distanceTime) {
                    _secondaryNode(setEntry.setNumber).requestFocus();
                  } else {
                    _focusNextSet(setEntry.setNumber);
                  }
                },
                onSecondarySubmitted: () => _focusNextSet(setEntry.setNumber),
                onToggle: () {
                  if (!setEntry.isCompleted) {
                    _pendingFocusAdvance = true;
                  }
                  widget.onToggleSet(setEntry.setNumber);
                },
                onToggleTimer: () =>
                    widget.onToggleSetTimer?.call(setEntry.setNumber),
                onRemove: widget.isWorkoutRunning &&
                        setEntry.isExtra &&
                        !setEntry.isCompleted &&
                        widget.onRemoveSet != null
                    ? () => widget.onRemoveSet!(setEntry.setNumber)
                    : null,
                onUpdateSet: ({
                  reps,
                  clearReps = false,
                  weightKg,
                  clearWeightKg = false,
                  durationSec,
                  clearDurationSec = false,
                  distanceM,
                  clearDistanceM = false,
                }) =>
                    widget.onUpdateSet(
                  setEntry.setNumber,
                  reps: reps,
                  clearReps: clearReps,
                  weightKg: weightKg,
                  clearWeightKg: clearWeightKg,
                  durationSec: durationSec,
                  clearDurationSec: clearDurationSec,
                  distanceM: distanceM,
                  clearDistanceM: clearDistanceM,
                ),
              ),
              AppSizedBox.h4,
            ],
          ],
          if (widget.showRestStrip) ...[
            AppSizedBox.h4,
            RestTimerStrip(
              remainingSeconds: widget.restRemainingSeconds,
              onAdd15: widget.onAddRest15,
              onSkip: widget.onSkipRest,
            ),
          ],
          AppSizedBox.h12,
          Row(
            mainAxisAlignment: isCardioBlock
                ? MainAxisAlignment.end
                : MainAxisAlignment.spaceBetween,
            children: [
              if (!isCardioBlock)
                AppButtonText(
                  label: l10n.homeAddSet,
                  icon: Icons.add,
                  onPressed: widget.isWorkoutRunning ? widget.onAddSet : null,
                ),
              AppButtonPrimary(
                label: l10n.commonDone,
                expand: false,
                onPressed: canMarkDone ? widget.onDone : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyLockBanner(BuildContext context, ColorScheme scheme) {
    final sc = SizeConfig.instance;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.md),
        vertical: sc.setHeight(AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
        border: Border.all(
          color: scheme.outlineVariant,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lock_outline,
            size: sc.setWidth(18),
            color: scheme.primary,
          ),
          AppSizedBox.w8,
          Expanded(
            child: Text(
              'Start the workout timer to log sets',
              style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
            ),
          ),
          if (widget.onStartWorkout != null) ...[
            AppSizedBox.w8,
            AppButtonText(
              label: 'Start',
              onPressed: widget.onStartWorkout,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme scheme) {
    final completedSets =
        widget.item.sets.where((s) => s.isCompleted).length;
    final totalSets = widget.item.sets.length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: SizeConfig.instance.setWidth(6),
                runSpacing: SizeConfig.instance.setHeight(6),
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    widget.item.name,
                    style: AppTextStyles.title(scheme.onSurface),
                  ),
                  if (widget.item.category.isNotEmpty)
                    AppChip(
                      label: widget.item.category,
                      useSecondaryContainer: true,
                    ),
                  if (widget.item.equipment != null)
                    AppChip(
                      label: widget.item.equipment!,
                      useSecondaryContainer: true,
                    ),
                  if (!_isSingleBlockCardio)
                    AppChip(
                      label: '$completedSets/$totalSets sets',
                      isOutlined: completedSets > 0,
                    ),
                  if (!_isSingleBlockCardio &&
                      totalSets > 0 &&
                      completedSets == totalSets)
                    Text(
                      'All sets complete',
                      style: AppTextStyles.label(
                        context.appColors.success,
                      ),
                    ),
                  if (widget.item.targetText != null &&
                      widget.item.targetText!.isNotEmpty &&
                      (widget.item.trackingType == TrackingType.setsTime ||
                          widget.item.trackingType == TrackingType.time ||
                          widget.item.trackingType.isCardio))
                    AppChip(
                      label: 'Target: ${widget.item.targetText}',
                      isOutlined: true,
                    ),
                ],
              ),
              AppSizedBox.h4,
              Wrap(
                spacing: SizeConfig.instance.setWidth(AppSpacing.sm),
                runSpacing: SizeConfig.instance.setHeight(AppSpacing.xs),
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    widget.item.lastSummary,
                    style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
                  ),
                  if (widget.item.hintPill != null)
                    AppChip(label: widget.item.hintPill!, isOutlined: true),
                ],
              ),
            ],
          ),
        ),
        if (widget.item.canRemoveExtra && widget.onRemoveExercise != null)
          AppIconButton(
            icon: Icons.delete_outline,
            tooltip: 'Remove ${widget.item.name}',
            color: scheme.error,
            onPressed: widget.onRemoveExercise,
          ),
        AppIconButton(
          icon: Icons.keyboard_arrow_up_outlined,
          tooltip: 'Collapse ${widget.item.name}',
          color: scheme.onSurfaceVariant,
          onPressed: widget.onCollapse,
        ),
      ],
    );
  }

  Widget _buildTableHeader(
    ColorScheme scheme,
    AppLocalizations l10n, {
    required bool hasExtraSets,
  }) {
    final sc = SizeConfig.instance;
    final type = widget.item.trackingType;
    final weightLabel = widget.weightUnit == WeightUnit.kg ? l10n.homeKgHeader : 'LB';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sc.setWidth(AppSpacing.xs)),
      child: Row(
        children: [
          SizedBox(
            width: sc.setWidth(24),
            child: Text(
              l10n.homeSetHeader,
              style: AppTextStyles.label(scheme.onSurfaceVariant),
            ),
          ),
          SizedBox(
            width: sc.setWidth(hasExtraSets ? 54 : 62),
            child: Text(
              l10n.homeLastTimeHeader,
              style: AppTextStyles.label(scheme.onSurfaceVariant),
            ),
          ),
          if (type == TrackingType.setsTime) ...[
            Expanded(
              child: Center(
                child: Text(
                  'SEC',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
            ),
            AppSizedBox.w8,
            Expanded(
              child: Center(
                child: Text(
                  'TIMER',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
            ),
          ] else if (type == TrackingType.distanceTime) ...[
            Expanded(
              child: Center(
                child: Text(
                  'DIST (M)',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
            ),
            AppSizedBox.w8,
            Expanded(
              child: Center(
                child: Text(
                  'SEC',
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
            ),
          ] else ...[
            Expanded(
              child: Center(
                child: Text(
                  l10n.homeRepsHeader,
                  style: AppTextStyles.label(scheme.onSurfaceVariant),
                ),
              ),
            ),
            if (type.usesWeight) ...[
              AppSizedBox.w8,
              Expanded(
                child: Center(
                  child: Text(
                    weightLabel,
                    style: AppTextStyles.label(scheme.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          ],
          SizedBox(width: sc.minTapTarget),
          if (hasExtraSets) SizedBox(width: sc.setWidth(36)),
        ],
      ),
    );
  }
}

class _SetRow extends StatefulWidget {
  const _SetRow({
    required this.entry,
    required this.trackingType,
    this.defaultDurationSec,
    this.defaultDistanceM,
    required this.weightUnit,
    required this.isWorkoutRunning,
    required this.isCurrentStep,
    required this.hasExtraColumn,
    required this.primaryFocusNode,
    required this.secondaryFocusNode,
    required this.fmtNumber,
    required this.onPrimarySubmitted,
    required this.onSecondarySubmitted,
    required this.onToggle,
    required this.onToggleTimer,
    this.onRemove,
    required this.onUpdateSet,
  });

  final HomeSetEntry entry;
  final TrackingType trackingType;
  final int? defaultDurationSec;
  final int? defaultDistanceM;
  final WeightUnit weightUnit;
  final bool isWorkoutRunning;
  final bool isCurrentStep;
  final bool hasExtraColumn;
  final FocusNode primaryFocusNode;
  final FocusNode secondaryFocusNode;
  final String Function(double) fmtNumber;
  final VoidCallback onPrimarySubmitted;
  final VoidCallback onSecondarySubmitted;
  final VoidCallback onToggle;
  final VoidCallback onToggleTimer;
  final VoidCallback? onRemove;
  final void Function({
    int? reps,
    bool clearReps,
    double? weightKg,
    bool clearWeightKg,
    int? durationSec,
    bool clearDurationSec,
    double? distanceM,
    bool clearDistanceM,
  }) onUpdateSet;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late final TextEditingController _primaryCtrl;
  late final TextEditingController _secondaryCtrl;

  String _initialPrimary() {
    final e = widget.entry;
    return switch (widget.trackingType) {
      TrackingType.setsTime => e.durationSec?.toString() ?? '',
      TrackingType.distanceTime =>
        e.distanceM != null ? widget.fmtNumber(e.distanceM!) : '',
      _ => e.reps?.toString() ?? '',
    };
  }

  String _initialSecondary() {
    final e = widget.entry;
    if (widget.trackingType == TrackingType.distanceTime) {
      return e.durationSec?.toString() ?? '';
    }
    if (widget.trackingType.usesWeight && e.weightKg != null) {
      final disp = UnitConverter.toDisplay(e.weightKg!, widget.weightUnit);
      return widget.fmtNumber(disp);
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    _primaryCtrl = TextEditingController(text: _initialPrimary());
    _secondaryCtrl = TextEditingController(text: _initialSecondary());
  }

  @override
  void didUpdateWidget(covariant _SetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final timerJustStopped =
        oldWidget.entry.isTimerRunning && !widget.entry.isTimerRunning;
    final timerTicked = widget.entry.isTimerRunning &&
        oldWidget.entry.elapsedTimerSec != widget.entry.elapsedTimerSec;
    final nextPrimary = _initialPrimary();
    if ((!widget.primaryFocusNode.hasFocus || timerJustStopped || timerTicked) &&
        (oldWidget.entry != widget.entry) &&
        _primaryCtrl.text != nextPrimary) {
      _primaryCtrl.text = nextPrimary;
    }
    final nextSecondary = _initialSecondary();
    if (!widget.secondaryFocusNode.hasFocus &&
        (oldWidget.entry != widget.entry ||
            oldWidget.weightUnit != widget.weightUnit) &&
        _secondaryCtrl.text != nextSecondary) {
      _secondaryCtrl.text = nextSecondary;
    }
  }

  @override
  void dispose() {
    super.dispose();
    _primaryCtrl.dispose();
    _secondaryCtrl.dispose();
  }

  String _lastTimeLabel() {
    final e = widget.entry;
    return switch (widget.trackingType) {
      TrackingType.setsTime => e.lastDurationSec != null
          ? DurationFormat.formatCompactSeconds(e.lastDurationSec!)
          : (widget.defaultDurationSec != null
              ? '${widget.defaultDurationSec} s'
              : '—'),
      TrackingType.distanceTime => e.lastDistanceM != null
          ? '${widget.fmtNumber(e.lastDistanceM!)} m'
          : (widget.defaultDistanceM != null
              ? '${widget.defaultDistanceM} m'
              : '—'),
      TrackingType.repsOnly =>
        e.lastReps != null ? '${e.lastReps} r' : '—',
      _ => (e.lastReps != null && e.lastWeightKg != null)
          ? '${e.lastReps} × ${widget.fmtNumber(UnitConverter.toDisplay(e.lastWeightKg!, widget.weightUnit))}'
          : '—',
    };
  }

  Widget _buildInput({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool enabled,
    required bool isDone,
    required String? hintText,
    required bool decimal,
    required TextInputAction textInputAction,
    required VoidCallback onSubmitted,
    required ValueChanged<String> onChanged,
    required ColorScheme scheme,
    required AppColorsExtension appColors,
    required SizeConfig sc,
  }) {
    final radius = BorderRadius.circular(sc.radius(AppSpacing.inputRadius));
    return SizedBox(
      height: sc.minTapTarget,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        textAlign: TextAlign.center,
        keyboardType: decimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.number,
        textInputAction: textInputAction,
        onSubmitted: (_) => onSubmitted(),
        maxLines: 1,
        style: AppTextStyles.numberLarge(
          (enabled || isDone) ? scheme.onSurface : scheme.onSurfaceVariant,
        ).copyWith(fontSize: sc.setSp(15)),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          isDense: true,
          filled: !enabled,
          fillColor: isDone
              ? appColors.successContainer.withValues(alpha: 0.25)
              : (!enabled
                  ? scheme.surfaceContainerLowest.withValues(alpha: 0.35)
                  : null),
          contentPadding: EdgeInsets.symmetric(
            horizontal: sc.setWidth(AppSpacing.xs),
            vertical: sc.setHeight(AppSpacing.md),
          ),
          border: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: widget.isCurrentStep
                  ? scheme.primary.withValues(alpha: 0.5)
                  : scheme.outlineVariant,
              width: AppSpacing.borderWidth,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: widget.isCurrentStep
                  ? scheme.primary.withValues(alpha: 0.5)
                  : scheme.outlineVariant,
              width: AppSpacing.borderWidth,
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: isDone
                  ? appColors.success.withValues(alpha: 0.55)
                  : scheme.outlineVariant.withValues(alpha: 0.45),
              width: AppSpacing.borderWidth,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(
              color: scheme.primary,
              width: AppSpacing.borderWidth,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSetTimerButton({
    required bool enabled,
    required ColorScheme scheme,
    required AppColorsExtension appColors,
    required SizeConfig sc,
  }) {
    final e = widget.entry;
    final running = e.isTimerRunning;
    final label = DurationFormat.formatCompactSeconds(e.elapsedTimerSec);

    return SizedBox(
      height: sc.minTapTarget,
      child: InkWell(
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
        onTap: enabled
            ? () {
                FocusScope.of(context).unfocus();
                widget.onToggleTimer();
              }
            : null,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: sc.setWidth(AppSpacing.xs)),
          decoration: BoxDecoration(
            color: running
                ? scheme.secondaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(
              sc.radius(AppSpacing.inputRadius),
            ),
            border: Border.all(
              color: running
                  ? scheme.primary
                  : (e.isCompleted ? appColors.success : scheme.outlineVariant),
              width: AppSpacing.borderWidth,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                running ? Icons.pause : Icons.play_arrow,
                size: sc.setWidth(18),
                color: running
                    ? scheme.primary
                    : (enabled ? scheme.onSurface : scheme.onSurfaceVariant),
              ),
              AppSizedBox.w4,
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.numberSmall(
                    running
                        ? scheme.onSecondaryContainer
                        : scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final done = widget.entry.isCompleted;
    final isEnabled = widget.isWorkoutRunning && !done && widget.isCurrentStep;
    final isActiveStep = widget.isWorkoutRunning && widget.isCurrentStep;
    final type = widget.trackingType;

    final primaryHint = switch (type) {
      TrackingType.setsTime =>
        (widget.entry.lastDurationSec ?? widget.defaultDurationSec)
            ?.toString(),
      TrackingType.distanceTime =>
        (widget.entry.lastDistanceM ?? widget.defaultDistanceM) != null
            ? widget.fmtNumber(
                widget.entry.lastDistanceM ??
                    widget.defaultDistanceM!.toDouble(),
              )
            : null,
      _ => widget.entry.lastReps?.toString(),
    };

    final secondaryHint = type == TrackingType.distanceTime
        ? widget.entry.lastDurationSec?.toString()
        : (widget.entry.lastWeightKg != null
            ? widget.fmtNumber(
                UnitConverter.toDisplay(
                  widget.entry.lastWeightKg!,
                  widget.weightUnit,
                ),
              )
            : null);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.xs),
        vertical: sc.setHeight(AppSpacing.xs),
      ),
      decoration: BoxDecoration(
        color: done
            ? appColors.successContainer.withValues(alpha: 0.30)
            : (isActiveStep
                ? scheme.surfaceContainerHigh.withValues(alpha: 0.45)
                : scheme.surface.withValues(alpha: 0)),
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.inputRadius)),
      ),
      child: Row(
        children: [
          Expanded(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: (done || isActiveStep) ? 1.0 : 0.45,
              child: Row(
                children: [
                  SizedBox(
                    width: sc.setWidth(24),
                    child: Text(
                      '${widget.entry.setNumber}',
                      style: AppTextStyles.numberLarge(
                        done
                            ? appColors.success
                            : (isActiveStep
                                ? scheme.primary
                                : scheme.onSurface),
                      ).copyWith(fontSize: sc.setSp(14)),
                    ),
                  ),
                  SizedBox(
                    width: sc.setWidth(widget.hasExtraColumn ? 54 : 62),
                    child: Text(
                      _lastTimeLabel(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    child: _buildInput(
                      controller: _primaryCtrl,
                      focusNode: widget.primaryFocusNode,
                      enabled: isEnabled,
                      isDone: done,
                      hintText: primaryHint,
                      decimal: type == TrackingType.distanceTime,
                      textInputAction: (type.usesWeight ||
                              type == TrackingType.distanceTime)
                          ? TextInputAction.next
                          : TextInputAction.done,
                      onSubmitted: widget.onPrimarySubmitted,
                      onChanged: (v) {
                        if (type == TrackingType.setsTime) {
                          final parsed = int.tryParse(v);
                          widget.onUpdateSet(
                            durationSec: parsed,
                            clearDurationSec: parsed == null,
                          );
                        } else if (type == TrackingType.distanceTime) {
                          final parsed = double.tryParse(v);
                          widget.onUpdateSet(
                            distanceM: parsed,
                            clearDistanceM: parsed == null,
                          );
                        } else {
                          final parsed = int.tryParse(v);
                          widget.onUpdateSet(
                            reps: parsed,
                            clearReps: parsed == null,
                          );
                        }
                      },
                      scheme: scheme,
                      appColors: appColors,
                      sc: sc,
                    ),
                  ),
                  if (type == TrackingType.setsTime) ...[
                    AppSizedBox.w8,
                    Expanded(
                      child: _buildSetTimerButton(
                        enabled: isEnabled,
                        scheme: scheme,
                        appColors: appColors,
                        sc: sc,
                      ),
                    ),
                  ] else if (type == TrackingType.distanceTime) ...[
                    AppSizedBox.w8,
                    Expanded(
                      child: _buildInput(
                        controller: _secondaryCtrl,
                        focusNode: widget.secondaryFocusNode,
                        enabled: isEnabled,
                        isDone: done,
                        hintText: secondaryHint,
                        decimal: false,
                        textInputAction: TextInputAction.done,
                        onSubmitted: widget.onSecondarySubmitted,
                        onChanged: (v) {
                          final parsed = int.tryParse(v);
                          widget.onUpdateSet(
                            durationSec: parsed,
                            clearDurationSec: parsed == null,
                          );
                        },
                        scheme: scheme,
                        appColors: appColors,
                        sc: sc,
                      ),
                    ),
                  ] else if (type.usesWeight) ...[
                    AppSizedBox.w8,
                    Expanded(
                      child: _buildInput(
                        controller: _secondaryCtrl,
                        focusNode: widget.secondaryFocusNode,
                        enabled: isEnabled,
                        isDone: done,
                        hintText: secondaryHint,
                        decimal: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: widget.onSecondarySubmitted,
                        onChanged: (v) {
                          final val = double.tryParse(v);
                          widget.onUpdateSet(
                            weightKg: val != null
                                ? UnitConverter.toStorageKg(
                                    val,
                                    widget.weightUnit,
                                  )
                                : null,
                            clearWeightKg: val == null,
                          );
                        },
                        scheme: scheme,
                        appColors: appColors,
                        sc: sc,
                      ),
                    ),
                  ],
                  SizedBox(
                    width: sc.minTapTarget,
                    height: sc.minTapTarget,
                    child: Center(
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: isEnabled ? widget.onToggle : null,
                        child: Container(
                          width: sc.setWidth(40),
                          height: sc.setWidth(40),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done
                                ? appColors.success
                                : scheme.surface.withValues(alpha: 0),
                            border: done
                                ? null
                                : Border.all(
                                    color: isActiveStep
                                        ? scheme.primary
                                        : scheme.outlineVariant,
                                    width: AppSpacing.borderWidth,
                                  ),
                          ),
                          child: Icon(
                            Icons.check,
                            size: sc.setWidth(20),
                            color: done
                                ? scheme.surface
                                : (isEnabled
                                    ? scheme.outline
                                    : scheme.outline.withValues(alpha: 0.45)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.hasExtraColumn)
            SizedBox(
              width: sc.setWidth(36),
              height: sc.minTapTarget,
              child: widget.onRemove != null
                  ? Semantics(
                      button: true,
                      label: 'Remove set ${widget.entry.setNumber}',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: widget.onRemove,
                        child: Center(
                          child: Icon(
                            Icons.delete_outline,
                            size: sc.setWidth(20),
                            color: scheme.error,
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}
