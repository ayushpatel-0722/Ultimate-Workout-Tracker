import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';
import 'package:ultimateworkouttracker/features/routines/bloc/add_exercise_cubit.dart';

class AddExerciseStep3 extends StatelessWidget {
  const AddExerciseStep3({
    super.key,
    required this.weekday,
    required this.state,
  });

  final int weekday;
  final AddExerciseSheetState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;
    final cubit = context.read<AddExerciseCubit>();
    final entries = state.selectedSetsByExerciseId.entries.toList();
    final categoryById = {for (final c in state.categories) c.id: c.name};
    final dayName = AppDateUtils.weekdayName(weekday);

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
            itemCount: entries.length,
            separatorBuilder: (_, _) => AppSizedBox.h8,
            itemBuilder: (_, index) {
              final entry = entries[index];
              final ex = state.selectedExercisesById[entry.key];
              if (ex == null) return const SizedBox.shrink();

              final catName = categoryById[ex.categoryId] ?? '';
              final eq = RoutineExerciseItem.inferEquipment(ex.name);
              final track = RoutineExerciseItem.inferTrackingType(
                ex.name,
                catName,
              );

              return AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ex.name,
                            style: AppTextStyles.title(scheme.onSurface),
                          ),
                          AppSizedBox.h2,
                          Text(
                            '$catName · $eq · $track',
                            style: AppTextStyles.label(scheme.onSurfaceVariant)
                                .copyWith(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    AppSizedBox.w12,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Sets',
                          style: AppTextStyles.label(scheme.onSurfaceVariant),
                        ),
                        AppSizedBox.h4,
                        AppNumberStepper(
                          value: entry.value,
                          min: AppConstants.minSets,
                          max: AppConstants.maxSets,
                          onChanged: (v) =>
                              cubit.setExerciseSets(entry.key, v.toInt()),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
            child: AppButtonPrimary(
              label: 'Add to $dayName',
              onPressed: entries.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(cubit.buildResult()),
            ),
          ),
        ),
      ],
    );
  }
}
