import 'package:flutter_test/flutter_test.dart';
import 'package:kilatbon/data/database_helper.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/models/order_item.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
void main() {
  late PresetRepository presetRepo;
  late OrderRepository orderRepo;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    presetRepo = PresetRepository();
    orderRepo = OrderRepository();
    
    final db = await DatabaseHelper.instance.database;
    await db.delete('order_items');
    await db.delete('orders');
    await db.delete('customer_presets');
    await db.delete('item_presets');
  });

  test('insertCustomerPreset dan getAllCustomerPresets', () async {
    final preset = CustomerPreset(
      name: 'Ibu Sari',
      address: 'Jl. Melati No. 10',
      isFavorite: true,
      createdAt: DateTime(2026, 12, 17, 9, 30),
    );

    await presetRepo.insertCustomerPreset(preset);
    final presets = await presetRepo.getAllCustomerPresets();

    expect(presets.length, 1);
    expect(presets.first.name, 'Ibu Sari');
    expect(presets.first.address, 'Jl. Melati No. 10');
    expect(presets.first.isFavorite, isTrue);
  });

  test('insertItemPreset dan getAllItemPresets', () async {
    final preset = ItemPreset(
      name: 'Es Teh',
      defaultPrice: 3000,
      isFavorite: true,
      createdAt: DateTime(2026, 12, 17, 10, 0),
    );

    await presetRepo.insertItemPreset(preset);
    final presets = await presetRepo.getAllItemPresets();

    expect(presets.length, 1);
    expect(presets.first.name, 'Es Teh');
    expect(presets.first.defaultPrice, 3000);
    expect(presets.first.isFavorite, isTrue);
  });

  test('insertOrder menyimpan order dan semua item', () async {
    final items = [
      OrderItem.perUnit(
        itemName: 'Indomie Goreng',
        quantity: 2,
        unitPrice: 3500,
      ),
      OrderItem.custom(
        itemName: 'Es Teh Manis',
        customQty: '1 gelas',
        totalPrice: 4000,
      ),
    ];

    final draftOrder = CustomerOrder(
      receiptNumber: 'KB-20261217-001',
      customerName: 'Pak Budi',
      customerAddress: 'Jl. Mawar No. 5',
      totalAmount: 0,
      isPaid: false,
      items: items,
    );

    final order = draftOrder.copyWith(totalAmount: draftOrder.calculatedTotal);

    final orderId = await orderRepo.insertOrder(order);
    final saved = await orderRepo.getOrderById(orderId);

    expect(saved, isNotNull);
    expect(saved!.customerName, 'Pak Budi');
    expect(saved.customerAddress, 'Jl. Mawar No. 5');
    expect(saved.isExported, isFalse);
    expect(saved.items.length, 2);
    expect(saved.totalAmount, order.calculatedTotal);
    expect(saved.calculatedTotal, 11000);
});

  test('deleteOrder menghapus order dan semua item terkait', () async {
    final int orderId = await orderRepo.insertOrder(
      CustomerOrder(
        receiptNumber: 'KB-20261217-002',
        customerName: 'Ibu Sari',
        customerAddress: 'Jl. Melati No. 10',
        totalAmount: 8000,
        isPaid: true,
        items: [
          OrderItem.perUnit(
            itemName: 'Indomie Goreng',
            quantity: 2,
            unitPrice: 3500,
          ),
          OrderItem.custom(
            itemName: 'Es Teh Manis',
            customQty: '1 gelas',
            totalPrice: 4000,
          ),
        ],
      )
    );

    await orderRepo.deleteOrder(orderId);

    final saved = await orderRepo.getOrderById(orderId);
    expect(saved, isNull);

    final db = await DatabaseHelper.instance.database;
    final items = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    expect(items, isEmpty);
  });

  test('markOrderAsExported menandai order sudah diekspor', () async {
    final orderId = await orderRepo.insertOrder(CustomerOrder( // isExported default false
      receiptNumber: 'KB-20261217-003',
      customerName: 'Pak Andi',
      customerAddress: 'Jl. Dahlia No. 8',
      totalAmount: 9000,
      isPaid: false,
      items: [],
    ));

    await orderRepo.markOrderAsExported(orderId);

    final saved = await orderRepo.getOrderById(orderId);
    expect(saved!.isExported, isTrue);
  });

  test('setOrderPaidStatus menandai order lunas dan bisa dibatalkan', () async {
    final orderId = await orderRepo.insertOrder(
      CustomerOrder(
        receiptNumber: 'KB-20261217-004',
        customerName: 'Ibu Ani',
        customerAddress: 'Jl. Kenanga No. 12',
        totalAmount: 12000,
        isPaid: false,
        items: [],
      ),
    );

    final paidAt = DateTime(2026, 12, 18, 14, 0);
    await orderRepo.setOrderPaidStatus(orderId, true, paidAt: paidAt);

    final paidOrder = await orderRepo.getOrderById(orderId);
    expect(paidOrder, isNotNull);
    expect(paidOrder!.isPaid, isTrue);
    expect(paidOrder.paidAt, paidAt);

    await orderRepo.setOrderPaidStatus(orderId, false);

    final unpaidOrder = await orderRepo.getOrderById(orderId);
    expect(unpaidOrder!.isPaid, isFalse);
    expect(unpaidOrder.paidAt, isNull);
  });

  test('updateOrder mengubah data order dan item terkait', () async {
    final orderId = await orderRepo.insertOrder(
      CustomerOrder(
        receiptNumber: 'KB-20261217-005',
        customerName: 'Pak Joko',
        customerAddress: 'Jl. Anggrek No. 15',
        totalAmount: 15000,
        isPaid: false,
        isExported: true,
        items: [
          OrderItem.perUnit(
            itemName: 'Nasi Goreng',
            quantity: 1,
            unitPrice: 15000,
          ),
        ],
      ),
    );

    final updatedOrder = CustomerOrder(
      id: orderId,
      receiptNumber: 'KB-20261217-005',
      customerName: 'Pak Joko Updated',
      customerAddress: 'Jl. Anggrek No. 15 Updated',
      totalAmount: 20000,
      isPaid: true,
      items: [
        OrderItem.perUnit(
          itemName: 'Mie Goreng',
          quantity: 2,
          unitPrice: 10000,
        ),
      ],
    );

    await orderRepo.updateOrder(updatedOrder);

    final saved = await orderRepo.getOrderById(orderId);
    expect(saved, isNotNull);
    expect(saved!.customerName, 'Pak Joko Updated');
    expect(saved.customerAddress, 'Jl. Anggrek No. 15 Updated');
    expect(saved.isPaid, isTrue);
    expect(saved.isExported, isFalse);
    expect(saved.items.length, 1);
    expect(saved.items.first.itemName, 'Mie Goreng');
    expect(saved.calculatedTotal, 20000);
  });

  test('getOrdersByDateOrNotPaid mengembalikan order sesuai filter tanggal dan status lunas', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final order1 = CustomerOrder(
      receiptNumber: 'KB-20261217-006',
      customerName: 'Pak Budi',
      customerAddress: 'Jl. Mawar No. 5',
      totalAmount: 11000,
      isPaid: false,
      createdAt: DateTime(now.year, now.month, now.day - 1, 10, 0),
      items: [],
    );

    final order2 = CustomerOrder(
      receiptNumber: 'KB-20261218-007',
      customerName: 'Ibu Sari',
      customerAddress: 'Jl. Melati No. 10',
      totalAmount: 8000,
      isPaid: true,
      createdAt: today.add(Duration(hours: 9)),
      items: [],
    );

    final order3 = CustomerOrder(
      receiptNumber: 'KB-20261217-008',
      customerName: 'Pak Andi',
      customerAddress: 'Jl. Dahlia No. 8',
      totalAmount: 9000,
      isPaid: false,
      createdAt: today.subtract(Duration(days: 1)),
      items: [],
    );

    final order4YesterdayPaid = CustomerOrder(
      receiptNumber: 'KB-20261217-009',
      customerName: 'Bu Rina',
      customerAddress: 'Jl. Anggrek No. 3',
      totalAmount: 15000,
      isPaid: true,
      createdAt: DateTime(now.year, now.month, now.day - 1, 16, 0),
      items: [],
    );

    

    await orderRepo.insertOrder(order1);
    await orderRepo.insertOrder(order2);
    await orderRepo.insertOrder(order3);
    await orderRepo.insertOrder(order4YesterdayPaid);

    final List<CustomerOrder> filteredOrders =
        await orderRepo.getOrdersByDateOrNotPaid();
    final names = filteredOrders.map((o) => o.customerName).toList();

    expect(filteredOrders, hasLength(3));
    expect(names, containsAll(['Pak Budi', 'Ibu Sari', 'Pak Andi']));
    expect(names, isNot(contains('Bu Rina')));

  });

  test('updateCustomerPreset mengubah data preset pelanggan', () async {
    final preset = CustomerPreset(
      name: 'Ibu Sari',
      address: 'Jl. Melati No. 10',
      isFavorite: true,
      createdAt: DateTime(2026, 12, 17, 9, 30),
    );

    final presetId = await presetRepo.insertCustomerPreset(preset);

    final updatedPreset = CustomerPreset(
      id: presetId,
      name: 'Ibu Sari Updated',
      address: 'Jl. Melati No. 20',
      isFavorite: false,
      createdAt: DateTime(2026, 12, 17, 9, 30),
    );

    await presetRepo.updateCustomerPreset(updatedPreset);

    final savedPresets = await presetRepo.getAllCustomerPresets();
    expect(savedPresets.length, 1);
    expect(savedPresets.first.name, 'Ibu Sari Updated');
    expect(savedPresets.first.address, 'Jl. Melati No. 20');
    expect(savedPresets.first.isFavorite, isFalse);
  });

  test('updateItemPreset mengubah data preset item', () async {
    final preset = ItemPreset(
      name: 'Es Teh',
      defaultPrice: 3000,
      isFavorite: true,
      createdAt: DateTime(2026, 12, 17, 10, 0),
    );

    final presetId = await presetRepo.insertItemPreset(preset);

    final updatedPreset = ItemPreset(
      id: presetId,
      name: 'Es Teh Updated',
      defaultPrice: 3500,
      isFavorite: false,
      createdAt: DateTime(2026, 12, 17, 10, 0),
    );

    await presetRepo.updateItemPreset(updatedPreset);

    final savedPresets = await presetRepo.getAllItemPresets();
    expect(savedPresets.length, 1);
    expect(savedPresets.first.name, 'Es Teh Updated');
    expect(savedPresets.first.defaultPrice, 3500);
    expect(savedPresets.first.isFavorite, isFalse);
  });

  test('deleteCustomerPreset menghapus preset pelanggan', () async {
    final presetId = await presetRepo.insertCustomerPreset(
      CustomerPreset(name: 'Ibu Sari', address: 'Jl. Melati No. 10'),
    );

    await presetRepo.deleteCustomerPreset(presetId);

    final presets = await presetRepo.getAllCustomerPresets();
    expect(presets, isEmpty);
  });

  test('deleteItemPreset menghapus preset item', () async {
    final presetId = await presetRepo.insertItemPreset(
      ItemPreset(name: 'Es Teh', defaultPrice: 3000),
    );

    await presetRepo.deleteItemPreset(presetId);

    final presets = await presetRepo.getAllItemPresets();
    expect(presets, isEmpty);
  });
}