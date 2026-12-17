/// Weight unit conversion helpers. Weights are always persisted in kilograms.
enum WeightUnit { kg, lb }

abstract final class UnitConverter {
  static const double _kgToLbFactor = 2.20462262185;

  static double kgToLb(double kg) => kg * _kgToLbFactor;

  static double lbToKg(double lb) => lb / _kgToLbFactor;

  static double toDisplay(double kg, WeightUnit unit) {
    return switch (unit) {
      WeightUnit.kg => kg,
      WeightUnit.lb => kgToLb(kg),
    };
  }

  static double toStorageKg(double value, WeightUnit unit) {
    return switch (unit) {
      WeightUnit.kg => value,
      WeightUnit.lb => lbToKg(value),
    };
  }

  static String formatWeight(double kg, WeightUnit unit, {int decimals = 1}) {
    final value = toDisplay(kg, unit);
    final label = unit == WeightUnit.kg ? 'kg' : 'lb';
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(decimals);
    return '$formatted $label';
  }
}
