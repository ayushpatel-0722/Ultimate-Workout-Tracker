/// Estimated one-repetition maximum (1RM) calculations.
abstract final class OneRmCalculator {
  /// Epley formula: `weight * (1 + reps / 30)`.
  ///
  /// Returns `weight` directly when `reps <= 1` and `0` when `weight <= 0` or
  /// `reps <= 0`.
  static double estimateEpley({required double weightKg, required int reps}) {
    if (weightKg <= 0 || reps <= 0) return 0;
    if (reps == 1) return weightKg;
    return weightKg * (1 + reps / 30.0);
  }
}
