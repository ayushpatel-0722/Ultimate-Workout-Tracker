import 'package:ultimateworkouttracker/data/models/app_settings.dart';

/// Weight and length unit conversion helpers.
/// Weights are always persisted in kg; lengths are always persisted in cm.
enum WeightUnit { kg, lb }

abstract final class UnitConverter {
  static const double _kgToLbFactor = 2.20462262185;
  static const double _cmPerInch = 2.54;

  static double kgToLb(double kg) => kg * _kgToLbFactor;

  static double lbToKg(double lb) => lb / _kgToLbFactor;

  static double cmToIn(double cm) => cm / _cmPerInch;

  static double inToCm(double inches) => inches * _cmPerInch;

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

  static double toDisplayLength(double cm, HeightUnit unit) {
    return switch (unit) {
      HeightUnit.cm => cm,
      HeightUnit.inches => cmToIn(cm),
    };
  }

  static double toStorageCm(double value, HeightUnit unit) {
    return switch (unit) {
      HeightUnit.cm => value,
      HeightUnit.inches => inToCm(value),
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

  static String formatLength(double cm, HeightUnit unit, {int decimals = 1}) {
    final value = toDisplayLength(cm, unit);
    final label = unit == HeightUnit.cm ? 'cm' : 'in';
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(decimals);
    return '$formatted $label';
  }
}
