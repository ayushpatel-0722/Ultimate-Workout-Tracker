import 'package:equatable/equatable.dart';

/// Day of the weekly workout split (1 = Monday .. 7 = Sunday).
class RoutineDay extends Equatable {
  const RoutineDay({
    required this.id,
    required this.dayOfWeek,
    required this.name,
    this.isRestDay = false,
    required this.updatedAt,
  });

  final String id;
  final int dayOfWeek;
  final String name;
  final bool isRestDay;
  final DateTime updatedAt;

  factory RoutineDay.fromMap(Map<String, Object?> map) {
    return RoutineDay(
      id: map['id']! as String,
      dayOfWeek: map['day_of_week']! as int,
      name: map['name']! as String,
      isRestDay: (map['is_rest_day']! as int) == 1,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'day_of_week': dayOfWeek,
      'name': name,
      'is_rest_day': isRestDay ? 1 : 0,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  RoutineDay copyWith({
    String? id,
    int? dayOfWeek,
    String? name,
    bool? isRestDay,
    DateTime? updatedAt,
  }) {
    return RoutineDay(
      id: id ?? this.id,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      name: name ?? this.name,
      isRestDay: isRestDay ?? this.isRestDay,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, dayOfWeek, name, isRestDay, updatedAt];
}
