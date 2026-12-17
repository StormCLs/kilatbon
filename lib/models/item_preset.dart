class ItemPreset {
  final int? id;
  final String name;
  final int defaultPrice;
  final bool isFavorite;
  final DateTime createdAt;

  ItemPreset({
    this.id,
    required this.name,
    required this.defaultPrice,
    this.isFavorite = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  ItemPreset copyWith({
    int? id,
    String? name,
    int? defaultPrice,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return ItemPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      defaultPrice: defaultPrice ?? this.defaultPrice,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'default_price': defaultPrice,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ItemPreset.fromMap(Map<String, Object?> map) {
    return ItemPreset(
      id: map['id'] as int?,
      name: map['name'] as String,
      defaultPrice: map['default_price'] as int,
      isFavorite: (map['is_favorite'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
