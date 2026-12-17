import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/features/exercises/bloc/exercise_form_cubit.dart';
import 'package:ultimateworkouttracker/features/exercises/widgets/tracking_type_dropdown.dart';
import 'package:ultimateworkouttracker/l10n/app_localizations.dart';

/// Form body for creating or editing an exercise.
class ExerciseForm extends StatefulWidget {
  const ExerciseForm({
    super.key,
    required this.state,
    required this.onSave,
    required this.onArchive,
  });

  final ExerciseFormState state;
  final VoidCallback onSave;
  final VoidCallback onArchive;

  @override
  State<ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<ExerciseForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _repsController;
  late final TextEditingController _descController;
  bool _controllersSeeded = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _repsController = TextEditingController();
    _descController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant ExerciseForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _seedIfNeeded();
  }

  void _seedIfNeeded() {
    if (!_controllersSeeded && !widget.state.isLoading) {
      _nameController.text = widget.state.name;
      _repsController.text = widget.state.defaultRepsText;
      _descController.text = widget.state.description;
      _controllersSeeded = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _repsController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _seedIfNeeded();
    final sc = SizeConfig.instance;
    final cubit = context.read<ExerciseFormCubit>();
    final state = widget.state;
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
            children: [
              _buildNameField(state, cubit),
              AppSizedBox.h16,
              _buildCategoryDropdown(state, cubit),
              AppSizedBox.h16,
              _buildEquipmentDropdown(state, cubit),
              AppSizedBox.h16,
              TrackingTypeDropdown(
                value: state.trackingType,
                onChanged: cubit.updateTrackingType,
              ),
              if (state.showTrackingTypeWarning) ...[
                AppSizedBox.h8,
                _buildTrackingWarning(context, state),
              ],
              AppSizedBox.h16,
              if (!state.trackingType.isSingleBlock) ...[
                _buildDefaultSetsRow(context, state, cubit),
                AppSizedBox.h16,
              ],
              if (!state.trackingType.isCardio) ...[
                _buildTargetField(context, state, cubit),
                AppSizedBox.h16,
              ],
              _buildDescriptionField(cubit),
              if (state.isEdit &&
                  !(state.existingExercise?.isArchived ?? false)) ...[
                AppSizedBox.h24,
                _buildArchiveSection(context, l10n),
              ],
            ],
          ),
        ),
        _buildSaveFooter(sc, l10n, state.isValid),
      ],
    );
  }

  Widget _buildNameField(ExerciseFormState state, ExerciseFormCubit cubit) {
    return AppTextField(
      controller: _nameController,
      label: 'Exercise name *',
      hintText: 'e.g. Smith Machine Squat',
      helperText: '2–50 characters',
      errorText: state.nameError,
      maxLength: AppConstants.maxExerciseNameLength,
      textCapitalization: TextCapitalization.words,
      onChanged: cubit.updateName,
    );
  }

  Widget _buildCategoryDropdown(
    ExerciseFormState state,
    ExerciseFormCubit cubit,
  ) {
    return AppDropdownField<String>(
      label: 'Category / Type *',
      value: state.categoryId,
      items: [
        for (final cat in state.categories)
          DropdownMenuItem(value: cat.id, child: Text(cat.name)),
      ],
      onChanged: (val) {
        if (val != null) cubit.updateCategory(val);
      },
    );
  }

  Widget _buildEquipmentDropdown(
    ExerciseFormState state,
    ExerciseFormCubit cubit,
  ) {
    final current = EquipmentOptions.all.contains(state.equipment)
        ? state.equipment
        : EquipmentOptions.all.last;
    return AppDropdownField<String>(
      label: 'Equipment',
      value: current,
      items: [
        for (final eq in EquipmentOptions.all)
          DropdownMenuItem(value: eq, child: Text(eq)),
      ],
      onChanged: (val) {
        if (val != null) cubit.updateEquipment(val);
      },
    );
  }

  Widget _buildTrackingWarning(BuildContext context, ExerciseFormState state) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      backgroundColor: scheme.secondaryContainer,
      borderColor: Colors.transparent,
      padding: EdgeInsets.all(SizeConfig.instance.setWidth(AppSpacing.md)),
      child: Text(
        'Old logs keep their values. New logs use ${state.trackingType.label} fields.',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: scheme.onSecondaryContainer),
      ),
    );
  }

  Widget _buildDefaultSetsRow(
    BuildContext context,
    ExerciseFormState state,
    ExerciseFormCubit cubit,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Default set count',
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        AppNumberStepper(
          value: state.defaultSets,
          min: AppConstants.minSets,
          max: AppConstants.maxSets,
          onChanged: (v) => cubit.updateDefaultSets(v.toInt()),
        ),
      ],
    );
  }

  Widget _buildTargetField(
    BuildContext context,
    ExerciseFormState state,
    ExerciseFormCubit cubit,
  ) {
    return AppTextField(
      controller: _repsController,
      label: state.trackingType.usesDurationTarget
          ? 'Target time (optional)'
          : 'Target reps (optional)',
      hintText: state.trackingType.usesDurationTarget
          ? 'e.g. 60 (seconds)'
          : 'e.g. 10',
      keyboardType: TextInputType.number,
      onChanged: cubit.updateDefaultReps,
    );
  }

  Widget _buildDescriptionField(ExerciseFormCubit cubit) {
    return AppTextField(
      controller: _descController,
      label: 'Details / Description',
      hintText: 'Form cues, setup notes, or tips (optional)',
      maxLines: 4,
      maxLength: AppConstants.maxDescriptionLength,
      onChanged: cubit.updateDescription,
    );
  }

  Widget _buildArchiveSection(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        children: [
          AppButtonText(
            label: l10n.exercisesArchiveButton,
            isDestructive: true,
            onPressed: () async {
              final ok = await AppConfirmDialog.show(
                context,
                title: 'Archive exercise?',
                message: l10n.exercisesArchiveHelper,
                confirmLabel: 'Archive',
                isDestructive: true,
              );
              if (ok) widget.onArchive();
            },
          ),
          Text(
            l10n.exercisesArchiveHelper,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveFooter(SizeConfig sc, AppLocalizations l10n, bool isValid) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(sc.setWidth(AppSpacing.pageMargin)),
        child: AppButtonPrimary(
          label: l10n.exercisesSaveButton,
          onPressed: isValid ? widget.onSave : null,
        ),
      ),
    );
  }
}
