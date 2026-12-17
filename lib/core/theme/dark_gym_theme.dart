import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';

/// Default high-contrast dark theme for one-handed use in the gym.
abstract final class DarkGymTheme {
  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFF8A00),
    onPrimary: Color(0xFF1A0D00),
    primaryContainer: Color(0xFFFFA333),
    onPrimaryContainer: Color(0xFF1A0D00),
    secondary: Color(0xFFFFB347),
    onSecondary: Color(0xFF1A0D00),
    secondaryContainer: Color(0xFF242936),
    onSecondaryContainer: Color(0xFFFFB347),
    error: Color(0xFFFDA4AF),
    onError: Color(0xFF4C0519),
    surface: Color(0xFF0C0E12),
    onSurface: Color(0xFFF4F6FA),
    surfaceContainerLowest: Color(0xFF080A0D),
    surfaceContainerLow: Color(0xFF11141B),
    surfaceContainer: Color(0xFF151922),
    surfaceContainerHigh: Color(0xFF1E2330),
    surfaceContainerHighest: Color(0xFF282E3E),
    onSurfaceVariant: Color(0xFF9BA3B4),
    outline: Color(0xFF6E778A),
    outlineVariant: Color(0xFF2A3040),
  );

  static const AppColorsExtension extension = AppColorsExtension.darkGym;
}
