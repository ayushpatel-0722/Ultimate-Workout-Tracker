import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/seed/routine_templates.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Bottom sheet listing pre-built weekly templates with Mon-Sun previews.
class TemplatePickerSheet extends StatelessWidget {
  const TemplatePickerSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(
            SizeConfig.instance.radius(AppSpacing.sheetTopRadius),
          ),
        ),
      ),
      builder: (_) => const TemplatePickerSheet(),
    );
  }

  Future<void> _confirmAndApply(
    BuildContext context,
    RoutineTemplate template,
  ) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Load ${template.name}?',
      message: 'This replaces your whole week.',
      confirmLabel: AppLocalizations.of(context).commonApply,
    );
    if (!confirmed || !context.mounted) return;
    Navigator.of(context).pop(template.id);
  }

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final l10n = AppLocalizations.of(context);

    return AppBottomSheetShell(
      title: l10n.routinesLoadTemplate,
      heightFraction: AppConstants.sheetHeightFraction,
      trailing: AppIconButton(
        icon: Icons.close_outlined,
        tooltip: l10n.commonClose,
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: ListView.separated(
        padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
        itemCount: RoutineTemplates.all.length,
        separatorBuilder: (_, _) => AppSizedBox.h12,
        itemBuilder: (context, index) {
          return _buildTemplateCard(context, RoutineTemplates.all[index]);
        },
      ),
    );
  }

  Widget _buildTemplateCard(BuildContext context, RoutineTemplate template) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppCard(
      onTap: () => _confirmAndApply(context, template),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            template.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSizedBox.h4,
          Text(
            template.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          AppSizedBox.h12,
          Wrap(
            spacing: sc.setWidth(AppSpacing.xs),
            runSpacing: sc.setHeight(AppSpacing.xs),
            children: [
              for (final d in template.days)
                AppChip(
                  label:
                      '${AppDateUtils.weekdayShort(d.weekday)}: ${d.subtitle}',
                  isSelected: !d.isRestDay,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
