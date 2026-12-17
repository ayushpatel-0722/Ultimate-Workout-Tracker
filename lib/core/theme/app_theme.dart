import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/theme/app_colors_extension.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/theme/dark_gym_theme.dart';
import 'package:ultimateworkouttracker/core/theme/hariyali_theme.dart';
import 'package:ultimateworkouttracker/core/theme/light_gym_theme.dart';

enum AppThemeType { darkGym, hariyali }

/// Builds Material 3 [ThemeData] from a [ColorScheme] and [AppColorsExtension].
abstract final class AppTheme {
  static ThemeData light() => build(
    colorScheme: LightGymTheme.colorScheme,
    colorsExtension: LightGymTheme.extension,
  );

  static ThemeData fromType(AppThemeType type) {
    return switch (type) {
      AppThemeType.darkGym => build(
        colorScheme: DarkGymTheme.colorScheme,
        colorsExtension: DarkGymTheme.extension,
      ),
      AppThemeType.hariyali => build(
        colorScheme: HariyaliTheme.colorScheme,
        colorsExtension: HariyaliTheme.extension,
      ),
    };
  }

  static ThemeData build({
    required ColorScheme colorScheme,
    required AppColorsExtension colorsExtension,
  }) {
    final textTheme = AppTextStyles.buildTextTheme(colorScheme);
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      borderSide: BorderSide(
        color: colorScheme.outlineVariant,
        width: AppDimens.borderWidth,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
        },
      ),
      textTheme: textTheme,
      extensions: [colorsExtension],
      iconTheme: IconThemeData(
        color: colorScheme.onSurface,
        size: AppDimens.iconSize,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.headline(colorScheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppDimens.borderWidth,
          ),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        scrimColor: Colors.black.withValues(alpha: 0.60),
        elevation: 0,
        width: AppDimens.drawerWidth,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(AppDimens.drawerRadius),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: AppDimens.borderWidth,
        space: AppDimens.borderWidth,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHigh,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: AppDimens.borderWidth,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: BorderSide(
            color: colorScheme.error,
            width: AppDimens.borderWidth,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.space16,
          vertical: AppDimens.space12,
        ),
        hintStyle: AppTextStyles.body(colorScheme.onSurfaceVariant),
        labelStyle: AppTextStyles.label(colorScheme.onSurfaceVariant),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          minimumSize: const Size(0, AppDimens.minTapTarget),
          textStyle: AppTextStyles.button(colorScheme.onPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          minimumSize: const Size(0, AppDimens.minTapTarget),
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppDimens.borderWidth,
          ),
          textStyle: AppTextStyles.button(colorScheme.onSurface),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(0, AppDimens.minTapTarget),
          textStyle: AppTextStyles.button(colorScheme.primary),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        selectedColor: colorScheme.primary,
        labelStyle: AppTextStyles.label(colorScheme.onSurface),
        secondaryLabelStyle: AppTextStyles.label(colorScheme.onPrimary),
        side: BorderSide(
          color: colorScheme.outlineVariant,
          width: AppDimens.borderWidth,
        ),
        shape: const StadiumBorder(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppDimens.borderWidth,
          ),
        ),
      ),
    );
  }
}
