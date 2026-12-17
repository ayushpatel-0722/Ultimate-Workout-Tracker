import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Search field "Search exercise (e.g. Bench)" + square filter button
/// showing a small amber dot when any filter is active.
class HistorySearchBar extends StatelessWidget {
  const HistorySearchBar({
    super.key,
    required this.controller,
    required this.hasActiveFilters,
    required this.onSearchChanged,
    required this.onOpenFilters,
  });

  final TextEditingController controller;
  final bool hasActiveFilters;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final sc = SizeConfig.instance;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Expanded(
          child: AppTextField(
            controller: controller,
            hintText: l10n.historySearchHint,
            prefixIcon: const Icon(Icons.search_outlined),
            onChanged: onSearchChanged,
            suffixIcon: controller.text.isNotEmpty
                ? AppIconButton(
                    icon: Icons.close_outlined,
                    tooltip: 'Clear search',
                    onPressed: () {
                      controller.clear();
                      onSearchChanged('');
                    },
                  )
                : null,
          ),
        ),
        AppSizedBox.w8,
        Stack(
          children: [
            SizedBox(
              width: sc.minTapTarget,
              height: sc.minTapTarget,
              child: OutlinedButton(
                onPressed: onOpenFilters,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: scheme.surfaceContainerHigh,
                  side: BorderSide(
                    color: hasActiveFilters
                        ? scheme.primary
                        : scheme.outlineVariant,
                    width: AppSpacing.borderWidth,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      sc.radius(AppSpacing.inputRadius),
                    ),
                  ),
                ),
                child: Icon(
                  Icons.tune_outlined,
                  color: hasActiveFilters ? scheme.primary : scheme.onSurface,
                ),
              ),
            ),
            if (hasActiveFilters)
              Positioned(
                top: sc.setHeight(AppSpacing.sm),
                right: sc.setWidth(AppSpacing.sm),
                child: Container(
                  width: sc.setWidth(AppSpacing.sm),
                  height: sc.setWidth(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
