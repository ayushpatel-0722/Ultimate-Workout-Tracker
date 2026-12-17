import 'package:flutter_test/flutter_test.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_cubit.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_state.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  BodyMeasurement entry(
    String id,
    String date,
    double weightKg, {
    double? waist,
  }) {
    return BodyMeasurement(
      id: id,
      date: date,
      heightCm: 175,
      weightKg: weightKg,
      waistCm: waist,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('CompareCubit disabled with 1 entry, handles 3 months, ±21d fallback, swap, and notMeasuredInBoth', () {
    final cubit = CompareCubit();
    cubit.setEntries([entry('1', '2026-12-15', 75.0)]);
    expect(cubit.state.isDisabled, isTrue);
    expect(cubit.state.disabledReason, 'Add one more entry to compare.');

    // Entries: 15 Dec (latest), 2 Aug (older than 16 Sep - 3m window)
    final dec = entry('dec', '2026-12-15', 75.0, waist: 84);
    final aug = entry('aug', '2026-08-02', 78.4);

    cubit.setEntries([dec, aug]);
    expect(cubit.state.preset, ComparePreset.threeMonths);
    expect(cubit.state.entryA?.id, 'aug');
    expect(cubit.state.entryB?.id, 'dec');
    expect(cubit.state.infoMessage, contains('No entry near'));
    expect(cubit.state.infoMessage, contains('using 2 Aug'));
    expect(
      cubit.state.notMeasuredInBoth.any((r) => r.label == 'Waist'),
      isTrue,
    );

    // Swap
    cubit.swap();
    expect(cubit.state.entryA?.id, 'dec');
    expect(cubit.state.entryB?.id, 'aug');

    // Within ±21-day window (18 Sep is 3 days from 15 Sep) -> no infoMessage
    final sep = entry('sep', '2026-09-18', 77.0);
    cubit.setEntries([dec, sep, aug]);
    expect(cubit.state.entryA?.id, 'sep');
    expect(cubit.state.infoMessage, isNull);
  });
}
