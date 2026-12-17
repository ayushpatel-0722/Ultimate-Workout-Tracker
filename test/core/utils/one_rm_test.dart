import 'package:flutter_test/flutter_test.dart';
import 'package:ultimateworkouttracker/core/utils/one_rm.dart';

void main() {
  test('OneRmCalculator computes Epley for 1..12 working reps', () {
    expect(OneRmCalculator.estimateEpley(weightKg: 100, reps: 1), 100);
    expect(
      OneRmCalculator.estimateEpley(weightKg: 80, reps: 6),
      closeTo(96.0, 0.001),
    );
    expect(
      OneRmCalculator.estimateEpley(weightKg: 60, reps: 12),
      closeTo(84.0, 0.001),
    );
  });

  test('OneRmCalculator ignores reps > 12 and warm-ups', () {
    expect(OneRmCalculator.estimateEpley(weightKg: 60, reps: 13), 0);
    expect(
      OneRmCalculator.estimateEpley(weightKg: 80, reps: 6, isWarmup: true),
      0,
    );
    expect(OneRmCalculator.estimateEpley(weightKg: 0, reps: 5), 0);
    expect(OneRmCalculator.estimateEpley(weightKg: 80, reps: 0), 0);
  });
}
