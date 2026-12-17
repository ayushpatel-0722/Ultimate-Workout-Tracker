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
  static const double drawerWidth = 300;
  static const double drawerRadius = 20;

  // Motion
  static const Duration pressDuration = Duration(milliseconds: 100);
  static const Duration accordionDuration = Duration(milliseconds: 220);
  static const Duration transitionDuration = Duration(seconds: 1);
  static const Duration revealDuration = Duration(seconds: 1);
  static const Curve standardCurve = Curves.easeOut;
  static const Curve smoothCurve = Cubic(0.16, 1, 0.3, 1);
}
