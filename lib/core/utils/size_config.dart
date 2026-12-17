import 'package:material_ui/material_ui.dart';

/// Responsive scaling helper based on a 390×844 mobile reference frame.
/// Safe to use even before [init] is called (defaults to 1.0 scale).
class SizeConfig {
  SizeConfig._();

  static final SizeConfig instance = SizeConfig._();

  static const double _designWidth = 390.0;
  static const double _designHeight = 844.0;

  double _screenWidth = _designWidth;
  double _screenHeight = _designHeight;
  double _scaleW = 1.0;
  double _scaleH = 1.0;

  double get screenWidth => _screenWidth;
  double get screenHeight => _screenHeight;

  void init(BuildContext context) {
    final size = MediaQuery.maybeSizeOf(context);
    if (size == null || size.width <= 0 || size.height <= 0) return;
    _screenWidth = size.width;
    _screenHeight = size.height;
    _scaleW = (size.width / _designWidth).clamp(0.85, 1.35);
    _scaleH = (size.height / _designHeight).clamp(0.85, 1.35);
  }

  double setWidth(double width) => width * _scaleW;

  double setHeight(double height) => height * _scaleH;

  double setSp(double fontSize) => fontSize * _scaleW;

  double radius(double r) => r * _scaleW;

  double get minTapTarget => setHeight(48).clamp(48.0, 64.0);
}
