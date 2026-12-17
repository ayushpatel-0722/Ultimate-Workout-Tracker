import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/di/injection.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/repositories/category_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/exercise_repository.dart';
import 'package:ultimateworkouttracker/data/repositories/routine_repository.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/add_exercise_cubit.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/add_exercise_step1.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/add_exercise_step2.dart';
import 'package:ultimateworkouttracker/features/routines/widgets/add_exercise_step3.dart';

/// 3-step bottom sheet to add exercises to a routine day.
class AddExerciseSheet extends StatelessWidget {
  const AddExerciseSheet({
    super.key,
    required this.weekday,
    required this.existingExerciseIds,
  });

  final int weekday;
  final Set<String> existingExerciseIds;

  static Future<List<({String exerciseId, int sets})>?> show(
    BuildContext context, {
    required int weekday,
    required Set<String> existingExerciseIds,
  }) {
    final sc = SizeConfig.instance;
    return showModalBottomSheet<List<({String exerciseId, int sets})>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(sc.radius(AppSpacing.sheetTopRadius)),
        ),
      ),
      builder: (_) => BlocProvider(
        create: (_) => AddExerciseCubit(
          categoryRepository: getIt<CategoryRepository>(),
          exerciseRepository: getIt<ExerciseRepository>(),
          routineRepository: getIt<RoutineRepository>(),
          existingExerciseIds: existingExerciseIds,
        )..loadCategories(),
        child: AddExerciseSheet(
          weekday: weekday,
          existingExerciseIds: existingExerciseIds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddExerciseCubit, AddExerciseSheetState>(
      builder: (context, state) {
        final cubit = context.read<AddExerciseCubit>();
        final title = switch (state.step) {
          1 => 'Select category',
          2 => state.selectedCategory?.name ?? 'Select exercises',
          _ => 'Confirm',
        };

        return PopScope(
          canPop: state.selectedCount == 0,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final discard = await AppConfirmDialog.show(
              context,
              title: 'Discard selection?',
              message:
                  'You have ${state.selectedCount} selected ${state.selectedCount == 1 ? 'exercise' : 'exercises'}.',
              confirmLabel: 'Discard',
              isDestructive: true,
            );
            if (discard && context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: AppBottomSheetShell(
            heightFraction: AppConstants.sheetHeightFraction,
            stepLabel: 'Step ${state.step} of 3',
            title: title,
            leading: state.step > 1
                ? AppIconButton(
                    icon: Icons.arrow_back_outlined,
                    tooltip: 'Back',
                    onPressed: () => cubit.goToStep(state.step - 1),
                  )
                : null,
            trailing: state.selectedCount > 0 && state.step == 1
                ? AppButtonText(
                    label: 'Next (${state.selectedCount})',
                    onPressed: () => cubit.goToStep(3),
                  )
                : null,
            child: switch (state.step) {
              1 => AddExerciseStep1(state: state),
              2 => AddExerciseStep2(state: state),
              _ => AddExerciseStep3(weekday: weekday, state: state),
            },
          ),
        );
      },
    );
  }
}
