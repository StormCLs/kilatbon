import 'package:kilatbon/models/customer_order.dart';
import 'database_helper.dart';

class OrderRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<int> insertOrder(CustomerOrder order) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      int orderId = await txn.insert('orders', order.toMap());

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
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      final int updatedRows = await txn.update(
        'orders',
        order.toMap(),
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
}