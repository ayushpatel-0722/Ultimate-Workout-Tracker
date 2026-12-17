import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';

/// 40x40 rounded icon tile for a category with a soft tint background.
class CategoryIconTile extends StatelessWidget {
  const CategoryIconTile({
    super.key,
    this.iconName,
    this.colorHex,
  });

  final String? iconName;
  final String? colorHex;

  IconData _resolveIcon() {
    return switch (iconName) {
      'directions_run' => Icons.directions_run_outlined,
      'accessibility_new' => Icons.accessibility_new_outlined,
      'favorite' => Icons.favorite_outline,
      'sports_gymnastics' => Icons.sports_gymnastics_outlined,
      'self_improvement' => Icons.self_improvement_outlined,
      _ => Icons.fitness_center_outlined,
    };
  }

  Color? _parseHex() {
    final raw = colorHex?.trim();
    if (raw == null || raw.isEmpty) return null;
    final clean = raw.startsWith('#') ? raw.substring(1) : raw;
    if (clean.length != 6 && clean.length != 8) return null;
    final value = int.tryParse(
      clean.length == 6 ? 'FF$clean' : clean,
      radix: 16,
    );
    return value != null ? Color(value) : null;
  }

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final scheme = Theme.of(context).colorScheme;
    final accent = _parseHex() ?? scheme.primary;
    final size = sc.setWidth(40);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(sc.radius(AppSpacing.smallRadius)),
      ),
      alignment: Alignment.center,
      child: Icon(
        _resolveIcon(),
        size: sc.setWidth(AppSpacing.iconSize),
        color: accent,
      ),
    );
  }
}
