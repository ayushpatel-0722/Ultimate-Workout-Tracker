import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/add_exercise_cubit.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/category_group_card.dart';

class AddExerciseStep1 extends StatelessWidget {
  const AddExerciseStep1({super.key, required this.state});

  final AddExerciseSheetState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return AppStateSwitcher(
      child: state.isLoading
          ? const KeyedSubtree(
              key: ValueKey('step1_loading'),
              child: AppScreenSkeleton(layout: AppSkeletonLayout.categories),
            )
          : KeyedSubtree(
              key: const ValueKey('step1_loaded'),
              child: GridView.builder(
                padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: sc.setHeight(AppSpacing.sm),
                  crossAxisSpacing: sc.setWidth(AppSpacing.sm),
                  childAspectRatio: 0.95,
                ),
                itemCount: state.categories.length,
                itemBuilder: (context, index) {
                  final cat = state.categories[index];
                  final count = state.categoryCounts[cat.id] ?? 0;
                  final isSelected = state.selectedCategoryId == cat.id;

                  return AppCard(
                    borderColor: isSelected
                        ? scheme.primary
                        : scheme.outlineVariant,
                    padding: EdgeInsets.all(sc.setWidth(AppSpacing.md)),
                    onTap: () =>
                        context.read<AddExerciseCubit>().selectCategory(cat.id),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          categoryIconFromName(cat.iconName),
                          size: sc.setWidth(AppSpacing.iconSize),
                          color: isSelected
                              ? scheme.primary
                              : scheme.onSecondaryContainer,
                        ),
                        AppSizedBox.h8,
                        Text(
                          cat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.smallBody(scheme.onSurface)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        AppSizedBox.h2,
                        Text(
                          '$count',
                          style: AppTextStyles.numberSmall(
                            scheme.onSurfaceVariant,
                          ).copyWith(fontSize: sc.setSp(12)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
