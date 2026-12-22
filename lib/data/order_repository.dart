import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/models/order_form_draft.dart';
import 'package:kilatbon/models/order_item.dart';
import 'database_helper.dart';

class OrderRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<int> insertOrder(CustomerOrder order) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      final orderMap = Map<String, Object?>.from(order.toMap())
      ..remove('id')
      ..['receipt_number'] = '${order.receiptNumber}TEMP-${DateTime.now().microsecondsSinceEpoch}';

      int orderId = await txn.insert('orders', orderMap);
      String suffix = orderId.toString().padLeft(4,'0');

      await txn.update(
        'orders', 
        {'receipt_number': '${order.receiptNumber}$suffix'},
        where: 'id = ?',
        whereArgs: [orderId]
      );

      for (final item in order.items) {
        final Map<String, dynamic> itemMap = item.toMap();
        itemMap.remove('id');
        itemMap['order_id'] = orderId;
        await txn.insert('order_items', itemMap);
      }

      return orderId;
    });
  }

  Future<int> deleteOrder(int orderId) async {
    final db = await _dbHelper.database;
    
    return db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<int> updateOrder(CustomerOrder order) async {
    if (order.id == null) {
        throw ArgumentError('order.id tidak boleh null saat updateOrder');
    }

    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      final Map<String, Object?> orderValues = Map<String, Object?>.from(order.toMap())..['is_exported'] = 0;
      final int updatedRows = await txn.update(
        'orders',
        orderValues,
        where: 'id = ?',
        whereArgs: [order.id],
      );

      if (updatedRows == 0) {
        return 0;
      }

      await txn.delete(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [order.id],
      );

      for (final item in order.items) {
        final Map<String, dynamic> itemMap = item.toMap();
        itemMap.remove('id');
        itemMap['order_id'] = order.id;
        await txn.insert('order_items', itemMap);
      }

      return updatedRows;
    });
  }

  Future<List<CustomerOrder>> getOrdersByDateOrNotPaid() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final int todayMs = today.millisecondsSinceEpoch;

    final nextDay = DateTime(now.year, now.month, now.day + 1);
    final int nextDayMs = nextDay.millisecondsSinceEpoch;

    final List<Map<String, dynamic>> orderMaps = await db.query(
      'orders',
      where: '(created_at >= ? AND created_at < ?) OR is_paid = ?',
      whereArgs: [todayMs, nextDayMs, 0],
      orderBy: 'created_at DESC',
    );

    return orderMaps.map(CustomerOrder.fromMap).toList();
  }

  Future<void> markOrderAsExported(int orderId) async {
    final db = await _dbHelper.database;

    await db.update(
      'orders',
      {'is_exported': 1},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<void> setOrderPaidStatus(
    int orderId,
    bool isPaid, {
    DateTime? paidAt,
  }) async {
    final db = await _dbHelper.database;

    await db.update(
      'orders',
      {
        'is_paid': isPaid ? 1 : 0,
        'paid_at': isPaid
            ? (paidAt ?? DateTime.now()).millisecondsSinceEpoch
            : null,
      },
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<CustomerOrder?> getOrderById(int orderId) async {
    final db = await _dbHelper.database;

    final List<Map<String, dynamic>> orderMaps = await db.query(
      'orders',
      where: 'id = ?',
      whereArgs: [orderId],
      limit: 1,
    );

    if (orderMaps.isEmpty) {
      return null;
    }

    final List<Map<String, dynamic>> itemMaps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'id ASC',
    );

    final List<OrderItem> items =
        itemMaps.map((itemMap) => OrderItem.fromMap(itemMap)).toList();

    return CustomerOrder.fromMap(orderMaps.first, items: items);
  }

  Future<int> saveOrderFromDraft({
    required CustomerFormDraft customer,
    required List<CustomItemDraft> customItems,
    required List<UnitItemDraft> unitItems,
    CustomerOrder? existingOrder,
  }) async {
    final String name = customer.nameController.text.trim();
    final String? address = customer.addressController.text.trim().isEmpty
        ? null
        : customer.addressController.text.trim();

    final List<OrderItem> items = [
      ...unitItems.map((input) => input.toOrderItem()),

      for (final input in customItems)
        if (input.nameController.text.trim().isNotEmpty)
          OrderItem.custom(
            itemName: input.nameController.text.trim(),
            customQty: input.qtyController.text.trim(),
            totalPrice: input.parsedPrice,
          ),
    ];

    if (existingOrder != null) {
      final updatedDraft = existingOrder.copyWith(
        customerName: name,
        customerAddress: address,
        items: items,
      );

      final finalUpdatedOrder = updatedDraft.copyWith(
        totalAmount: updatedDraft.calculatedTotal,
      );

      await updateOrder(finalUpdatedOrder);
      return existingOrder.id!;
    } else {
      final now = DateTime.now();
      final datePrefix = 'KB-'
          '${now.day.toString().padLeft(2, '0')}'
          '${now.month.toString().padLeft(2, '0')}'
          '${now.year}-';

      final draftOrder = CustomerOrder(
        receiptNumber: datePrefix,
        customerName: name,
        customerAddress: address,
        items: items,
        totalAmount: 0,
        createdAt: now,
      );

      final finalOrder = draftOrder.copyWith(
        totalAmount: draftOrder.calculatedTotal,
      );

      return await insertOrder(finalOrder);
    }
  }
}