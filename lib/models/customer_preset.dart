class CustomerPreset {
  final int? id;
  final String name;
  final String? address;
  final bool isFavorite;
  final DateTime createdAt;

  CustomerPreset({
    this.id,
    required this.name,
    this.address,
    this.isFavorite = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  CustomerPreset copyWith({
    int? id,
    String? name,
    String? address,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return CustomerPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory CustomerPreset.fromMap(Map<String, Object?> map) {
    return CustomerPreset(
      id: map['id'] as int?,
      name: map['name'] as String,
      address: map['address'] as String?,
      isFavorite: (map['is_favorite'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
