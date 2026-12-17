/// Supported exercise tracking modes, labels, units, and field behavior.
enum TrackingType {
  weightReps(
    id: 'weight_reps',
    label: 'Weight + Reps',
    usesWeight: true,
    isSingleBlock: false,
    usesDurationTarget: false,
  ),
  repsOnly(
    id: 'reps_only',
    label: 'Reps only',
    usesWeight: false,
    isSingleBlock: false,
    usesDurationTarget: false,
  ),
  setsTime(
    id: 'sets_time',
    label: 'Sets + Time',
    usesWeight: false,
    isSingleBlock: false,
    usesDurationTarget: true,
  ),
  time(
    id: 'time',
    label: 'Time',
    usesWeight: false,
    isSingleBlock: true,
    usesDurationTarget: true,
  ),
  treadmill(
    id: 'treadmill',
    label: 'Treadmill',
    usesWeight: false,
    isSingleBlock: true,
    usesDurationTarget: false,
  ),
  elliptical(
    id: 'elliptical',
    label: 'Elliptical',
    usesWeight: false,
    isSingleBlock: true,
    usesDurationTarget: false,
  ),
  stairClimber(
    id: 'stair_climber',
    label: 'Stair Climber',
    usesWeight: false,
    isSingleBlock: true,
    usesDurationTarget: false,
  ),
  distanceTime(
    id: 'distance_time',
    label: 'Distance + Time',
    usesWeight: false,
    isSingleBlock: true,
    usesDurationTarget: false,
  );

  const TrackingType({
    required this.id,
    required this.label,
    required this.usesWeight,
    required this.isSingleBlock,
    required this.usesDurationTarget,
  });

  final String id;
  final String label;
  final bool usesWeight;
  final bool isSingleBlock;
  final bool usesDurationTarget;

  bool get isCardio =>
      this == TrackingType.treadmill ||
      this == TrackingType.elliptical ||
      this == TrackingType.stairClimber ||
      this == TrackingType.distanceTime;

  static TrackingType fromId(String? id) {
    for (final t in values) {
      if (t.id == id) return t;
    }
    return TrackingType.weightReps;
  }

  static TrackingType inferFromName(String name, {String categoryId = ''}) {
    final lower = name.toLowerCase();
    if (lower.contains('treadmill')) return TrackingType.treadmill;
    if (lower.contains('elliptical')) return TrackingType.elliptical;
    if (lower.contains('stair')) return TrackingType.stairClimber;
    if (lower.contains('rowing') || categoryId == 'cat_cardio') {
      return TrackingType.distanceTime;
    }
    if (lower.contains('plank')) return TrackingType.setsTime;
    if (lower.contains('push-up') || lower.contains('pull-up')) {
      return TrackingType.repsOnly;
    }
    return TrackingType.weightReps;
  }
}

enum EquipmentType {
  barbell('Barbell'),
  dumbbell('Dumbbell'),
  machine('Machine'),
  cable('Cable'),
  bodyweight('Bodyweight'),
  kettlebell('Kettlebell'),
  resistanceBand('Resistance Band'),
  smithMachine('Smith Machine'),
  plate('Plate'),
  medicineBall('Medicine Ball'),
  other('Other');

  const EquipmentType(this.label);
  final String label;

  static EquipmentType fromLabel(String? value) {
    for (final t in values) {
      if (t.label.toLowerCase() == value?.trim().toLowerCase()) return t;
    }
    return EquipmentType.other;
  }
}

abstract final class EquipmentOptions {
  static final List<String> all = [
    for (final e in EquipmentType.values) e.label,
  ];
}
