import 'package:kilatbon/models/customer_preset.dart';

import 'order_item.dart';

class CustomerOrder {
  final int? id;
  final String receiptNumber;
  final String customerName;
  final String? customerAddress;
  final int totalAmount;
  final bool isPaid;
  final bool isExported;
  final DateTime createdAt;
  final DateTime? paidAt;
  final List<OrderItem> items;

  CustomerOrder({
    this.id,
    required this.receiptNumber,
    required this.customerName,
    this.customerAddress,
    required this.totalAmount,
    this.isPaid = false,
    this.isExported = false,
    DateTime? createdAt,
    this.paidAt,
    this.items = const [],
  }) : createdAt = createdAt ?? DateTime.now();

  int get calculatedTotal =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  String get paymentStatusLabel => isPaid ? 'Lunas' : 'Belum Lunas';

  CustomerOrder copyWith({
    int? id,
    String? receiptNumber,
    String? customerName,
    String? customerAddress,
    int? totalAmount,
    bool? isPaid,
    bool? isExported,
    DateTime? createdAt,
    DateTime? paidAt,
    List<OrderItem>? items,
  }) {
    return CustomerOrder(
      id: id ?? this.id,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      customerName: customerName ?? this.customerName,
      customerAddress: customerAddress ?? this.customerAddress,
      totalAmount: totalAmount ?? this.totalAmount,
      isPaid: isPaid ?? this.isPaid,
      isExported: isExported ?? this.isExported,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
      items: items ?? this.items,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'receipt_number': receiptNumber,
      'customer_name': customerName,
      'customer_address': customerAddress,
      'total_amount': totalAmount,
      'is_paid': isPaid ? 1 : 0,
      'is_exported': isExported ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
      'paid_at': paidAt?.millisecondsSinceEpoch,
    };
  }

  factory CustomerOrder.fromMap(
    Map<String, Object?> map, {
    List<OrderItem> items = const [],
  }) {
    final paidAtMillis = map['paid_at'] as int?;
    return CustomerOrder(
      id: map['id'] as int?,
      receiptNumber: map['receipt_number'] as String,
      customerName: map['customer_name'] as String,
      customerAddress: map['customer_address'] as String?,
      totalAmount: map['total_amount'] as int,
      isPaid: (map['is_paid'] as int) == 1,
      isExported: (map['is_exported'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      paidAt: paidAtMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(paidAtMillis)
          : null,
      items: items,
    );
  }

  factory CustomerOrder.fromPreset(CustomerPreset customerPreset) {
    return CustomerOrder(
      receiptNumber: '',
      customerName: customerPreset.name,
      customerAddress: customerPreset.address,
      totalAmount: 0,
      isPaid: false,
      isExported: false,
      createdAt: DateTime.now(),
      items: [],
    );
  }
}
