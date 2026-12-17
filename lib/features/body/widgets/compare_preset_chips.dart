import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/features/body/bloc/compare_state.dart';

class ComparePresetChips extends StatelessWidget {
  const ComparePresetChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ComparePreset selected;
  final ValueChanged<ComparePreset> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ComparePreset.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppDimens.space8),
        itemBuilder: (context, index) {
          final preset = ComparePreset.values[index];
          final isSel = preset == selected;
          return Center(
            child: Material(
              color: isSel ? scheme.primary : scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                onTap: () => onSelected(preset),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.space12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    border: isSel
                        ? null
                        : Border.all(
                            color: scheme.outlineVariant,
                            width: AppDimens.borderWidth,
                          ),
                  ),
                  child: Text(
                    preset.label,
                    style:
                        AppTextStyles.label(
                          isSel ? scheme.onPrimary : scheme.onSurface,
                        ).copyWith(
                          fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
