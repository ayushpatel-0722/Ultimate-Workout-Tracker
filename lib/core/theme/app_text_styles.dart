import 'package:material_ui/material_ui.dart';

/// App typography using bundled Mona Sans, Commissioner, and Reddit Mono.
abstract final class AppTextStyles {
  static const String displayFont = 'Mona Sans';
  static const String bodyFont = 'Commissioner';
  static const String monoFont = 'Reddit Mono';

  static TextStyle display(Color color) => TextStyle(
    fontFamily: displayFont,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: color,
  );

  static TextStyle headline(Color color) => TextStyle(
    fontFamily: displayFont,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: color,
  );

  static TextStyle title(Color color) => TextStyle(
    fontFamily: displayFont,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: color,
  );

  static TextStyle button(Color color) => TextStyle(
    fontFamily: displayFont,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: color,
  );

  static TextStyle body(Color color) => TextStyle(
    fontFamily: bodyFont,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: color,
  );

  static TextStyle smallBody(Color color) => TextStyle(
    fontFamily: bodyFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: color,
  );

  static TextStyle label(Color color) => TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: color,
  );

  static TextStyle numberLarge(Color color) => TextStyle(
    fontFamily: monoFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: color,
  );

  static TextStyle numberSmall(Color color) => TextStyle(
    fontFamily: monoFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.2,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: color,
  );

  static TextStyle timerLarge(Color color) => TextStyle(
    fontFamily: monoFont,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: color,
  );

  static TextTheme buildTextTheme(ColorScheme scheme) {
    return TextTheme(
      displayMedium: display(scheme.onSurface).copyWith(fontSize: 28),
      displaySmall: display(scheme.onSurface),
      headlineSmall: headline(scheme.onSurface),
      titleMedium: title(scheme.onSurface),
      labelLarge: button(scheme.onSurface),
      bodyLarge: body(scheme.onSurface),
      bodyMedium: smallBody(scheme.onSurfaceVariant),
      labelMedium: label(scheme.onSurfaceVariant),
    );
  }
}
