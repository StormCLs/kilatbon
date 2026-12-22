import 'package:flutter_test/flutter_test.dart';
import 'package:kilatbon/data/database_helper.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/models/order_item.dart';
import 'package:kilatbon/models/preset_form.dart';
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

  // ===========================================================================
  // 1. PRESET REPOSITORY TESTS
  // ===========================================================================
  // ===========================================================================
  // 1. PRESET REPOSITORY TESTS
  // ===========================================================================
  group('PresetRepository', () {
    group('CustomerPreset', () {
      test('saveCustomerForms menyimpan form baru dan memperbarui form lama', () async {
        // 1. Mode Tambah Baru
        final form1 = CustomerSetForm()
          ..nameController.text = 'Ibu Sari'
          ..addressController.text = 'Jl. Melati No. 10'
          ..isFavorite.value = true;

        final emptyForm = CustomerSetForm()
          ..nameController.text = '   '; // Harus dilewati

        await presetRepo.saveCustomerForms([form1, emptyForm]);

        var presets = await presetRepo.getAllCustomerPresets();
        expect(presets.length, 1);
        expect(presets.first.name, 'Ibu Sari');
        expect(presets.first.address, 'Jl. Melati No. 10');
        expect(presets.first.isFavorite, isTrue);
        expect(form1.initialPreset, isNotNull);
        expect(form1.initialPreset!.id, presets.first.id);

        // 2. Mode Edit (menggunakan form1 yang sudah punya initialPreset)
        form1.nameController.text = 'Ibu Sari Updated';
        form1.addressController.text = 'Jl. Melati No. 20';
        form1.isFavorite.value = false;

        await presetRepo.saveCustomerForms([form1]);

        presets = await presetRepo.getAllCustomerPresets();
        expect(presets.length, 1); // Tetap 1 (bukan insert baru)
        expect(presets.first.name, 'Ibu Sari Updated');
        expect(presets.first.address, 'Jl. Melati No. 20');
        expect(presets.first.isFavorite, isFalse);
      });

      test('insertCustomerPresetAll dan updateCustomerPresetAll batch operasi', () async {
        final createdAt = DateTime(2026, 12, 17, 9, 30);
        await presetRepo.insertCustomerPresetAll([
          CustomerPreset(name: 'Pak Budi', address: 'Jl. Mawar', isFavorite: false, createdAt: createdAt),
          CustomerPreset(name: 'Ibu Ani', address: 'Jl. Kenanga', isFavorite: true, createdAt: createdAt),
        ]);

        var presets = await presetRepo.getAllCustomerPresets();
        expect(presets.length, 2);
        // Urutan: is_favorite DESC, name ASC -> Ibu Ani dulu, lalu Pak Budi
        expect(presets.first.name, 'Ibu Ani');

        final updatedBudi = presets.last.copyWith(address: 'Jl. Mawar No. 99');
        await presetRepo.updateCustomerPresetAll([updatedBudi]);

        presets = await presetRepo.getAllCustomerPresets();
        expect(presets.last.address, 'Jl. Mawar No. 99');
      });

      test('deleteCustomerPreset menghapus preset pelanggan', () async {
        await presetRepo.insertCustomerPresetAll([
          CustomerPreset(name: 'Ibu Sari', address: 'Jl. Melati No. 10'),
        ]);
        final inserted = (await presetRepo.getAllCustomerPresets()).first;

        await presetRepo.deleteCustomerPreset(inserted.id!);

        final presets = await presetRepo.getAllCustomerPresets();
        expect(presets, isEmpty);
      });
    });

    group('ItemPreset', () {
      test('saveItemForms menyimpan form baru dan memperbarui form lama', () async {
        // 1. Mode Tambah Baru
        final form1 = ItemSetForm()
          ..nameController.text = 'Es Teh'
          ..priceController.text = '3.000'
          ..isFavorite.value = true;

        final emptyForm = ItemSetForm()
          ..nameController.text = ''; // Harus dilewati

        await presetRepo.saveItemForms([form1, emptyForm]);

        var presets = await presetRepo.getAllItemPresets();
        expect(presets.length, 1);
        expect(presets.first.name, 'Es Teh');
        expect(presets.first.defaultPrice, 3000);
        expect(presets.first.isFavorite, isTrue);
        expect(form1.initialPreset, isNotNull);
        expect(form1.initialPreset!.id, presets.first.id);

        // 2. Mode Edit
        form1.nameController.text = 'Es Teh Manis';
        form1.priceController.text = '4000';
        form1.isFavorite.value = false;

        await presetRepo.saveItemForms([form1]);

        presets = await presetRepo.getAllItemPresets();
        expect(presets.length, 1);
        expect(presets.first.name, 'Es Teh Manis');
        expect(presets.first.defaultPrice, 4000);
        expect(presets.first.isFavorite, isFalse);
      });

      test('insertItemPresetAll dan updateItemPresetAll batch operasi', () async {
        final createdAt = DateTime(2026, 12, 17, 10, 0);
        await presetRepo.insertItemPresetAll([
          ItemPreset(name: 'Kopi Hitam', defaultPrice: 5000, isFavorite: false, createdAt: createdAt),
          ItemPreset(name: 'Air Mineral', defaultPrice: 3000, isFavorite: true, createdAt: createdAt),
        ]);

        var presets = await presetRepo.getAllItemPresets();
        expect(presets.length, 2);
        expect(presets.first.name, 'Air Mineral'); // Favorit berada di urutan pertama

        final updatedKopi = presets.last.copyWith(defaultPrice: 6000);
        await presetRepo.updateItemPresetAll([updatedKopi]);

        presets = await presetRepo.getAllItemPresets();
        expect(presets.last.defaultPrice, 6000);
      });

      test('deleteItemPreset menghapus preset item', () async {
        await presetRepo.insertItemPresetAll([
          ItemPreset(name: 'Es Teh', defaultPrice: 3000),
        ]);
        final inserted = (await presetRepo.getAllItemPresets()).first;

        await presetRepo.deleteItemPreset(inserted.id!);

        final presets = await presetRepo.getAllItemPresets();
        expect(presets, isEmpty);
      });
    });
  });

  // ===========================================================================
  // 2. ORDER REPOSITORY TESTS
  // ===========================================================================
  group('OrderRepository', () {
    group('CRUD Order & Items', () {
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
          ),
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
    });

    group('Status & Filter Order', () {
      test('markOrderAsExported menandai order sudah diekspor', () async {
        final orderId = await orderRepo.insertOrder(
          CustomerOrder(
            receiptNumber: 'KB-20261217-003',
            customerName: 'Pak Andi',
            customerAddress: 'Jl. Dahlia No. 8',
            totalAmount: 9000,
            isPaid: false,
            items: [],
          ),
        );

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

      test('getOrdersByDateOrNotPaid mengembalikan order sesuai filter tanggal dan status lunas', () async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final order1 = CustomerOrder(
          receiptNumber: 'KB-20261217-006',
          customerName: 'Pak Budi',
          customerAddress: 'Jl. Mawar No. 5',
          totalAmount: 11000,
          isPaid: false,
          createdAt: today.subtract(const Duration(hours: 14)),
          items: [],
        );
        final order2 = CustomerOrder(
          receiptNumber: 'KB-20261218-007',
          customerName: 'Ibu Sari',
          customerAddress: 'Jl. Melati No. 10',
          totalAmount: 8000,
          isPaid: true,
          createdAt: today.add(const Duration(hours: 9)),
          items: [],
        );
        final order3 = CustomerOrder(
          receiptNumber: 'KB-20261217-008',
          customerName: 'Pak Andi',
          customerAddress: 'Jl. Dahlia No. 8',
          totalAmount: 9000,
          isPaid: false,
          createdAt: today.subtract(const Duration(days: 1)),
          items: [],
        );
        final order4YesterdayPaid = CustomerOrder(
          receiptNumber: 'KB-20261217-009',
          customerName: 'Bu Rina',
          customerAddress: 'Jl. Anggrek No. 3',
          totalAmount: 15000,
          isPaid: true,
          createdAt: today.subtract(const Duration(hours: 8)),
          items: [],
        );
        await orderRepo.insertOrder(order1);
        await orderRepo.insertOrder(order2);
        await orderRepo.insertOrder(order3);
        await orderRepo.insertOrder(order4YesterdayPaid);
        final List filteredOrders =
        await orderRepo.getOrdersByDateOrNotPaid();
        final names = filteredOrders.map((o) => o.customerName).toList();
        expect(filteredOrders, hasLength(3));
        expect(names, containsAll(['Pak Budi', 'Ibu Sari', 'Pak Andi']));
        expect(names, isNot(contains('Bu Rina')));
      });
    });
  });
}