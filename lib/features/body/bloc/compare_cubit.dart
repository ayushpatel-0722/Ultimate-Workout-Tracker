import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_state.dart';

class CompareCubit extends Cubit<CompareState> {
  CompareCubit({this.bodyGoal = 'Lose fat'}) : super(const CompareState());

  final String bodyGoal;
  List<BodyMeasurement> _entries = const [];

  void setEntries(
    List<BodyMeasurement> entries, {
    String bodyGoal = 'Lose fat',
  }) {
    _entries = List<BodyMeasurement>.from(entries)
      ..sort((a, b) => b.date.compareTo(a.date)); // newest first
    if (_entries.length < 2) {
      emit(
        CompareState(
          preset: state.preset,
          disabledReason: 'Add one more entry to compare.',
        ),
      );
      return;
    }
    selectPreset(state.preset);
  }

  void selectPreset(ComparePreset preset) {
    if (_entries.length < 2) {
      emit(
        CompareState(
          preset: preset,
          disabledReason: 'Add one more entry to compare.',
        ),
      );
      return;
    }

    final latest = _entries.first;
    BodyMeasurement entryA;
    String? infoMessage;

    switch (preset) {
      case ComparePreset.latestVsPrevious:
        entryA = _entries[1];
      case ComparePreset.first:
        entryA = _entries.last;
      case ComparePreset.oneMonth:
        final res = _findMonthsAgo(latest, 1);
        entryA = res.$1;
        infoMessage = res.$2;
      case ComparePreset.threeMonths:
        final res = _findMonthsAgo(latest, 3);
        entryA = res.$1;
        infoMessage = res.$2;
      case ComparePreset.sixMonths:
        final res = _findMonthsAgo(latest, 6);
        entryA = res.$1;
        infoMessage = res.$2;
      case ComparePreset.oneYear:
        final res = _findMonthsAgo(latest, 12);
        entryA = res.$1;
        infoMessage = res.$2;
      case ComparePreset.custom:
        entryA = state.entryA ?? _entries[1];
    }

    _buildComparison(
      preset: preset,
      a: entryA,
      b: preset == ComparePreset.custom ? (state.entryB ?? latest) : latest,
      infoMessage: infoMessage,
    );
  }

  /// ±21-day window around `latest.date - N months`.
  /// If none, uses nearest older entry with info message; if no older entry,
  /// falls back to the first (oldest) entry.
  (BodyMeasurement, String?) _findMonthsAgo(
    BodyMeasurement latest,
    int months,
  ) {
    final bDate = latest.parsedDate;
    final target = DateTime(bDate.year, bDate.month - months, bDate.day);
    final candidates = _entries.where((e) => e.id != latest.id).toList();

    BodyMeasurement? bestWithinWindow;
    var bestDiffDays = 999999;

    for (final e in candidates) {
      final diff = e.parsedDate.difference(target).inDays.abs();
      if (diff <= 21 && diff < bestDiffDays) {
        bestDiffDays = diff;
        bestWithinWindow = e;
      }
    }
    if (bestWithinWindow != null) {
      return (bestWithinWindow, null);
    }

    // Nearest older entry (date < target)
    BodyMeasurement? nearestOlder;
    var olderDiff = 999999;
    for (final e in candidates) {
      if (e.parsedDate.isBefore(target)) {
        final diff = target.difference(e.parsedDate).inDays;
        if (diff < olderDiff) {
          olderDiff = diff;
          nearestOlder = e;
        }
      }
    }
    if (nearestOlder != null) {
      final targetStr = _shortDate(target);
      final usedStr = _shortDate(nearestOlder.parsedDate);
      return (nearestOlder, 'No entry near $targetStr — using $usedStr.');
    }

    final oldest = _entries.last;
    final targetStr = _shortDate(target);
    final usedStr = _shortDate(oldest.parsedDate);
    return (oldest, 'No entry near $targetStr — using $usedStr.');
  }

  String _shortDate(DateTime d) {
    final full = AppDateUtils.formatFullDate(d);
    final parts = full.split(' ');
    return parts.length >= 2 ? '${parts[0]} ${parts[1]}' : full;
  }

  void selectTwoFromHistory(BodyMeasurement first, BodyMeasurement second) {
    final ordered = first.parsedDate.isBefore(second.parsedDate)
        ? (first, second)
        : (second, first);
    _buildComparison(
      preset: ComparePreset.custom,
      a: ordered.$1,
      b: ordered.$2,
    );
  }

  void selectEntryA(String id) {
    final picked = _entries.firstWhere((e) => e.id == id);
    final b = state.entryB ?? _entries.first;
    final ordered = picked.parsedDate.isBefore(b.parsedDate)
        ? (picked, b)
        : (b, picked);
    _buildComparison(
      preset: ComparePreset.custom,
      a: ordered.$1,
      b: ordered.$2,
    );
  }

  void selectEntryB(String id) {
    final picked = _entries.firstWhere((e) => e.id == id);
    final a = state.entryA ?? _entries.last;
    final ordered = a.parsedDate.isBefore(picked.parsedDate)
        ? (a, picked)
        : (picked, a);
    _buildComparison(
      preset: ComparePreset.custom,
      a: ordered.$1,
      b: ordered.$2,
    );
  }

  void swap() {
    final a = state.entryA;
    final b = state.entryB;
    if (a == null || b == null) return;
    _buildComparison(preset: state.preset, a: b, b: a);
  }

  void _buildComparison({
    required ComparePreset preset,
    required BodyMeasurement a,
    required BodyMeasurement b,
    String? infoMessage,
  }) {
    final days = b.parsedDate.difference(a.parsedDate).inDays;
    final fallbackHeight = b.heightCm ?? a.heightCm;

    final groupSpecs = <({String title, List<BodyMetric> metrics})>[
      (title: 'BASIC', metrics: [BodyMetric.weight, BodyMetric.bmi]),
      (
        title: 'BODY COMPOSITION',
        metrics: [
          BodyMetric.bodyFatPct,
          BodyMetric.fatMass,
          BodyMetric.skeletalMuscle,
          BodyMetric.visceralFat,
          BodyMetric.bodyWaterPct,
          BodyMetric.boneMass,
          BodyMetric.bmr,
        ],
      ),
      (
        title: 'LEFT VS RIGHT',
        metrics: [
          BodyMetric.fatRightArm,
          BodyMetric.fatLeftArm,
          BodyMetric.fatRightLeg,
          BodyMetric.fatLeftLeg,
          BodyMetric.muscleRightArm,
          BodyMetric.muscleLeftArm,
          BodyMetric.muscleRightLeg,
          BodyMetric.muscleLeftLeg,
        ],
      ),
      (
        title: 'TAPE',
        metrics: [
          BodyMetric.neck,
          BodyMetric.chest,
          BodyMetric.shoulders,
          BodyMetric.waist,
          BodyMetric.hips,
          BodyMetric.rightArm,
          BodyMetric.leftArm,
          BodyMetric.forearmRight,
          BodyMetric.forearmLeft,
          BodyMetric.thighRight,
          BodyMetric.thighLeft,
          BodyMetric.calfRight,
          BodyMetric.calfLeft,
        ],
      ),
    ];

    final groups = <CompareGroup>[];
    final notBoth = <CompareRow>[];

    for (final spec in groupSpecs) {
      final rows = <CompareRow>[];
      for (final m in spec.metrics) {
        final av = a.valueForMetric(m, fallbackHeightCm: fallbackHeight);
        final bv = b.valueForMetric(m, fallbackHeightCm: fallbackHeight);
        if (av != null && bv != null) {
          final delta = BodyCalc.change(av, bv);
          rows.add(
            CompareRow(
              label: m.label,
              metric: m,
              aValue: av,
              bValue: bv,
              delta: delta,
              pctChange: BodyCalc.pctChange(
                av,
                bv,
                isPercentage: m.isPercentage,
              ),
              tone: BodyCalc.changeTone(m, delta, bodyGoal),
              isPercentage: m.isPercentage,
            ),
          );
        } else if (av != null || bv != null) {
          notBoth.add(
            CompareRow(
              label: m.label,
              metric: m,
              aValue: av,
              bValue: bv,
              isPercentage: m.isPercentage,
            ),
          );
        }
      }

      if (spec.title == 'LEFT VS RIGHT') {
        _addBalanceDiffRow(
          rows,
          'Leg fat L/R diff',
          a.fatRightLegKg,
          a.fatLeftLegKg,
          b.fatRightLegKg,
          b.fatLeftLegKg,
        );
        _addBalanceDiffRow(
          rows,
          'Arm fat L/R diff',
          a.fatRightArmKg,
          a.fatLeftArmKg,
          b.fatRightArmKg,
          b.fatLeftArmKg,
        );
      }

      if (rows.isNotEmpty) {
        groups.add(CompareGroup(title: spec.title, rows: rows));
      }
    }

    final wDelta = BodyCalc.change(a.weightKg, b.weightKg);
    final rate = BodyCalc.ratePerWeek(wDelta, days.abs());
    final fatA = a.effectiveBodyFatPct;
    final fatB = b.effectiveBodyFatPct;
    final fatDelta = (fatA != null && fatB != null)
        ? BodyCalc.change(fatA, fatB)
        : null;
    final musA = a.skeletalMuscleKg;
    final musB = b.skeletalMuscleKg;
    final musDelta = (musA != null && musB != null)
        ? BodyCalc.change(musA, musB)
        : null;

    emit(
      CompareState(
        preset: preset,
        entryA: a,
        entryB: b,
        days: days,
        groups: groups,
        notMeasuredInBoth: notBoth,
        infoMessage: infoMessage,
        weightRatePerWeek: rate,
        weightDelta: wDelta,
        fatPctDelta: fatDelta,
        muscleDelta: musDelta,
      ),
    );
  }

  void _addBalanceDiffRow(
    List<CompareRow> rows,
    String label,
    double? aR,
    double? aL,
    double? bR,
    double? bL,
  ) {
    final diffA = BodyCalc.lrDiffPct(right: aR, left: aL);
    final diffB = BodyCalc.lrDiffPct(right: bR, left: bL);
    if (diffA == null || diffB == null) return;
    final improved = diffB < diffA;
    rows.add(
      CompareRow(
        label: label,
        aValue: diffA,
        bValue: diffB,
        customChgText: diffA == diffB
            ? 'Unchanged'
            : (improved ? 'Better balanced' : 'Less balanced'),
        tone: diffA == diffB
            ? ChangeTone.neutral
            : (improved ? ChangeTone.positive : ChangeTone.negative),
        isPercentage: true,
      ),
    );
  }
}
