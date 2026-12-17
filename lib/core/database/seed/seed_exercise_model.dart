import 'dart:convert';

import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';

/// Immutable definition of a built-in seeded exercise.
class SeedExercise {
  const SeedExercise({
    required this.id,
    required this.name,
    required this.categoryName,
    required this.equipment,
    required this.trackingType,
    required this.defaultSets,
    this.defaultReps,
    required this.targetText,
    required this.description,
    this.defaultDurationSec,
    this.defaultDistanceM,
  });

  final String id;
  final String name;
  final String categoryName;
  final String equipment;
  final TrackingType trackingType;
  final int defaultSets;
  final int? defaultReps;
  final String targetText;
  final String description;
  final int? defaultDurationSec;
  final int? defaultDistanceM;

  String get categoryId => switch (categoryName) {
        'Chest' => 'cat_chest',
        'Back' => 'cat_back',
        'Shoulders' => 'cat_shoulders',
        'Biceps' => 'cat_biceps',
        'Triceps' => 'cat_triceps',
        'Forearms' => 'cat_forearms',
        'Legs' => 'cat_legs',
        'Calves' => 'cat_calves',
        'Abs / Core' => 'cat_core',
        'Cardio' => 'cat_cardio',
        'Full Body / Functional' => 'cat_full_body',
        'Stretching / Mobility' => 'cat_stretching',
        _ => 'cat_chest',
      };

  String encodeNotes({bool isArchived = false}) {
    final payload = <String, dynamic>{
      'equipment': equipment,
      'tracking_type': trackingType.id,
      'default_sets': defaultSets,
      if (defaultReps != null) 'default_reps': defaultReps,
      if (defaultDurationSec != null) 'default_duration_sec': defaultDurationSec,
      if (defaultDistanceM != null) 'default_distance_m': defaultDistanceM,
      if (targetText.isNotEmpty) 'target_text': targetText,
      if (description.isNotEmpty) 'description': description,
      'is_archived': isArchived,
      if (isArchived) 'tag': '[archived]',
    };
    return jsonEncode(payload);
  }
}
