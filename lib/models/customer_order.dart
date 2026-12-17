import 'order_item.dart';

class CustomerOrder {
  final int? id;
  final String receiptNumber;
  final String customerName;
  final int totalAmount;
  final bool isPaid;
  final DateTime createdAt;
  final DateTime? paidAt;
  final List<OrderItem> items;

  CustomerOrder({
    this.id,
    required this.receiptNumber,
    required this.customerName,
    required this.totalAmount,
    this.isPaid = false,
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
    int? totalAmount,
    bool? isPaid,
    DateTime? createdAt,
    DateTime? paidAt,
    List<OrderItem>? items,
  }) {
    return CustomerOrder(
      id: id ?? this.id,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      customerName: customerName ?? this.customerName,
      totalAmount: totalAmount ?? this.totalAmount,
      isPaid: isPaid ?? this.isPaid,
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
      'total_amount': totalAmount,
      'is_paid': isPaid ? 1 : 0,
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
      totalAmount: map['total_amount'] as int,
      isPaid: (map['is_paid'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      paidAt: paidAtMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(paidAtMillis)
          : null,
      items: items,
    );
  }
}
