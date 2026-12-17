import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// Pinned sticky section header e.g. "CHEST · 11" on scaffold background.
class StickySectionHeader extends SliverPersistentHeaderDelegate {
  StickySectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  double get _extent =>
      SizeConfig.instance.setHeight(AppSpacing.xxl + AppSpacing.xs);

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      height: _extent,
      color: scheme.surface,
      padding: EdgeInsets.symmetric(
        horizontal: sc.setWidth(AppSpacing.pageMargin),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        '${title.toUpperCase()} · $count',
        style: theme.textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          letterSpacing: 0.6,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StickySectionHeader oldDelegate) {
    return oldDelegate.title != title || oldDelegate.count != count;
  }
}
