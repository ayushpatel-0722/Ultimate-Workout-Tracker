import 'package:material_ui/material_ui.dart';

/// Semantic status colors not covered by Material [ColorScheme].
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;

  static const AppColorsExtension darkGym = AppColorsExtension(
    success: Color(0xFF22C55E),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFF86EFAC),
  );

  static const AppColorsExtension hariyali = AppColorsExtension(
    success: Color(0xFF22C55E),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFF86EFAC),
  );

  @override
  AppColorsExtension copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
  }) {
    return AppColorsExtension(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    );
  }

  @override
  AppColorsExtension lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      success: Color.lerp(success, other.success, t) ?? success,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t) ??
              successContainer,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t) ??
              onSuccessContainer,
    );
  }
}

extension AppColorsBuildContextX on BuildContext {
  AppColorsExtension get appColors =>
      Theme.of(this).extension<AppColorsExtension>() ??
      AppColorsExtension.darkGym;
}
