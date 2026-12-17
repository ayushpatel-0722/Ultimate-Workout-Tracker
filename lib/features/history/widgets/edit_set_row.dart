import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/set_log.dart';

/// Editable set row in DayDetail edit mode with 48px inputs and swipe-to-delete.
class EditSetRow extends StatefulWidget {
  const EditSetRow({
    super.key,
    required this.setLog,
    required this.trackingType,
    required this.onChanged,
    required this.onDeleted,
    this.weightUnit = WeightUnit.kg,
  });

  final SetLog setLog;
  final TrackingType trackingType;
  final ValueChanged<SetLog> onChanged;
  final VoidCallback onDeleted;
  final WeightUnit weightUnit;

  @override
  State<EditSetRow> createState() => _EditSetRowState();
}

class _EditSetRowState extends State<EditSetRow> {
  late final TextEditingController _primaryController;
  late final TextEditingController _secondaryController;

  @override
  void initState() {
    super.initState();
    if (widget.trackingType.usesWeight) {
      _primaryController = TextEditingController(text: '${widget.setLog.reps}');
      final displayW = UnitConverter.toDisplay(
        widget.setLog.weightKg,
        widget.weightUnit,
      );
      _secondaryController = TextEditingController(
        text: displayW == displayW.roundToDouble()
            ? displayW.toInt().toString()
            : displayW.toStringAsFixed(2),
      );
    } else if (widget.trackingType == TrackingType.repsOnly) {
      _primaryController = TextEditingController(text: '${widget.setLog.reps}');
      _secondaryController = TextEditingController();
    } else {
      _primaryController = TextEditingController(
        text: '${widget.setLog.effectiveDurationSec}',
      );
      _secondaryController = TextEditingController(
        text: widget.setLog.effectiveDistanceKm > 0
            ? widget.setLog.effectiveDistanceKm.toStringAsFixed(2)
            : '',
      );
    }
  }

  @override
  void dispose() {
    _primaryController.dispose();
    _secondaryController.dispose();
    super.dispose();
  }

  void _emitUpdate() {
    if (widget.trackingType.usesWeight) {
      final reps = (int.tryParse(_primaryController.text.trim()) ?? 0).clamp(
        0,
        999,
      );
      final rawW = (double.tryParse(_secondaryController.text.trim()) ?? 0.0)
          .clamp(0.0, 999.9);
      final kg = UnitConverter.toStorageKg(rawW, widget.weightUnit);
      widget.onChanged(widget.setLog.copyWith(reps: reps, weightKg: kg));
    } else if (widget.trackingType == TrackingType.repsOnly) {
      final reps = (int.tryParse(_primaryController.text.trim()) ?? 0).clamp(
        0,
        999,
      );
      widget.onChanged(widget.setLog.copyWith(reps: reps));
    } else {
      final sec = (int.tryParse(_primaryController.text.trim()) ?? 0).clamp(
        0,
        18000, // <= 5:00:00
      );
      final km = (double.tryParse(_secondaryController.text.trim()) ?? 0.0)
          .clamp(0.0, 100.0);
      widget.onChanged(
        widget.setLog.copyWith(
          reps: sec,
          durationSec: sec,
          distanceM: km * 1000,
          weightKg: km,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey('edit_set_${widget.setLog.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onDeleted(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppDimens.space16),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onError),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: Text(
                widget.setLog.isWarmup ? 'W' : '${widget.setLog.setNumber}',
                style: AppTextStyles.numberLarge(scheme.onSurface)
                    .copyWith(fontSize: 14),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: AppDimens.minTapTarget,
                child: TextField(
                  controller: _primaryController,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  style: AppTextStyles.numberLarge(scheme.onSurface),
                  onChanged: (_) => _emitUpdate(),
                  decoration: InputDecoration(
                    hintText:
                        widget.trackingType.usesWeight ||
                            widget.trackingType == TrackingType.repsOnly
                        ? 'Reps'
                        : 'Sec',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ),
            ),
            if (widget.trackingType.usesWeight ||
                widget.trackingType.isCardio) ...[
              const SizedBox(width: AppDimens.space8),
              Expanded(
                child: SizedBox(
                  height: AppDimens.minTapTarget,
                  child: TextField(
                    controller: _secondaryController,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTextStyles.numberLarge(scheme.onSurface),
                    onChanged: (_) => _emitUpdate(),
                    decoration: InputDecoration(
                      hintText: widget.trackingType.usesWeight
                          ? (widget.weightUnit == WeightUnit.kg ? 'kg' : 'lb')
                          : 'km',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
