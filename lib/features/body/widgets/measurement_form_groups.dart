import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/constants/app_constants.dart';
import 'package:ultimateworkouttracker/core/theme/app_spacing.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/size_config.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/core/widgets/widgets.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/features/body/bloc/measurement_form_cubit.dart';
import 'package:ultimateworkouttracker/features/body/widgets/form_group.dart';
import 'package:ultimateworkouttracker/features/body/widgets/measurement_field.dart';

/// Collapsible measurement form groups for [MeasurementFormScreen].
class MeasurementFormGroups extends StatelessWidget {
  const MeasurementFormGroups({
    super.key,
    required this.state,
    required this.settings,
    required this.cubit,
    required this.notesController,
    required this.onPickDate,
  });

  final MeasurementFormState state;
  final AppSettings settings;
  final MeasurementFormCubit cubit;
  final TextEditingController notesController;
  final ValueChanged<DateTime> onPickDate;

  @override
  Widget build(BuildContext context) {
    final wUnit = settings.weightUnit == WeightUnit.kg ? 'kg' : 'lb';
    final lUnit = settings.heightUnit == HeightUnit.cm ? 'cm' : 'in';
    final enabled = settings.enabledMeasurementGroups;

    return Column(
      children: [
        _buildBasicGroup(context, wUnit, lUnit),
        if (enabled.contains('scale')) ...[
          AppSizedBox.h12,
          _buildCompositionGroup(wUnit),
        ],
        if (enabled.contains('seg_fat')) ...[
          AppSizedBox.h12,
          _buildSegmentalGroup('Segmental fat', 'fat', wUnit),
        ],
        if (enabled.contains('seg_muscle')) ...[
          AppSizedBox.h12,
          _buildSegmentalGroup('Segmental muscle', 'muscle', wUnit),
        ],
        if (enabled.contains('tape_upper')) ...[
          AppSizedBox.h12,
          _buildTapeUpperGroup(lUnit),
        ],
        if (enabled.contains('tape_lower')) ...[
          AppSizedBox.h12,
          _buildTapeLowerGroup(lUnit),
        ],
        if (enabled.contains('heart_rate')) ...[
          AppSizedBox.h12,
          _buildOtherGroup(),
        ],
      ],
    );
  }

  Widget _buildBasicGroup(BuildContext context, String wUnit, String lUnit) {
    final sc = SizeConfig.instance;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final liveBmi = cubit.liveBmi;
    final bmiCat = liveBmi != null
        ? BodyCalc.bmiCategory(liveBmi, settings.bmiScale)
        : null;

    return FormGroup(
      title: 'Basic',
      initiallyExpanded: true,
      children: [
        Text(
          'Date',
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        AppSizedBox.h4,
        InkWell(
          onTap: () => onPickDate(state.date),
          child: Container(
            height: sc.setHeight(AppSpacing.largeButtonHeight - AppSpacing.xs),
            padding: EdgeInsets.symmetric(
              horizontal: sc.setWidth(AppSpacing.lg),
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(
                sc.radius(AppSpacing.inputRadius),
              ),
              border: Border.all(
                color: scheme.outlineVariant,
                width: AppSpacing.borderWidth,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppDateUtils.formatFullDate(state.date),
                  style: AppTextStyles.numberLarge(scheme.onSurface),
                ),
                Icon(
                  Icons.calendar_today_outlined,
                  size: sc.setWidth(AppSpacing.smallIconSize),
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        AppSizedBox.h12,
        _field(state.isFirstEntry ? 'Height *' : 'Height', 'height', lUnit),
        AppSizedBox.h12,
        _field('Weight *', 'weight', wUnit),
        if (liveBmi != null && bmiCat != null) ...[
          AppSizedBox.h12,
          AppChip(
            label: 'BMI ${liveBmi.toStringAsFixed(1)} · ${bmiCat.label}',
            useSecondaryContainer: true,
            trailingIcon: bmiCat == BmiCategory.normal
                ? Icons.check_circle_outline
                : null,
          ),
        ],
      ],
    );
  }

  Widget _buildCompositionGroup(String wUnit) {
    return FormGroup(
      title: 'Body composition',
      children: [
        _field('Body fat', 'body_fat_pct', '%'),
        AppSizedBox.h12,
        _field('Fat mass', 'fat_mass', wUnit),
        AppSizedBox.h12,
        _field('Skeletal muscle', 'skeletal_muscle', wUnit),
        AppSizedBox.h12,
        _field('Visceral fat level', 'visceral_fat', 'level', isDecimal: false),
        AppSizedBox.h12,
        _field('Body water', 'body_water', '%'),
        AppSizedBox.h12,
        _field('Bone mass', 'bone_mass', wUnit),
        AppSizedBox.h12,
        _field('BMR', 'bmr', 'kcal', isDecimal: false),
      ],
    );
  }

  Widget _buildSegmentalGroup(String title, String prefix, String wUnit) {
    return FormGroup(
      title: title,
      children: [
        _twoCol(
          _field('Right arm', '${prefix}_right_arm', wUnit),
          _field('Left arm', '${prefix}_left_arm', wUnit),
        ),
        AppSizedBox.h12,
        _field('Trunk', '${prefix}_trunk', wUnit),
        AppSizedBox.h12,
        _twoCol(
          _field('Right leg', '${prefix}_right_leg', wUnit),
          _field('Left leg', '${prefix}_left_leg', wUnit),
        ),
      ],
    );
  }

  Widget _buildTapeUpperGroup(String lUnit) {
    return FormGroup(
      title: 'Tape — upper body',
      children: [
        _field('Neck', 'neck', lUnit),
        AppSizedBox.h12,
        _field('Chest', 'chest', lUnit),
        AppSizedBox.h12,
        _field('Shoulders', 'shoulders', lUnit),
        AppSizedBox.h12,
        _twoCol(
          _field('Right arm', 'arm_right', lUnit),
          _field('Left arm', 'arm_left', lUnit),
        ),
        AppSizedBox.h12,
        _twoCol(
          _field('Right forearm', 'forearm_right', lUnit),
          _field('Left forearm', 'forearm_left', lUnit),
        ),
      ],
    );
  }

  Widget _buildTapeLowerGroup(String lUnit) {
    return FormGroup(
      title: 'Tape — lower body & core',
      children: [
        _field('Waist', 'waist', lUnit),
        AppSizedBox.h12,
        _field('Hips', 'hips', lUnit),
        AppSizedBox.h12,
        _twoCol(
          _field('Right thigh', 'thigh_right', lUnit),
          _field('Left thigh', 'thigh_left', lUnit),
        ),
        AppSizedBox.h12,
        _twoCol(
          _field('Right calf', 'calf_right', lUnit),
          _field('Left calf', 'calf_left', lUnit),
        ),
      ],
    );
  }

  Widget _buildOtherGroup() {
    return FormGroup(
      title: 'Other',
      children: [
        _field('Resting heart rate', 'resting_hr', 'bpm', isDecimal: false),
        AppSizedBox.h12,
        AppDropdownField<MeasurementSource>(
          label: 'Source',
          value: state.source,
          items: [
            for (final s in MeasurementSource.values)
              DropdownMenuItem(value: s, child: Text(s.label)),
          ],
          onChanged: (s) {
            if (s != null) cubit.updateSource(s);
          },
        ),
        AppSizedBox.h12,
        AppTextField(
          controller: notesController,
          label: 'Notes',
          hintText: 'Optional notes',
          maxLines: 3,
          maxLength: AppConstants.maxDescriptionLength,
          onChanged: cubit.updateNotes,
        ),
      ],
    );
  }

  Widget _field(
    String label,
    String key,
    String unit, {
    String? hint,
    bool isDecimal = true,
  }) {
    return MeasurementField(
      label: label,
      unitSuffix: unit,
      value: state.values[key] ?? '',
      hintText: hint,
      errorText: state.errors[key],
      allowDecimal: isDecimal,
      onChanged: (v) => cubit.updateField(key, v),
    );
  }

  Widget _twoCol(Widget right, Widget left) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: right),
        AppSizedBox.w8,
        Expanded(child: left),
      ],
    );
  }
}
