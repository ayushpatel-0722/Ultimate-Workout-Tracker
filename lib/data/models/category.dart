import 'package:equatable/equatable.dart';

/// Muscle group or training category.
class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    this.colorHex,
    this.iconName,
    required this.sortOrder,
    this.isDefault = false,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? colorHex;
  final String? iconName;
  final int sortOrder;
  final bool isDefault;
  final DateTime createdAt;

  factory Category.fromMap(Map<String, Object?> map) {
    return Category(
      id: map['id']! as String,
      name: map['name']! as String,
      colorHex: map['color_hex'] as String?,
      iconName: map['icon_name'] as String?,
      sortOrder: map['sort_order']! as int,
      isDefault: (map['is_default']! as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'color_hex': colorHex,
      'icon_name': iconName,
      'sort_order': sortOrder,
      'is_default': isDefault ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? colorHex,
    String? iconName,
    int? sortOrder,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      sortOrder: sortOrder ?? this.sortOrder,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    colorHex,
    iconName,
    sortOrder,
    isDefault,
    createdAt,
  ];
}

/// View model pairing a [Category] with its non-archived exercise count.
class CategoryWithCount extends Equatable {
  const CategoryWithCount({
    required this.category,
    required this.exerciseCount,
  });

  final Category category;
  final int exerciseCount;

  @override
  List<Object?> get props => [category, exerciseCount];
}
