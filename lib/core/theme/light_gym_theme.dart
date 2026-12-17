import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';

/// Light Gym theme tokens matching [DarkGymTheme]'s structure with accessible contrast.
abstract final class LightGymTheme {
  static const Color background = Color(0xFFF7F8FA);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceInput = Color(0xFFF0F2F6);
  static const Color border = Color(0xFFD6DCE6);
  static const Color textPrimary = Color(0xFF0C0E12);
  static const Color textSecondary = Color(0xFF525B6C);
  static const Color primaryAmber = Color(0xFFD97200);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFF0DB);
  static const Color onSecondaryContainer = Color(0xFF8A4800);
  static const Color successGreen = Color(0xFF15803D);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color errorRed = Color(0xFFBE123C);
  static const Color onError = Color(0xFFFFFFFF);

  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primaryAmber,
    onPrimary: onPrimary,
    primaryContainer: secondaryContainer,
    onPrimaryContainer: onSecondaryContainer,
    secondary: primaryAmber,
    onSecondary: onPrimary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    surface: background,
    onSurface: textPrimary,
    surfaceContainerLowest: background,
    surfaceContainerLow: surfaceCard,
    surfaceContainer: surfaceCard,
    surfaceContainerHigh: surfaceInput,
    surfaceContainerHighest: Color(0xFFE4E8F0),
    onSurfaceVariant: textSecondary,
    outline: border,
    outlineVariant: border,
    error: errorRed,
    onError: onError,
    errorContainer: Color(0xFFFFE4E6),
    onErrorContainer: Color(0xFF881337),
  );

  static const AppColorsExtension extension = AppColorsExtension(
    success: successGreen,
    successContainer: successContainer,
    onSuccessContainer: Color(0xFF14532D),
  );
}
