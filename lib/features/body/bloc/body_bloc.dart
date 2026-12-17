import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/data/models/exercise_stats.dart';
import 'package:ultimateworkouttracker/data/repositories/body_repository.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_event.dart';
import 'package:ultimateworkouttracker/features/body/bloc/body_state.dart';

class BodyBloc extends Bloc<BodyEvent, BodyState> {
  BodyBloc({required BodyRepository bodyRepository})
    : _repo = bodyRepository,
      super(const BodyLoading()) {
    on<LoadBody>(_onLoad);
    on<AddMeasurement>(_onAdd);
    on<UpdateMeasurement>(_onUpdate);
    on<DeleteMeasurement>(_onDelete);
    on<ChangeChartMetric>(_onChangeMetric);
    on<ChangeChartRange>(_onChangeRange);
    on<ToggleSelectMode>(_onToggleSelectMode);
    on<ToggleSelect>(_onToggleSelect);
  }

  final BodyRepository _repo;
  BodyMetric _chartMetric = BodyMetric.weight;
  ProgressRange _chartRange = ProgressRange.m3;

  Future<void> _onLoad(LoadBody event, Emitter<BodyState> emit) async {
    await _emitLoaded(emit);
  }

  Future<void> _onAdd(AddMeasurement event, Emitter<BodyState> emit) async {
    await _repo.insert(event.entry);
    await _emitLoaded(emit);
  }

  Future<void> _onUpdate(
    UpdateMeasurement event,
    Emitter<BodyState> emit,
  ) async {
    await _repo.update(event.entry);
    await _emitLoaded(emit);
  }

  Future<void> _onDelete(
    DeleteMeasurement event,
    Emitter<BodyState> emit,
  ) async {
    await _repo.delete(event.id);
    await _emitLoaded(emit);
  }

  Future<void> _onChangeMetric(
    ChangeChartMetric event,
    Emitter<BodyState> emit,
  ) async {
    _chartMetric = event.metric;
    await _emitLoaded(emit);
  }

  Future<void> _onChangeRange(
    ChangeChartRange event,
    Emitter<BodyState> emit,
  ) async {
    _chartRange = event.range;
    await _emitLoaded(emit);
  }

  void _onToggleSelectMode(ToggleSelectMode event, Emitter<BodyState> emit) {
    final current = state;
    if (current is! BodyLoaded) return;
    emit(
      current.copyWith(selectMode: !current.selectMode, selectedIds: const []),
    );
  }

  void _onToggleSelect(ToggleSelect event, Emitter<BodyState> emit) {
    final current = state;
    if (current is! BodyLoaded) return;
    final next = List<String>.from(current.selectedIds);
    if (next.contains(event.id)) {
      next.remove(event.id);
    } else {
      if (next.length >= 2) {
        next.removeAt(0); // Replace oldest tick
      }
      next.add(event.id);
    }
    emit(current.copyWith(selectedIds: next));
  }

  Future<void> _emitLoaded(Emitter<BodyState> emit) async {
    try {
      final entries = await _repo.getAll();
      if (entries.isEmpty) {
        emit(const BodyEmpty());
        return;
      }

      final latest = entries.first;
      final previous = entries.length > 1 ? entries[1] : null;
      final fallbackHeight = await _repo.latestHeight();

      final availableMetrics = <BodyMetric>[];
      for (final m in BodyMetric.values) {
        final hasAny = entries.any(
          (e) => e.valueForMetric(m, fallbackHeightCm: fallbackHeight) != null,
        );
        if (hasAny) availableMetrics.add(m);
      }

      if (!availableMetrics.contains(_chartMetric) &&
          availableMetrics.isNotEmpty) {
        _chartMetric = availableMetrics.first;
      }

      final from = _chartRange.days != null
          ? DateTime.now().subtract(Duration(days: _chartRange.days!))
          : null;
      final series = await _repo.getSeries(_chartMetric, from);

      final leftRightRows = _buildLeftRightRows(latest);
      final h = latest.heightCm ?? fallbackHeight;
      final fatMass = latest.effectiveFatMassKg;
      final ratios = BodyRatiosData(
        whr: BodyCalc.whr(waistCm: latest.waistCm, hipsCm: latest.hipsCm),
        whtr: BodyCalc.whtr(waistCm: latest.waistCm, heightCm: h),
        leanMassKg: fatMass != null
            ? BodyCalc.leanMass(weightKg: latest.weightKg, fatMassKg: fatMass)
            : null,
      );

      final prevSelected = state is BodyLoaded
          ? (state as BodyLoaded).selectedIds
          : const <String>[];
      final prevMode = state is BodyLoaded
          ? (state as BodyLoaded).selectMode
          : false;

      emit(
        BodyLoaded(
          entries: entries,
          latest: latest,
          previous: previous,
          fallbackHeightCm: fallbackHeight,
          chartMetric: _chartMetric,
          chartRange: _chartRange,
          availableChartMetrics: availableMetrics,
          series: series,
          leftRightRows: leftRightRows,
          ratios: ratios,
          selectMode: prevMode,
          selectedIds: prevSelected,
        ),
      );
    } catch (e) {
      emit(BodyError(e.toString()));
    }
  }

  List<LeftRightRowData> _buildLeftRightRows(BodyMeasurement latest) {
    final candidates = <({String label, double? r, double? l, bool isWeight})>[
      (
        label: 'Arm fat',
        r: latest.fatRightArmKg,
        l: latest.fatLeftArmKg,
        isWeight: true,
      ),
      (
        label: 'Leg fat',
        r: latest.fatRightLegKg,
        l: latest.fatLeftLegKg,
        isWeight: true,
      ),
      (
        label: 'Arm muscle',
        r: latest.muscleRightArmKg,
        l: latest.muscleLeftArmKg,
        isWeight: true,
      ),
      (
        label: 'Leg muscle',
        r: latest.muscleRightLegKg,
        l: latest.muscleLeftLegKg,
        isWeight: true,
      ),
      (
        label: 'Arm',
        r: latest.rightArmCm,
        l: latest.leftArmCm,
        isWeight: false,
      ),
      (
        label: 'Forearm',
        r: latest.forearmRightCm,
        l: latest.forearmLeftCm,
        isWeight: false,
      ),
      (
        label: 'Thigh',
        r: latest.thighRightCm,
        l: latest.thighLeftCm,
        isWeight: false,
      ),
      (
        label: 'Calf',
        r: latest.calfRightCm,
        l: latest.calfLeftCm,
        isWeight: false,
      ),
    ];

    final rows = <LeftRightRowData>[];
    for (final c in candidates) {
      final diff = BodyCalc.lrDiffPct(right: c.r, left: c.l);
      if (diff == null) continue;
      rows.add(
        LeftRightRowData(
          label: c.label,
          rightValue: c.r!,
          leftValue: c.l!,
          diffPct: diff,
          balance: BodyCalc.balanceCategory(diff),
          isWeight: c.isWeight,
        ),
      );
    }
    return rows;
  }
}
