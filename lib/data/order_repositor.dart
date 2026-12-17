import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/models/order_item.dart';
import 'database_helper.dart';

class OrderRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<int> insertOrder(CustomerOrder order, OrderItem item) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      int orderId = await txn.insert('orders', order.toMap());

      Map<String, dynamic> itemMap = item.toMap();
      itemMap['order_id'] = orderId;
      await txn.insert('order_items', itemMap);

      return orderId;
    });
  }
}