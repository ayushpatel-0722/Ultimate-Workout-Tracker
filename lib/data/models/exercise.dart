import 'package:equatable/equatable.dart';

/// Exercise definition belonging to a [Category].
class Exercise extends Equatable {
  const Exercise({
    required this.id,
    required this.name,
    required this.categoryId,
    this.notes,
    this.isCustom = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String categoryId;
  final String? notes;
  final bool isCustom;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Exercise.fromMap(Map<String, Object?> map) {
    return Exercise(
      id: map['id']! as String,
      name: map['name']! as String,
      categoryId: map['category_id']! as String,
      notes: map['notes'] as String?,
      isCustom: (map['is_custom']! as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'category_id': categoryId,
      'notes': notes,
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
    bool? isCustom,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      notes: notes ?? this.notes,
      isCustom: isCustom ?? this.isCustom,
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
        isCustom,
        createdAt,
        updatedAt,
      ];
}
