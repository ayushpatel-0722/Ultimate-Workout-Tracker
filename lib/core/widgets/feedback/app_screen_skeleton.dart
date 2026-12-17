import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/app_sized_box.dart';
import 'package:ultimateworkouttracker/core/widgets/feedback/app_shimmer.dart';

/// Layout archetypes so every screen's loading skeleton matches its loaded UI.
enum AppSkeletonLayout {
  home,
  routines,
  categories,
  exercises,
  history,
  body,
  detail,
  health,
  form,
  generic,
}

/// Tailored, shimmer-animated loading skeleton for full screens and sections.
class AppScreenSkeleton extends StatelessWidget {
  const AppScreenSkeleton({
    super.key,
    this.layout = AppSkeletonLayout.generic,
    this.padding,
    this.shrinkWrap = false,
  });

  final AppSkeletonLayout layout;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final resolvedPadding = padding ??
        EdgeInsets.fromLTRB(
          sc.setWidth(AppSpacing.pageMargin),
          sc.setHeight(AppSpacing.md),
          sc.setWidth(AppSpacing.pageMargin),
          sc.setHeight(AppSpacing.xl),
        );

    final children = switch (layout) {
      AppSkeletonLayout.home => _buildHome(sc),
      AppSkeletonLayout.routines => _buildRoutines(sc),
      AppSkeletonLayout.categories => _buildCategories(sc),
      AppSkeletonLayout.exercises => _buildExercises(sc),
      AppSkeletonLayout.history => _buildHistory(sc),
      AppSkeletonLayout.body => _buildBody(sc),
      AppSkeletonLayout.detail => _buildDetail(sc),
      AppSkeletonLayout.health => _buildHealth(sc),
      AppSkeletonLayout.form => _buildForm(sc),
      AppSkeletonLayout.generic => _buildGeneric(sc),
    };

    return ExcludeSemantics(
      child: AppShimmer(
        child: ListView(
          shrinkWrap: shrinkWrap,
          physics: shrinkWrap
              ? const NeverScrollableScrollPhysics()
              : const AlwaysScrollableScrollPhysics(),
          padding: resolvedPadding,
          children: children,
        ),
      ),
    );
  }

  List<Widget> _buildHome(SizeConfig sc) => [
    AppSkeletonLine(widthFactor: 0.42, height: sc.setHeight(28)),
    AppSizedBox.h8,
    AppSkeletonLine(widthFactor: 0.56, height: sc.setHeight(12)),
    AppSizedBox.h12,
    AppSkeletonBox(height: sc.setHeight(6), borderRadius: AppDimens.radiusPill),
    AppSizedBox.h16,
    const AppSkeletonCard(titleWidthFactor: 0.44, subtitleWidthFactor: 0.3),
    AppSizedBox.h12,
    const AppSkeletonCard(
      titleWidthFactor: 0.52,
      subtitleWidthFactor: 0.36,
      extraLines: 1,
    ),
    AppSizedBox.h16,
    const AppSkeletonCard(titleWidthFactor: 0.58, subtitleWidthFactor: 0.34),
    AppSizedBox.h8,
    const AppSkeletonCard(titleWidthFactor: 0.48, subtitleWidthFactor: 0.3),
  ];

  List<Widget> _buildRoutines(SizeConfig sc) => [
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        7,
        (_) => AppSkeletonBox(
          width: sc.setWidth(40),
          height: sc.setWidth(40),
          borderRadius: AppDimens.radiusPill,
        ),
      ),
    ),
    AppSizedBox.h16,
    AppSkeletonLine(widthFactor: 0.58, height: sc.setHeight(18)),
    AppSizedBox.h12,
    const AppSkeletonCard(titleWidthFactor: 0.3, subtitleWidthFactor: 0.2),
    AppSizedBox.h12,
    const AppSkeletonCard(
      titleWidthFactor: 0.42,
      subtitleWidthFactor: 0.28,
      extraLines: 2,
    ),
    AppSizedBox.h8,
    const AppSkeletonCard(
      titleWidthFactor: 0.38,
      subtitleWidthFactor: 0.25,
      extraLines: 1,
    ),
  ];

  List<Widget> _buildCategories(SizeConfig sc) => [
    AppSkeletonLine(widthFactor: 0.36, height: sc.setHeight(12)),
    AppSizedBox.h12,
    AppSkeletonBox(height: sc.setHeight(48)),
    AppSizedBox.h12,
    for (var i = 0; i < 6; i++) ...[
      AppSkeletonCard(
        titleWidthFactor: i.isEven ? 0.46 : 0.38,
        subtitleWidthFactor: 0.26,
      ),
      if (i < 5) AppSizedBox.h8,
    ],
  ];

  List<Widget> _buildExercises(SizeConfig sc) => [
    AppSkeletonBox(height: sc.setHeight(48)),
    AppSizedBox.h12,
    Row(
      children: [
        AppSkeletonBox(
          width: sc.setWidth(56),
          height: sc.setHeight(32),
          borderRadius: AppDimens.radiusPill,
        ),
        AppSizedBox.w8,
        AppSkeletonBox(
          width: sc.setWidth(78),
          height: sc.setHeight(32),
          borderRadius: AppDimens.radiusPill,
        ),
        AppSizedBox.w8,
        AppSkeletonBox(
          width: sc.setWidth(84),
          height: sc.setHeight(32),
          borderRadius: AppDimens.radiusPill,
        ),
      ],
    ),
    AppSizedBox.h16,
    AppSkeletonLine(widthFactor: 0.24, height: sc.setHeight(11)),
    AppSizedBox.h8,
    const AppSkeletonCard(
      titleWidthFactor: 0.56,
      subtitleWidthFactor: 0.4,
      extraLines: 3,
    ),
  ];

  List<Widget> _buildHistory(SizeConfig sc) => [
    AppSkeletonBox(height: sc.setHeight(44), borderRadius: AppDimens.radiusPill),
    AppSizedBox.h12,
    AppSkeletonBox(height: sc.setHeight(48)),
    AppSizedBox.h16,
    AppSkeletonLine(widthFactor: 0.32, height: sc.setHeight(11)),
    AppSizedBox.h8,
    for (var i = 0; i < 3; i++) ...[
      const AppSkeletonCard(
        titleWidthFactor: 0.44,
        subtitleWidthFactor: 0.32,
        extraLines: 2,
      ),
      if (i < 2) AppSizedBox.h8,
    ],
  ];

  List<Widget> _buildBody(SizeConfig sc) => [
    const AppSkeletonCard(
      titleWidthFactor: 0.42,
      subtitleWidthFactor: 0.3,
      extraLines: 1,
    ),
    AppSizedBox.h12,
    Row(
      children: [
        const Expanded(
          child: AppSkeletonCard(
            titleWidthFactor: 0.55,
            subtitleWidthFactor: 0.4,
            showTrailingPill: false,
          ),
        ),
        AppSizedBox.w8,
        const Expanded(
          child: AppSkeletonCard(
            titleWidthFactor: 0.55,
            subtitleWidthFactor: 0.4,
            showTrailingPill: false,
          ),
        ),
      ],
    ),
    AppSizedBox.h12,
    AppSkeletonBox(height: sc.setHeight(170)),
  ];

  List<Widget> _buildDetail(SizeConfig sc) => [
    AppSkeletonLine(widthFactor: 0.65, height: sc.setHeight(24)),
    AppSizedBox.h12,
    Row(
      children: List.generate(
        3,
        (i) => Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < 2 ? sc.setWidth(AppSpacing.sm) : 0),
            child: const AppSkeletonCard(
              titleWidthFactor: 0.6,
              subtitleWidthFactor: 0.45,
              showTrailingPill: false,
            ),
          ),
        ),
      ),
    ),
    AppSizedBox.h16,
    AppSkeletonBox(height: sc.setHeight(180)),
    AppSizedBox.h16,
    const AppSkeletonCard(
      titleWidthFactor: 0.45,
      subtitleWidthFactor: 0.35,
      extraLines: 2,
    ),
  ];

  List<Widget> _buildHealth(SizeConfig sc) => [
    Row(
      children: [
        const Expanded(
          child: AppSkeletonCard(
            titleWidthFactor: 0.52,
            subtitleWidthFactor: 0.36,
            showTrailingPill: false,
          ),
        ),
        AppSizedBox.w8,
        const Expanded(
          child: AppSkeletonCard(
            titleWidthFactor: 0.52,
            subtitleWidthFactor: 0.36,
            showTrailingPill: false,
          ),
        ),
      ],
    ),
    AppSizedBox.h12,
    const AppSkeletonCard(
      titleWidthFactor: 0.46,
      subtitleWidthFactor: 0.32,
      extraLines: 2,
    ),
  ];

  List<Widget> _buildForm(SizeConfig sc) => [
    for (var i = 0; i < 4; i++) ...[
      AppSkeletonLine(widthFactor: 0.28, height: sc.setHeight(11)),
      AppSizedBox.h8,
      AppSkeletonBox(height: sc.setHeight(48)),
      AppSizedBox.h16,
    ],
  ];

  List<Widget> _buildGeneric(SizeConfig sc) => [
    const AppSkeletonCard(
      titleWidthFactor: 0.52,
      subtitleWidthFactor: 0.35,
      extraLines: 2,
    ),
    AppSizedBox.h12,
    const AppSkeletonCard(titleWidthFactor: 0.44, subtitleWidthFactor: 0.3),
  ];
}
