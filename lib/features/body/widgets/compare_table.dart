import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_state.dart';
import 'package:ultimateworkouttracker/features/body/widgets/metric_tile.dart';

class CompareTable extends StatefulWidget {
  const CompareTable({
    super.key,
    required this.groups,
    required this.notMeasuredInBoth,
    required this.weightUnit,
    required this.heightUnit,
  });

  final List<CompareGroup> groups;
  final List<CompareRow> notMeasuredInBoth;
  final WeightUnit weightUnit;
  final HeightUnit heightUnit;

  @override
  State<CompareTable> createState() => _CompareTableState();
}

class _CompareTableState extends State<CompareTable> {
  final ValueNotifier<bool> _showNotBothNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _showNotBothNotifier.dispose();
    super.dispose();
  }

  String _fmtVal(CompareRow r, double? v) {
    if (v == null) return '—';
    final m = r.metric;
    if (m != null && m.baseUnit == 'kg') {
      return UnitConverter.toDisplay(v, widget.weightUnit).toStringAsFixed(1);
    }
    if (m != null && m.baseUnit == 'cm') {
      return UnitConverter.toDisplayLength(
        v,
        widget.heightUnit,
      ).toStringAsFixed(1);
    }
    if (r.isPercentage) return '${v.toStringAsFixed(1)}%';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
  }

  String _fmtChg(CompareRow r) {
    if (r.customChgText != null) return r.customChgText!;
    final d = r.delta;
    if (d == null) return '—';
    final m = r.metric;
    double disp = d;
    if (m != null && m.baseUnit == 'kg') {
      disp = UnitConverter.toDisplay(d, widget.weightUnit);
    } else if (m != null && m.baseUnit == 'cm') {
      disp = UnitConverter.toDisplayLength(d, widget.heightUnit);
    }
    final sign = disp > 0 ? '+' : (disp < 0 ? '−' : '');
    if (r.isPercentage) return '$sign${disp.abs().toStringAsFixed(1)} pts';
    return '$sign${disp.abs().toStringAsFixed(1)}';
  }

  String _fmtPct(CompareRow r) {
    if (r.isPercentage || r.pctChange == null) return '—';
    final p = r.pctChange!;
    final sign = p > 0 ? '+' : (p < 0 ? '−' : '');
    return '$sign${p.abs().toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimens.space16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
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
                    flex: 3,
                    child: Text(
                      'VALUE',
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'A',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'B',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'CHG',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '%',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.label(scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.space8),
              for (final group in widget.groups) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Text(
                    group.title,
                    style: AppTextStyles.label(scheme.onSurfaceVariant)
                        .copyWith(fontSize: 11, letterSpacing: 0.7),
                  ),
                ),
                for (final r in group.rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            r.label,
                            style: AppTextStyles.smallBody(scheme.onSurface),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            _fmtVal(r, r.aValue),
                            textAlign: TextAlign.right,
                            style: AppTextStyles.numberSmall(
                              scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            _fmtVal(r, r.bValue),
                            textAlign: TextAlign.right,
                            style: AppTextStyles.numberSmall(scheme.onSurface),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            _fmtChg(r),
                            textAlign: TextAlign.right,
                            style: AppTextStyles.numberSmall(
                              colorForChangeTone(context, r.tone),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            _fmtPct(r),
                            textAlign: TextAlign.right,
                            style: AppTextStyles.numberSmall(
                              colorForChangeTone(context, r.tone),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (widget.notMeasuredInBoth.isNotEmpty) ...[
          const SizedBox(height: AppDimens.space12),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(
                color: scheme.outlineVariant,
                width: AppDimens.borderWidth,
              ),
            ),
            child: ValueListenableBuilder<bool>(
              valueListenable: _showNotBothNotifier,
              builder: (context, showNotBoth, _) => Column(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                    onTap: () => _showNotBothNotifier.value = !showNotBoth,
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimens.space16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'NOT MEASURED IN BOTH',
                            style: AppTextStyles.label(scheme.onSurfaceVariant)
                                .copyWith(fontSize: 11, letterSpacing: 0.7),
                          ),
                          Icon(
                            showNotBoth
                                ? Icons.keyboard_arrow_up_outlined
                                : Icons.keyboard_arrow_down_outlined,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedCrossFade(
                    duration: AppDimens.accordionDuration,
                    crossFadeState: showNotBoth
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.space16,
                        0,
                        AppDimens.space16,
                        AppDimens.space16,
                      ),
                      child: Column(
                        children: [
                          for (final r in widget.notMeasuredInBoth)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      r.label,
                                      style: AppTextStyles.smallBody(
                                        scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      _fmtVal(r, r.aValue),
                                      textAlign: TextAlign.right,
                                      style: AppTextStyles.numberSmall(
                                        scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      _fmtVal(r, r.bValue),
                                      textAlign: TextAlign.right,
                                      style: AppTextStyles.numberSmall(
                                        scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    secondChild: const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
