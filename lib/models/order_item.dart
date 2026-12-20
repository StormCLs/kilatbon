import 'package:kilatbon/models/item_preset.dart';

class OrderItem {
  final int? id;
  final int? orderId;
  final String itemName;
  final bool isCustom;
  final int? quantity;
  final int? unitPrice;
  final String? customQty;
  final int totalPrice;

  const OrderItem._({
    this.id,
    this.orderId,
    required this.itemName,
    required this.isCustom,
    this.quantity,
    this.unitPrice,
    this.customQty,
    required this.totalPrice,
  });

  /// Mode 1: Harga dihitung dari quantity (bilangan bulat) x harga satuan.
  factory OrderItem.perUnit({
    int? id,
    int? orderId,
    required String itemName,
    required int quantity,
    required int unitPrice,
  }) {
    assert(quantity > 0, 'quantity harus lebih dari 0');
    assert(unitPrice >= 0, 'unitPrice tidak boleh negatif');
    return OrderItem._(
      id: id,
      orderId: orderId,
      itemName: itemName,
      isCustom: false,
      quantity: quantity,
      unitPrice: unitPrice,
      totalPrice: quantity * unitPrice,
    );
  }

  /// Mode 2: Input kustom / patokan (jumlah teks opsional + total langsung).
  factory OrderItem.custom({
    int? id,
    int? orderId,
    required String itemName,
    String? customQty,
    required int totalPrice,
  }) {
    assert(totalPrice >= 0, 'totalPrice tidak boleh negatif');
    final trimmedQty = customQty?.trim();
    return OrderItem._(
      id: id,
      orderId: orderId,
      itemName: itemName,
      isCustom: true,
      customQty: (trimmedQty == null || trimmedQty.isEmpty) ? null : trimmedQty,
      totalPrice: totalPrice,
    );
  }

  OrderItem copyWith({
    int? id,
    int? orderId,
  }) {
    return OrderItem._(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      itemName: itemName,
      isCustom: isCustom,
      quantity: quantity,
      unitPrice: unitPrice,
      customQty: customQty,
      totalPrice: totalPrice,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'item_name': itemName,
      'is_custom': isCustom ? 1 : 0,
      'quantity': quantity,
      'unit_price': unitPrice,
      'custom_qty': customQty,
      'total_price': totalPrice,
    };
  }

  factory OrderItem.fromMap(Map<String, Object?> map) {
    final isCustom = (map['is_custom'] as int) == 1;
    if (isCustom) {
      return OrderItem.custom(
        id: map['id'] as int?,
        orderId: map['order_id'] as int?,
        itemName: map['item_name'] as String,
        customQty: map['custom_qty'] as String?,
        totalPrice: map['total_price'] as int,
      );
    }

    return OrderItem._(
      id: map['id'] as int?,
      orderId: map['order_id'] as int?,
      itemName: map['item_name'] as String,
      isCustom: false,
      quantity: map['quantity'] as int,
      unitPrice: map['unit_price'] as int,
      totalPrice: map['total_price'] as int,
    );
  }

  factory OrderItem.fromPreset(ItemPreset preset) {
    return OrderItem.perUnit(
      itemName: preset.name,
      quantity: 1,
      unitPrice: preset.defaultPrice,
    );
  }
}
