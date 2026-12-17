import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/health/data/models/health_models.dart';

/// Lets users choose which health categories are requested and synced.
class HealthPermissionPicker extends StatelessWidget {
  const HealthPermissionPicker({
    super.key,
    required this.platform,
    required this.enabledCategories,
    required this.permissionReport,
    required this.onToggleCategory,
  });

  final NativeHealthPlatform platform;
  final Set<HealthCategory> enabledCategories;
  final HealthPermissionReport? permissionReport;
  final void Function(HealthCategory category, bool enabled) onToggleCategory;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.lg),
              sc.setWidth(AppSpacing.lg),
              sc.setHeight(AppSpacing.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Health data permissions (Read-only)',
                  style: AppTextStyles.title(scheme.onSurface),
                ),
                AppSizedBox.h4,
                Text(
                  platform == NativeHealthPlatform.appleHealth
                      ? 'Choose which metrics to read from Apple Health. Note: iOS does not report read denials; manage access anytime in the Health app.'
                      : 'Select only the categories you want to sync from Health Connect. You can change permissions anytime in system settings.',
                  style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          for (var i = 0; i < HealthCategory.values.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: sc.setWidth(AppSpacing.lg + 36 + AppSpacing.md),
              ),
            _CategoryToggleTile(
              category: HealthCategory.values[i],
              enabled: enabledCategories.contains(HealthCategory.values[i]),
              permissionReport: permissionReport,
              onChanged: (val) =>
                  onToggleCategory(HealthCategory.values[i], val),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryToggleTile extends StatelessWidget {
  const _CategoryToggleTile({
    required this.category,
    required this.enabled,
    required this.permissionReport,
    required this.onChanged,
  });

  final HealthCategory category;
  final bool enabled;
  final HealthPermissionReport? permissionReport;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    String? accessBadge;
    if (permissionReport != null && !permissionReport!.isReadStatusOpaque) {
      if (permissionReport!.grantedCategories.contains(category)) {
        accessBadge = 'Granted';
      } else if (enabled && permissionReport!.hasRequestedBefore) {
        accessBadge = 'Not granted';
      }
    }

    return InkWell(
      onTap: () => onChanged(!enabled),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: sc.setWidth(AppSpacing.lg),
          vertical: sc.setHeight(AppSpacing.sm),
        ),
        child: Row(
          children: [
            Container(
              width: sc.setWidth(36),
              height: sc.setWidth(36),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(sc.radius(10)),
              ),
              alignment: Alignment.center,
              child: Icon(
                category.icon,
                size: sc.setWidth(20),
                color: enabled ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
            AppSizedBox.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          category.label,
                          style: AppTextStyles.body(scheme.onSurface),
                        ),
                      ),
                      if (accessBadge != null) ...[
                        AppSizedBox.w8,
                        AppChip(
                          label: accessBadge,
                          isOutlined: accessBadge != 'Granted',
                        ),
                      ],
                    ],
                  ),
                  AppSizedBox.h2,
                  Text(
                    category.purpose,
                    style: AppTextStyles.smallBody(scheme.onSurfaceVariant)
                        .copyWith(fontSize: sc.setSp(12)),
                  ),
                ],
              ),
            ),
            AppSizedBox.w8,
            Switch(
              value: enabled,
              activeThumbColor: scheme.onPrimary,
              activeTrackColor: scheme.primary,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
