import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';

/// Secondary forest-green theme ("Hariyali") with matching tonal steps.
abstract final class HariyaliTheme {
  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF81C784),
    onPrimary: Color(0xFF0A1F10),
    primaryContainer: Color(0xFF9BD49E),
    onPrimaryContainer: Color(0xFF0A1F10),
    secondary: Color(0xFFC5E1A5),
    onSecondary: Color(0xFF12210A),
    secondaryContainer: Color(0xFF234731),
    onSecondaryContainer: Color(0xFFC5E1A5),
    error: Color(0xFFFDA4AF),
    onError: Color(0xFF4C0519),
    surface: Color(0xFF0F2418),
    onSurface: Color(0xFFF1F8E9),
    surfaceContainerLowest: Color(0xFF0B1A11),
    surfaceContainerLow: Color(0xFF142F1F),
    surfaceContainer: Color(0xFF1A3A27),
    surfaceContainerHigh: Color(0xFF224832),
    surfaceContainerHighest: Color(0xFF2B573D),
    onSurfaceVariant: Color(0xFFB7CEBC),
    outline: Color(0xFF7B9B84),
    outlineVariant: Color(0xFF2F583F),
  );

  static const AppColorsExtension extension = AppColorsExtension.hariyali;
}
