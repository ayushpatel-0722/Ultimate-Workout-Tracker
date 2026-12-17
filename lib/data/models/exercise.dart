import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:ultimateworkouttracker/core/utils/tracking_types.dart';
import 'package:ultimateworkouttracker/data/models/routine_exercise_item.dart';

/// Exercise definition belonging to a [Category].
class Exercise extends Equatable {
  const Exercise({
    required this.id,
    required this.name,
    required this.categoryId,
    this.notes,
    this.equipment = 'Barbell',
    this.trackingType = TrackingType.weightReps,
    this.defaultSets = 3,
    this.defaultReps,
    this.defaultDurationSec,
    this.defaultDistanceM,
    this.targetText,
    this.description,
    this.isCustom = false,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String categoryId;
  final String? notes;
  final String equipment;
  final TrackingType trackingType;
  final int defaultSets;
  final int? defaultReps;
  final int? defaultDurationSec;
  final int? defaultDistanceM;
  final String? targetText;
  final String? description;
  final bool isCustom;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Exercise.fromMap(Map<String, Object?> map) {
    final name = map['name']! as String;
    final categoryId = map['category_id']! as String;
    final rawNotes = map['notes'] as String?;

    var equipment = RoutineExerciseItem.inferEquipment(name);
    var trackingType = TrackingType.inferFromName(name, categoryId: categoryId);
    var defaultSets = trackingType.isSingleBlock ? 1 : 3;
    int? defaultReps;
    int? defaultDurationSec;
    int? defaultDistanceM;
    String? targetText;
    String? description;
    var isArchived = false;

    if (rawNotes != null && rawNotes.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(rawNotes) as Map<String, dynamic>;
        equipment = (decoded['equipment'] as String?) ?? equipment;
        trackingType = TrackingType.fromId(decoded['tracking_type'] as String?);
        defaultSets = (decoded['default_sets'] as int?) ?? defaultSets;
        defaultReps = decoded['default_reps'] as int?;
        defaultDurationSec = decoded['default_duration_sec'] as int?;
        defaultDistanceM = decoded['default_distance_m'] as int?;
        targetText = decoded['target_text'] as String?;
        description = decoded['description'] as String?;
        isArchived = (decoded['is_archived'] as bool?) ?? false;
      } catch (_) {
        description = rawNotes;
      }
    } else if (rawNotes != null) {
      isArchived = rawNotes.toLowerCase().contains('[archived]');
      description = isArchived ? null : rawNotes;
    }

    return Exercise(
      id: map['id']! as String,
      name: name,
      categoryId: categoryId,
      notes: rawNotes,
      equipment: equipment,
      trackingType: trackingType,
      defaultSets: defaultSets,
      defaultReps: defaultReps,
      defaultDurationSec: defaultDurationSec,
      defaultDistanceM: defaultDistanceM,
      targetText: targetText,
      description: description,
      isCustom: (map['is_custom']! as int) == 1,
      isArchived: isArchived,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
    );
  }

  String _encodeNotes() {
    final payload = <String, dynamic>{
      'equipment': equipment,
      'tracking_type': trackingType.id,
      'default_sets': defaultSets,
      if (defaultReps != null) 'default_reps': defaultReps,
      if (defaultDurationSec != null) 'default_duration_sec': defaultDurationSec,
      if (defaultDistanceM != null) 'default_distance_m': defaultDistanceM,
      if (targetText != null && targetText!.trim().isNotEmpty)
        'target_text': targetText!.trim(),
      if (description != null && description!.trim().isNotEmpty)
        'description': description!.trim(),
      'is_archived': isArchived,
      if (isArchived) 'tag': '[archived]',
    };
    return jsonEncode(payload);
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'category_id': categoryId,
      'notes': _encodeNotes(),
      'is_custom': isCustom ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  Exercise copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? notes,
    String? equipment,
    TrackingType? trackingType,
    int? defaultSets,
    int? defaultReps,
    bool clearDefaultReps = false,
    int? defaultDurationSec,
    int? defaultDistanceM,
    String? targetText,
    String? description,
    bool clearDescription = false,
    bool? isCustom,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      notes: notes ?? this.notes,
      equipment: equipment ?? this.equipment,
      trackingType: trackingType ?? this.trackingType,
      defaultSets: defaultSets ?? this.defaultSets,
      defaultReps: clearDefaultReps ? null : (defaultReps ?? this.defaultReps),
      defaultDurationSec: defaultDurationSec ?? this.defaultDurationSec,
      defaultDistanceM: defaultDistanceM ?? this.defaultDistanceM,
      targetText: targetText ?? this.targetText,
      description: clearDescription ? null : (description ?? this.description),
      isCustom: isCustom ?? this.isCustom,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    categoryId,
    notes,
    equipment,
    trackingType,
    defaultSets,
    defaultReps,
    defaultDurationSec,
    defaultDistanceM,
    targetText,
    description,
    isCustom,
    isArchived,
    createdAt,
    updatedAt,
  ];
}
