import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/routes/app_page_route.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/features/exercises/view/exercise_form_page.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/add_exercise_cubit.dart';

class AddExerciseStep2 extends StatefulWidget {
  const AddExerciseStep2({super.key, required this.state});

  final AddExerciseSheetState state;

  @override
  State<AddExerciseStep2> createState() => _AddExerciseStep2State();
}

class _AddExerciseStep2State extends State<AddExerciseStep2> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateForm(BuildContext context) async {
    final categoryId = widget.state.selectedCategoryId;
    if (categoryId == null) return;

    final savedId = await Navigator.of(context).push<String>(
      AppPageRoute<String>(
        builder: (_) => ExerciseFormPage(initialCategoryId: categoryId),
      ),
    );
    if (savedId == null || !context.mounted) return;

    final created = await getIt<ExerciseRepository>().getExerciseById(savedId);
    if (created != null && context.mounted) {
      await context.read<AddExerciseCubit>().onExerciseCreated(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final cubit = context.read<AddExerciseCubit>();
    final exercises = widget.state.filteredExercises;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            sc.setWidth(AppSpacing.pageMargin),
            sc.setHeight(AppSpacing.md),
            sc.setWidth(AppSpacing.pageMargin),
            sc.setHeight(AppSpacing.sm),
          ),
          child: AppTextField(
            controller: _searchController,
            prefixIcon: const Icon(Icons.search_outlined),
            hintText: 'Search exercises',
            onChanged: cubit.updateSearch,
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.sm),
            ),
            child: AppButtonText(
              label: '+ Create new exercise',
              icon: Icons.add_outlined,
              onPressed: () => _openCreateForm(context),
            ),
          ),
        ),
        Expanded(
          child: AppStateSwitcher(
            child: widget.state.isLoading
                ? const KeyedSubtree(
                    key: ValueKey('step2_loading'),
                    child: AppScreenSkeleton(
                      layout: AppSkeletonLayout.exercises,
                    ),
                  )
                : KeyedSubtree(
                    key: const ValueKey('step2_loaded'),
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: sc.setWidth(AppSpacing.sm),
                      ),
                      itemCount: exercises.length,
                      itemBuilder: (_, index) {
                        final ex = exercises[index];
                        final alreadyAdded = widget.state.existingExerciseIds
                            .contains(ex.id);
                        final isChecked = widget
                            .state
                            .selectedSetsByExerciseId
                            .containsKey(ex.id);
                        final catName =
                            widget.state.selectedCategory?.name ?? '';
                        final eq = RoutineExerciseItem.inferEquipment(ex.name);
                        final track = RoutineExerciseItem.inferTrackingType(
                          ex.name,
                          catName,
                        );

                        return CheckboxListTile(
                          value: alreadyAdded || isChecked,
                          onChanged: alreadyAdded
                              ? null
                              : (_) => cubit.toggleExercise(ex),
                          activeColor: scheme.primary,
                          checkColor: scheme.onPrimary,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ex.name,
                                  style: AppTextStyles.body(
                                    alreadyAdded
                                        ? scheme.onSurfaceVariant
                                        : scheme.onSurface,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                              if (alreadyAdded)
                                const AppChip(
                                  label: 'Added',
                                  useSecondaryContainer: true,
                                ),
                            ],
                          ),
                          subtitle: Text(
                            '$eq · $track',
                            style: AppTextStyles.label(
                              scheme.onSurfaceVariant,
                            ).copyWith(fontWeight: FontWeight.w500),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
            child: AppButtonPrimary(
              label: 'Next (${widget.state.selectedCount} selected)',
              onPressed: widget.state.selectedCount == 0
                  ? null
                  : () => cubit.goToStep(3),
            ),
          ),
        ),
      ],
    );
  }
}
