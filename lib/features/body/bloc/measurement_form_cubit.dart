import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ultimateworkouttracker/core/utils/body_calc.dart';
import 'package:ultimateworkouttracker/core/utils/date_utils.dart';
import 'package:ultimateworkouttracker/core/utils/unit_converter.dart';
import 'package:ultimateworkouttracker/data/models/app_settings.dart';
import 'package:ultimateworkouttracker/data/models/body_measurement.dart';
import 'package:ultimateworkouttracker/data/repositories/body_repository.dart';
import 'package:uuid/uuid.dart';

enum FormSaveStatus { idle, saved, dateConflict }

class MeasurementFormState extends Equatable {
  const MeasurementFormState({
    this.isLoading = true,
    this.isEdit = false,
    this.existingEntry,
    this.isFirstEntry = false,
    required this.date,
    this.values = const {},
    this.errors = const {},
    this.source = MeasurementSource.manual,
    this.notes = '',
    this.isDirty = false,
    this.saveStatus = FormSaveStatus.idle,
    this.conflictEntryId,
  });

  final bool isLoading;
  final bool isEdit;
  final BodyMeasurement? existingEntry;
  final bool isFirstEntry;
  final DateTime date;
  final Map<String, String> values;
  final Map<String, String> errors;
  final MeasurementSource source;
  final String notes;
  final bool isDirty;
  final FormSaveStatus saveStatus;
  final String? conflictEntryId;

  MeasurementFormState copyWith({
    bool? isLoading,
    bool? isEdit,
    BodyMeasurement? existingEntry,
    bool? isFirstEntry,
    DateTime? date,
    Map<String, String>? values,
    Map<String, String>? errors,
    MeasurementSource? source,
    String? notes,
    bool? isDirty,
    FormSaveStatus? saveStatus,
    String? conflictEntryId,
  }) {
    return MeasurementFormState(
      isLoading: isLoading ?? this.isLoading,
      isEdit: isEdit ?? this.isEdit,
      existingEntry: existingEntry ?? this.existingEntry,
      isFirstEntry: isFirstEntry ?? this.isFirstEntry,
      date: date ?? this.date,
      values: values ?? this.values,
      errors: errors ?? this.errors,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      isDirty: isDirty ?? this.isDirty,
      saveStatus: saveStatus ?? this.saveStatus,
      conflictEntryId: conflictEntryId ?? this.conflictEntryId,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isEdit,
    existingEntry,
    isFirstEntry,
    date,
    values,
    errors,
    source,
    notes,
    isDirty,
    saveStatus,
    conflictEntryId,
  ];
}

class MeasurementFormCubit extends Cubit<MeasurementFormState> {
  MeasurementFormCubit({
    required BodyRepository bodyRepository,
    this.weightUnit = WeightUnit.kg,
    this.heightUnit = HeightUnit.cm,
  }) : _repo = bodyRepository,
       super(MeasurementFormState(date: DateTime.now()));

  final BodyRepository _repo;
  final WeightUnit weightUnit;
  final HeightUnit heightUnit;

  Future<void> init({String? entryId}) async {
    emit(state.copyWith(isLoading: true));
    final all = await _repo.getAll();
    final isFirst = all.isEmpty;
    final latestHeight = await _repo.latestHeight();

    if (entryId != null) {
      final entry = await _repo.getById(entryId);
      if (entry != null) {
        emit(
          MeasurementFormState(
            isLoading: false,
            isEdit: true,
            existingEntry: entry,
            isFirstEntry: all.length <= 1,
            date: entry.parsedDate,
            values: _valuesFromEntry(entry),
            source: entry.source,
            notes: entry.notes ?? '',
          ),
        );
        return;
      }
    }

    final initialValues = <String, String>{};
    if (latestHeight != null) {
      initialValues['height'] = _fmtLen(latestHeight);
    }

    emit(
      MeasurementFormState(
        isLoading: false,
        isFirstEntry: isFirst,
        date: DateTime.now(),
        values: initialValues,
      ),
    );
  }

  String _fmtW(double kg) {
    final d = UnitConverter.toDisplay(kg, weightUnit);
    return d == d.roundToDouble() ? d.toInt().toString() : d.toStringAsFixed(1);
  }

  String _fmtLen(double cm) {
    final d = UnitConverter.toDisplayLength(cm, heightUnit);
    return d == d.roundToDouble() ? d.toInt().toString() : d.toStringAsFixed(1);
  }

  Map<String, String> _valuesFromEntry(BodyMeasurement e) {
    final m = <String, String>{};
    void addW(String k, double? v) {
      if (v != null) m[k] = _fmtW(v);
    }

    void addL(String k, double? v) {
      if (v != null) m[k] = _fmtLen(v);
    }

    void addRaw(String k, num? v) {
      if (v != null) m[k] = '$v';
    }

    addL('height', e.heightCm);
    addW('weight', e.weightKg);
    addRaw('body_fat_pct', e.bodyFatPct);
    addW('fat_mass', e.fatMassKg);
    addW('skeletal_muscle', e.skeletalMuscleKg);
    addRaw('visceral_fat', e.visceralFatLevel);
    addRaw('body_water', e.bodyWaterPct);
    addW('bone_mass', e.boneMassKg);
    addRaw('bmr', e.bmrKcal);
    addW('fat_right_arm', e.fatRightArmKg);
    addW('fat_left_arm', e.fatLeftArmKg);
    addW('fat_trunk', e.fatTrunkKg);
    addW('fat_right_leg', e.fatRightLegKg);
    addW('fat_left_leg', e.fatLeftLegKg);
    addW('muscle_right_arm', e.muscleRightArmKg);
    addW('muscle_left_arm', e.muscleLeftArmKg);
    addW('muscle_trunk', e.muscleTrunkKg);
    addW('muscle_right_leg', e.muscleRightLegKg);
    addW('muscle_left_leg', e.muscleLeftLegKg);
    addL('neck', e.neckCm);
    addL('chest', e.chestCm);
    addL('shoulders', e.shouldersCm);
    addL('waist', e.waistCm);
    addL('hips', e.hipsCm);
    addL('right_arm', e.rightArmCm);
    addL('left_arm', e.leftArmCm);
    addL('forearm_right', e.forearmRightCm);
    addL('forearm_left', e.forearmLeftCm);
    addL('thigh_right', e.thighRightCm);
    addL('thigh_left', e.thighLeftCm);
    addL('calf_right', e.calfRightCm);
    addL('calf_left', e.calfLeftCm);
    addRaw('resting_hr', e.restingHrBpm);
    return m;
  }

  void updateField(String key, String value) {
    final next = Map<String, String>.from(state.values)..[key] = value;
    final nextErrors = Map<String, String>.from(state.errors)..remove(key);
    emit(
      state.copyWith(
        values: next,
        errors: nextErrors,
        isDirty: true,
        saveStatus: FormSaveStatus.idle,
      ),
    );
  }

  void updateDate(DateTime date) {
    emit(
      state.copyWith(
        date: date,
        isDirty: true,
        saveStatus: FormSaveStatus.idle,
      ),
    );
  }

  void updateSource(MeasurementSource source) {
    emit(state.copyWith(source: source, isDirty: true));
  }

  void updateNotes(String notes) {
    emit(state.copyWith(notes: notes, isDirty: true));
  }

  double? get liveBmi {
    final w = _parseWeightKg('weight');
    final h = _parseLengthCm('height');
    if (w == null) return null;
    return BodyCalc.bmi(weightKg: w, heightCm: h);
  }

  double? _parseDouble(String key) {
    final raw = state.values[key]?.trim();
    if (raw == null || raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  int? _parseInt(String key) {
    final raw = state.values[key]?.trim();
    if (raw == null || raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  double? _parseWeightKg(String key) {
    final v = _parseDouble(key);
    return v == null ? null : UnitConverter.toStorageKg(v, weightUnit);
  }

  double? _parseLengthCm(String key) {
    final v = _parseDouble(key);
    return v == null ? null : UnitConverter.toStorageCm(v, heightUnit);
  }

  bool validate() {
    final errs = <String, String>{};
    final w = _parseWeightKg('weight');
    if (w == null) {
      errs['weight'] = 'Weight is required';
    } else if (w < 20 || w > 300) {
      errs['weight'] = 'Enter 20–300 kg';
    }

    final h = _parseLengthCm('height');
    if (state.isFirstEntry && h == null) {
      errs['height'] = 'Height is required on first entry';
    } else if (h != null && (h < 100 || h > 250)) {
      errs['height'] = 'Enter 100–250 cm';
    }

    final fatPct = _parseDouble('body_fat_pct');
    if (fatPct != null && (fatPct < 2 || fatPct > 70)) {
      errs['body_fat_pct'] = 'Enter 2–70%';
    }

    final visceral = _parseInt('visceral_fat');
    if ((state.values['visceral_fat']?.trim().isNotEmpty ?? false) &&
        (visceral == null || visceral < 1 || visceral > 59)) {
      errs['visceral_fat'] = 'Enter whole number 1–59';
    }

    for (final segKey in [
      'fat_right_arm',
      'fat_left_arm',
      'fat_trunk',
      'fat_right_leg',
      'fat_left_leg',
      'muscle_right_arm',
      'muscle_left_arm',
      'muscle_trunk',
      'muscle_right_leg',
      'muscle_left_leg',
    ]) {
      final v = _parseWeightKg(segKey);
      if (v != null && (v < 0 || v > 60)) {
        errs[segKey] = 'Enter 0–60 kg';
      }
    }

    for (final tapeKey in [
      'neck',
      'chest',
      'shoulders',
      'waist',
      'hips',
      'right_arm',
      'left_arm',
      'forearm_right',
      'forearm_left',
      'thigh_right',
      'thigh_left',
      'calf_right',
      'calf_left',
    ]) {
      final v = _parseLengthCm(tapeKey);
      if (v != null && (v < 10 || v > 250)) {
        errs[tapeKey] = 'Enter 10–250 cm';
      }
    }

    emit(state.copyWith(errors: errs));
    return errs.isEmpty;
  }

  Future<FormSaveStatus> save({bool replaceOnConflict = false}) async {
    if (!validate()) return FormSaveStatus.idle;

    final dateStr = AppDateUtils.toIsoDate(state.date);
    final existingForDate = await _repo.getByDate(dateStr);

    if (existingForDate != null &&
        existingForDate.id != state.existingEntry?.id &&
        !replaceOnConflict) {
      emit(
        state.copyWith(
          saveStatus: FormSaveStatus.dateConflict,
          conflictEntryId: existingForDate.id,
        ),
      );
      return FormSaveStatus.dateConflict;
    }

    final now = DateTime.now();
    final entry = BodyMeasurement(
      id: state.existingEntry?.id ?? 'body_${const Uuid().v4()}',
      date: dateStr,
      heightCm: _parseLengthCm('height'),
      weightKg: _parseWeightKg('weight')!,
      bodyFatPct: _parseDouble('body_fat_pct'),
      fatMassKg: _parseWeightKg('fat_mass'),
      skeletalMuscleKg: _parseWeightKg('skeletal_muscle'),
      visceralFatLevel: _parseInt('visceral_fat'),
      bodyWaterPct: _parseDouble('body_water'),
      boneMassKg: _parseWeightKg('bone_mass'),
      bmrKcal: _parseInt('bmr'),
      fatRightArmKg: _parseWeightKg('fat_right_arm'),
      fatLeftArmKg: _parseWeightKg('fat_left_arm'),
      fatTrunkKg: _parseWeightKg('fat_trunk'),
      fatRightLegKg: _parseWeightKg('fat_right_leg'),
      fatLeftLegKg: _parseWeightKg('fat_left_leg'),
      muscleRightArmKg: _parseWeightKg('muscle_right_arm'),
      muscleLeftArmKg: _parseWeightKg('muscle_left_arm'),
      muscleTrunkKg: _parseWeightKg('muscle_trunk'),
      muscleRightLegKg: _parseWeightKg('muscle_right_leg'),
      muscleLeftLegKg: _parseWeightKg('muscle_left_leg'),
      neckCm: _parseLengthCm('neck'),
      chestCm: _parseLengthCm('chest'),
      shouldersCm: _parseLengthCm('shoulders'),
      waistCm: _parseLengthCm('waist'),
      hipsCm: _parseLengthCm('hips'),
      rightArmCm: _parseLengthCm('right_arm'),
      leftArmCm: _parseLengthCm('left_arm'),
      forearmRightCm: _parseLengthCm('forearm_right'),
      forearmLeftCm: _parseLengthCm('forearm_left'),
      thighRightCm: _parseLengthCm('thigh_right'),
      thighLeftCm: _parseLengthCm('thigh_left'),
      calfRightCm: _parseLengthCm('calf_right'),
      calfLeftCm: _parseLengthCm('calf_left'),
      restingHrBpm: _parseInt('resting_hr'),
      source: state.source,
      notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
      createdAt: state.existingEntry?.createdAt ?? now,
      updatedAt: now,
    );

    if (replaceOnConflict) {
      await _repo.replaceByDate(entry);
    } else if (state.isEdit) {
      await _repo.update(entry);
    } else {
      await _repo.insert(entry);
    }

    emit(state.copyWith(isDirty: false, saveStatus: FormSaveStatus.saved));
    return FormSaveStatus.saved;
  }

  Future<void> deleteEntry(String id) async {
    await _repo.delete(id);
  }
}
