import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Reusable spacing widgets scaled via [SizeConfig].
abstract final class AppSizedBox {
  static Widget h(double height) =>
      SizedBox(height: SizeConfig.instance.setHeight(height));

  static Widget w(double width) =>
      SizedBox(width: SizeConfig.instance.setWidth(width));

  static Widget get h2 => h(AppSpacing.xxs);
  static Widget get h4 => h(AppSpacing.xs);
  static Widget get h8 => h(AppSpacing.sm);
  static Widget get h12 => h(AppSpacing.md);
  static Widget get h16 => h(AppSpacing.lg);
  static Widget get h24 => h(AppSpacing.xl);
  static Widget get h32 => h(AppSpacing.xxl);

  static Widget get w4 => w(AppSpacing.xs);
  static Widget get w8 => w(AppSpacing.sm);
  static Widget get w12 => w(AppSpacing.md);
  static Widget get w16 => w(AppSpacing.lg);
  static Widget get w24 => w(AppSpacing.xl);
}
