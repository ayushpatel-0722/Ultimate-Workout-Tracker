import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/category.dart';
import 'package:ultimateworkouttracker/data/models/exercise.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Dialog for adding an existing exercise from a chosen category
/// to today's workout on Home.
class AddExtraExerciseDialog extends StatefulWidget {
  const AddExtraExerciseDialog({
    super.key,
    required this.categories,
    required this.exercises,
    this.existingExerciseIds = const {},
    this.title,
    this.subtitle,
    this.confirmLabel,
  });

  final List<Category> categories;
  final List<Exercise> exercises;
  final Set<String> existingExerciseIds;
  final String? title;
  final String? subtitle;
  final String? confirmLabel;

  @override
  State<AddExtraExerciseDialog> createState() => _AddExtraExerciseDialogState();
}

class _AddExtraExerciseDialogState extends State<AddExtraExerciseDialog> {
  late final ValueNotifier<String?> _selectedCategoryId;
  late final ValueNotifier<String?> _selectedExerciseId;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = ValueNotifier<String?>(null);
    _selectedExerciseId = ValueNotifier<String?>(null);
  }

  @override
  void dispose() {
    super.dispose();
    _selectedCategoryId.dispose();
    _selectedExerciseId.dispose();
  }

  List<Exercise> _exercisesForCategory(String? categoryId) {
    if (categoryId == null) return const [];
    return widget.exercises
        .where(
          (e) =>
              e.categoryId == categoryId &&
              !e.isArchived &&
              !widget.existingExerciseIds.contains(e.id),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final sc = SizeConfig.instance;

    return AlertDialog(
      title: Text(widget.title ?? l10n.homeAddExtraExerciseTitle),
      content: SizedBox(
        width: sc.setWidth(320),
        child: ValueListenableBuilder<String?>(
          valueListenable: _selectedCategoryId,
          builder: (context, categoryId, _) {
            final filteredExercises = _exercisesForCategory(categoryId);
            final exerciseHint = categoryId == null
                ? 'Select a category first'
                : (filteredExercises.isEmpty
                    ? 'All exercises already added'
                    : 'Select exercise');

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.subtitle != null &&
                    widget.subtitle!.trim().isNotEmpty) ...[
                  Text(
                    widget.subtitle!,
                    style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                  ),
                  AppSizedBox.h12,
                ],
                AppDropdownField<String>(
                  label: 'Category',
                  hint: widget.categories.isEmpty
                      ? 'No categories available'
                      : 'Select category',
                  value: categoryId,
                  items: [
                    for (final cat in widget.categories)
                      DropdownMenuItem<String>(
                        value: cat.id,
                        child: Text(
                          cat.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: widget.categories.isEmpty
                      ? null
                      : (nextCategory) {
                          _selectedCategoryId.value = nextCategory;
                          _selectedExerciseId.value = null;
                        },
                ),
                AppSizedBox.h12,
                ValueListenableBuilder<String?>(
                  valueListenable: _selectedExerciseId,
                  builder: (context, exerciseId, _) {
                    return AppDropdownField<String>(
                      label: 'Exercise',
                      hint: exerciseHint,
                      value: exerciseId,
                      items: [
                        for (final ex in filteredExercises)
                          DropdownMenuItem<String>(
                            value: ex.id,
                            child: Text(
                              ex.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: filteredExercises.isEmpty
                          ? null
                          : (nextExercise) {
                              _selectedExerciseId.value = nextExercise;
                            },
                    );
                  },
                ),
                if (categoryId != null && filteredExercises.isEmpty) ...[
                  AppSizedBox.h8,
                  Text(
                    'Every exercise in this category is already in today\'s workout.',
                    style: AppTextStyles.smallBody(scheme.onSurfaceVariant),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      actions: [
        AppButtonText(
          label: l10n.commonCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: _selectedExerciseId,
          builder: (context, exerciseId, _) {
            return AppButtonPrimary(
              label: widget.confirmLabel ?? l10n.homeAddAction,
              expand: false,
              onPressed: exerciseId == null
                  ? null
                  : () => Navigator.of(context).pop(exerciseId),
            );
          },
        ),
      ],
    );
  }
}
