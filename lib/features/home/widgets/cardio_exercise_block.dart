import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/duration_format.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/features/home/bloc/home_state.dart';

/// Input and live timer block for single-block timed and cardio exercises
/// (`time`, `treadmill`, `elliptical`, `stair_climber`, 1-block `distance_time`).
class CardioExerciseBlock extends StatefulWidget {
  const CardioExerciseBlock({
    super.key,
    required this.item,
    required this.entry,
    this.isWorkoutRunning = true,
    required this.onToggleTimer,
    required this.onToggleDone,
    required this.onUpdateSet,
  });

  final HomeExerciseItem item;
  final HomeSetEntry entry;
  final bool isWorkoutRunning;
  final VoidCallback onToggleTimer;
  final VoidCallback onToggleDone;
  final void Function({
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
  }) onUpdateSet;

  @override
  State<CardioExerciseBlock> createState() => _CardioExerciseBlockState();
}

class _CardioExerciseBlockState extends State<CardioExerciseBlock> {
  late final TextEditingController _minutesCtrl;
  late final TextEditingController _distanceKmCtrl;
  late final TextEditingController _speedCtrl;
  late final TextEditingController _inclineCtrl;
  late final TextEditingController _levelCtrl;
  late final TextEditingController _floorsCtrl;
  late final TextEditingController _caloriesCtrl;

  final FocusNode _minutesFocus = FocusNode();
  final FocusNode _distanceFocus = FocusNode();
  final FocusNode _speedFocus = FocusNode();
  final FocusNode _inclineFocus = FocusNode();
  final FocusNode _levelFocus = FocusNode();
  final FocusNode _floorsFocus = FocusNode();
  final FocusNode _caloriesFocus = FocusNode();

  String _fmtMinutes(int? sec) {
    if (sec == null || sec <= 0) return '';
    final mins = sec / 60.0;
    return mins == mins.roundToDouble()
        ? mins.toInt().toString()
        : mins.toStringAsFixed(1);
  }

  String _fmtKm(double? meters) {
    if (meters == null || meters <= 0) return '';
    final km = meters / 1000.0;
    return km.toStringAsFixed(2);
  }

  String _fmtNum(num? v) {
    if (v == null || v <= 0) return '';
    if (v is double && v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _minutesCtrl = TextEditingController(text: _fmtMinutes(e.durationSec));
    _distanceKmCtrl = TextEditingController(text: _fmtKm(e.distanceM));
    _speedCtrl = TextEditingController(text: _fmtNum(e.speedKmh));
    _inclineCtrl = TextEditingController(text: _fmtNum(e.inclinePct));
    _levelCtrl = TextEditingController(text: _fmtNum(e.level));
    _floorsCtrl = TextEditingController(text: _fmtNum(e.floors));
    _caloriesCtrl = TextEditingController(text: _fmtNum(e.caloriesKcal));
  }

  @override
  void didUpdateWidget(covariant CardioExerciseBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    final e = widget.entry;
    final timerJustStopped = oldWidget.entry.isTimerRunning && !e.isTimerRunning;
    final timerTicked =
        e.isTimerRunning && oldWidget.entry.elapsedTimerSec != e.elapsedTimerSec;
    if ((!_minutesFocus.hasFocus || timerJustStopped || timerTicked) &&
        (oldWidget.entry.durationSec != e.durationSec || timerJustStopped)) {
      final next = _fmtMinutes(e.durationSec);
      if (_minutesCtrl.text != next) _minutesCtrl.text = next;
    }
    if (!_distanceFocus.hasFocus &&
        oldWidget.entry.distanceM != e.distanceM) {
      final next = _fmtKm(e.distanceM);
      if (_distanceKmCtrl.text != next) _distanceKmCtrl.text = next;
    }
    if (!_speedFocus.hasFocus && oldWidget.entry.speedKmh != e.speedKmh) {
      final next = _fmtNum(e.speedKmh);
      if (_speedCtrl.text != next) _speedCtrl.text = next;
    }
    if (!_inclineFocus.hasFocus &&
        oldWidget.entry.inclinePct != e.inclinePct) {
      final next = _fmtNum(e.inclinePct);
      if (_inclineCtrl.text != next) _inclineCtrl.text = next;
    }
    if (!_levelFocus.hasFocus && oldWidget.entry.level != e.level) {
      final next = _fmtNum(e.level);
      if (_levelCtrl.text != next) _levelCtrl.text = next;
    }
    if (!_floorsFocus.hasFocus && oldWidget.entry.floors != e.floors) {
      final next = _fmtNum(e.floors);
      if (_floorsCtrl.text != next) _floorsCtrl.text = next;
    }
    if (!_caloriesFocus.hasFocus &&
        oldWidget.entry.caloriesKcal != e.caloriesKcal) {
      final next = _fmtNum(e.caloriesKcal);
      if (_caloriesCtrl.text != next) _caloriesCtrl.text = next;
    }
  }

  @override
  void dispose() {
    super.dispose();
    _minutesCtrl.dispose();
    _distanceKmCtrl.dispose();
    _speedCtrl.dispose();
    _inclineCtrl.dispose();
    _levelCtrl.dispose();
    _floorsCtrl.dispose();
    _caloriesCtrl.dispose();
    _minutesFocus.dispose();
    _distanceFocus.dispose();
    _speedFocus.dispose();
    _inclineFocus.dispose();
    _levelFocus.dispose();
    _floorsFocus.dispose();
    _caloriesFocus.dispose();
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool enabled,
    required bool isDone,
    required String? hint,
    required bool decimal,
    required ValueChanged<String> onChanged,
    required ColorScheme scheme,
    required AppColorsExtension appColors,
    required SizeConfig sc,
  }) {
    final radius = BorderRadius.circular(sc.radius(AppSpacing.inputRadius));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label(scheme.onSurfaceVariant)),
        SizedBox(height: sc.setHeight(4)),
        SizedBox(
          height: sc.minTapTarget,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            textAlign: TextAlign.center,
            keyboardType: decimal
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.number,
            style: AppTextStyles.numberLarge(
              (enabled || isDone) ? scheme.onSurface : scheme.onSurfaceVariant,
            ).copyWith(fontSize: sc.setSp(15)),
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              filled: !enabled,
              fillColor: isDone
                  ? appColors.successContainer.withValues(alpha: 0.25)
                  : null,
              contentPadding: EdgeInsets.symmetric(
                horizontal: sc.setWidth(AppSpacing.xs),
                vertical: sc.setHeight(AppSpacing.md),
              ),
              border: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: scheme.outlineVariant,
                  width: AppSpacing.borderWidth,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(
                  color: scheme.outlineVariant,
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
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final sc = SizeConfig.instance;
    final type = widget.item.trackingType;
    final e = widget.entry;
    final running = e.isTimerRunning;
    final done = e.isCompleted;
    final canEdit = widget.isWorkoutRunning && !done;
    final targetSec = widget.item.defaultDurationSec;
    final activeSec = running || e.elapsedTimerSec > 0
        ? e.elapsedTimerSec
        : (e.durationSec ?? 0);

    final targetLabel = widget.item.targetText != null &&
            widget.item.targetText!.isNotEmpty
        ? 'Target: ${widget.item.targetText}'
        : null;

    final timeHint = _fmtMinutes(e.lastDurationSec ?? targetSec);
    final distHint = _fmtKm(
      e.lastDistanceM ?? widget.item.defaultDistanceM?.toDouble(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Live cardio timer banner
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: sc.setWidth(AppSpacing.md),
            vertical: sc.setHeight(AppSpacing.sm),
          ),
          decoration: BoxDecoration(
            color: done
                ? appColors.successContainer.withValues(alpha: 0.30)
                : (running
                    ? scheme.secondaryContainer
                    : scheme.surfaceContainerHigh),
            borderRadius: BorderRadius.circular(
              sc.radius(AppSpacing.inputRadius),
            ),
            border: Border.all(
              color: done
                  ? appColors.success
                  : (running ? scheme.primary : scheme.outlineVariant),
              width: AppSpacing.borderWidth,
            ),
          ),
          child: Row(
            children: [
              InkWell(
                customBorder: const CircleBorder(),
                onTap: canEdit
                    ? () {
                        FocusScope.of(context).unfocus();
                        widget.onToggleTimer();
                      }
                    : null,
                child: Container(
                  width: sc.setWidth(40),
                  height: sc.setWidth(40),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? scheme.surfaceContainerHighest
                        : (running ? scheme.primary : scheme.surfaceContainer),
                    border: Border.all(
                      color: done
                          ? appColors.success
                          : (canEdit
                              ? scheme.primary
                              : scheme.outlineVariant),
                      width: AppSpacing.borderWidth,
                    ),
                  ),
                  child: Icon(
                    running ? Icons.pause : Icons.play_arrow,
                    size: sc.setWidth(22),
                    color: done
                        ? appColors.success
                        : (running
                            ? scheme.onPrimary
                            : (canEdit
                                ? scheme.primary
                                : scheme.onSurfaceVariant)),
                  ),
                ),
              ),
              SizedBox(width: sc.setWidth(AppSpacing.md)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DurationFormat.formatTimerSeconds(activeSec),
                      style: AppTextStyles.numberLarge(
                        running ? scheme.onSecondaryContainer : scheme.onSurface,
                      ),
                    ),
                    if (targetLabel != null)
                      Text(
                        targetLabel,
                        style: AppTextStyles.smallBody(
                          scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              InkWell(
                customBorder: const CircleBorder(),
                onTap: canEdit
                    ? () {
                        FocusScope.of(context).unfocus();
                        widget.onToggleDone();
                      }
                    : null,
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
                            color: canEdit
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
                        : (canEdit ? scheme.primary : scheme.outlineVariant),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: sc.setHeight(AppSpacing.md)),
        // Fields tailored to tracking type
        Row(
          children: [
            Expanded(
              child: _buildField(
                label: 'TIME (MIN)',
                controller: _minutesCtrl,
                focusNode: _minutesFocus,
                enabled: canEdit,
                isDone: done,
                hint: timeHint.isEmpty ? 'min' : timeHint,
                decimal: true,
                onChanged: (v) {
                  final mins = double.tryParse(v);
                  widget.onUpdateSet(
                    durationSec: mins != null ? (mins * 60).round() : null,
                    clearDurationSec: mins == null,
                  );
                },
                scheme: scheme,
                appColors: appColors,
                sc: sc,
              ),
            ),
            if (type == TrackingType.treadmill ||
                type == TrackingType.distanceTime) ...[
              SizedBox(width: sc.setWidth(AppSpacing.sm)),
              Expanded(
                child: _buildField(
                  label: 'DIST (KM)',
                  controller: _distanceKmCtrl,
                  focusNode: _distanceFocus,
                  enabled: canEdit,
                  isDone: done,
                  hint: distHint.isEmpty ? 'km' : distHint,
                  decimal: true,
                  onChanged: (v) {
                    final km = double.tryParse(v);
                    widget.onUpdateSet(
                      distanceM: km != null ? km * 1000.0 : null,
                      clearDistanceM: km == null,
                    );
                  },
                  scheme: scheme,
                  appColors: appColors,
                  sc: sc,
                ),
              ),
            ],
            if (type == TrackingType.elliptical ||
                type == TrackingType.stairClimber) ...[
              SizedBox(width: sc.setWidth(AppSpacing.sm)),
              Expanded(
                child: _buildField(
                  label: 'LEVEL',
                  controller: _levelCtrl,
                  focusNode: _levelFocus,
                  enabled: canEdit,
                  isDone: done,
                  hint: 'lvl',
                  decimal: false,
                  onChanged: (v) {
                    final parsed = int.tryParse(v);
                    widget.onUpdateSet(level: parsed, clearLevel: parsed == null);
                  },
                  scheme: scheme,
                  appColors: appColors,
                  sc: sc,
                ),
              ),
            ],
          ],
        ),
        if (type == TrackingType.treadmill) ...[
          SizedBox(height: sc.setHeight(AppSpacing.sm)),
          Row(
            children: [
              Expanded(
                child: _buildField(
                  label: 'SPEED (KM/H)',
                  controller: _speedCtrl,
                  focusNode: _speedFocus,
                  enabled: canEdit,
                  isDone: done,
                  hint: 'km/h',
                  decimal: true,
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    widget.onUpdateSet(
                      speedKmh: parsed,
                      clearSpeedKmh: parsed == null,
                    );
                  },
                  scheme: scheme,
                  appColors: appColors,
                  sc: sc,
                ),
              ),
              SizedBox(width: sc.setWidth(AppSpacing.sm)),
              Expanded(
                child: _buildField(
                  label: 'INCLINE (%)',
                  controller: _inclineCtrl,
                  focusNode: _inclineFocus,
                  enabled: canEdit,
                  isDone: done,
                  hint: '%',
                  decimal: true,
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    widget.onUpdateSet(
                      inclinePct: parsed,
                      clearInclinePct: parsed == null,
                    );
                  },
                  scheme: scheme,
                  appColors: appColors,
                  sc: sc,
                ),
              ),
              SizedBox(width: sc.setWidth(AppSpacing.sm)),
              Expanded(
                child: _buildField(
                  label: 'KCAL',
                  controller: _caloriesCtrl,
                  focusNode: _caloriesFocus,
                  enabled: canEdit,
                  isDone: done,
                  hint: 'kcal',
                  decimal: false,
                  onChanged: (v) {
                    final parsed = int.tryParse(v);
                    widget.onUpdateSet(
                      caloriesKcal: parsed,
                      clearCaloriesKcal: parsed == null,
                    );
                  },
                  scheme: scheme,
                  appColors: appColors,
                  sc: sc,
                ),
              ),
            ],
          ),
        ] else if (type == TrackingType.elliptical ||
            type == TrackingType.stairClimber) ...[
          SizedBox(height: sc.setHeight(AppSpacing.sm)),
          Row(
            children: [
              if (type == TrackingType.stairClimber) ...[
                Expanded(
                  child: _buildField(
                    label: 'FLOORS',
                    controller: _floorsCtrl,
                    focusNode: _floorsFocus,
                    enabled: canEdit,
                    isDone: done,
                    hint: '0',
                    decimal: false,
                    onChanged: (v) {
                      final parsed = int.tryParse(v);
                      widget.onUpdateSet(
                        floors: parsed,
                        clearFloors: parsed == null,
                      );
                    },
                    scheme: scheme,
                    appColors: appColors,
                    sc: sc,
                  ),
                ),
                SizedBox(width: sc.setWidth(AppSpacing.sm)),
              ],
              Expanded(
                child: _buildField(
                  label: 'KCAL',
                  controller: _caloriesCtrl,
                  focusNode: _caloriesFocus,
                  enabled: canEdit,
                  isDone: done,
                  hint: 'kcal',
                  decimal: false,
                  onChanged: (v) {
                    final parsed = int.tryParse(v);
                    widget.onUpdateSet(
                      caloriesKcal: parsed,
                      clearCaloriesKcal: parsed == null,
                    );
                  },
                  scheme: scheme,
                  appColors: appColors,
                  sc: sc,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
