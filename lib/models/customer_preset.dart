class CustomerPreset {
  final int? id;
  final String name;
  final String? phone;
  final bool isFavorite;
  final DateTime createdAt;

  CustomerPreset({
    this.id,
    required this.name,
    this.phone,
    this.isFavorite = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  CustomerPreset copyWith({
    int? id,
    String? name,
    String? phone,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return CustomerPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory CustomerPreset.fromMap(Map<String, Object?> map) {
    return CustomerPreset(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String?,
      isFavorite: (map['is_favorite'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
