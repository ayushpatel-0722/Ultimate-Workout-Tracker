import 'package:material_ui/material_ui.dart';

/// Spacing, radii, tap targets, and animation durations.
abstract final class AppDimens {
  // Spacing
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double pageMargin = 16;

  // Radii
  static const double radiusCard = 16;
  static const double radiusInput = 12;
  static const double radiusButton = 12;
  static const double radiusSmall = 8;
  static const double radiusPill = 999;

  // Sizing
  static const double minTapTarget = 48;
  static const double iconSize = 24;
  static const double borderWidth = 1;

  // Motion
  static const Duration pressDuration = Duration(milliseconds: 100);
  static const Duration accordionDuration = Duration(milliseconds: 220);
  static const Curve standardCurve = Curves.easeOut;
}
