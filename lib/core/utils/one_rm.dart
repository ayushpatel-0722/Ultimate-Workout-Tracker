/// Estimated one-repetition maximum (1RM) calculations.
abstract final class OneRmCalculator {
  /// Epley formula: `weight * (1 + reps / 30)`.
  ///
  /// Only considers working sets with `1..12` reps; returns `0` for warm-ups,
  /// invalid inputs, or `reps > 12`.
  static double estimateEpley({
    required double weightKg,
    required int reps,
    bool isWarmup = false,
  }) {
    if (isWarmup || weightKg <= 0 || reps <= 0 || reps > 12) return 0;
    if (reps == 1) return weightKg;
    return weightKg * (1 + reps / 30.0);
  }
}
