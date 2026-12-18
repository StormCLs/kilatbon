import 'package:flutter_test/flutter_test.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/models/order_item.dart';

void main() {
  group('Preset models', () {
    test('CustomerPreset toMap dan fromMap menjaga semua nilai', () {
      final created = DateTime(2026, 12, 17, 9, 30);
      final preset = CustomerPreset(
        id: 1,
        name: 'Ibu Sari',
        isFavorite: true,
        createdAt: created,
      );

      final restored = CustomerPreset.fromMap(preset.toMap());
      expect(restored.id, 1);
      expect(restored.name, 'Ibu Sari');
      expect(restored.isFavorite, isTrue);
      expect(restored.createdAt, created);
    });

    test('ItemPreset toMap dan fromMap menjaga harga int Rupiah', () {
      final created = DateTime(2026, 12, 17, 10, 0);
      final item = ItemPreset(
        id: 2,
        name: 'Es Teh',
        defaultPrice: 3000,
        isFavorite: true,
        createdAt: created,
      );

      final restored = ItemPreset.fromMap(item.toMap());
      expect(restored.id, 2);
      expect(restored.name, 'Es Teh');
      expect(restored.defaultPrice, 3000);
      expect(restored.isFavorite, isTrue);
      expect(restored.createdAt, created);
    });
  });

  group('OrderItem hibrida', () {
    test('mode perUnit menghitung totalPrice = quantity * unitPrice', () {
      final item = OrderItem.perUnit(
        itemName: 'Indomie Goreng',
        quantity: 3,
        unitPrice: 3500,
      );

      expect(item.isCustom, isFalse);
      expect(item.quantity, 3);
      expect(item.unitPrice, 3500);
      expect(item.customQty, isNull);
      expect(item.totalPrice, 10500);

      final restored = OrderItem.fromMap(item.toMap());
      expect(restored.isCustom, isFalse);
      expect(restored.quantity, 3);
      expect(restored.unitPrice, 3500);
      expect(restored.totalPrice, 10500);
    });

    test('mode custom menyimpan input kustom dan total langsung', () {
      final item = OrderItem.custom(
        itemName: 'Cabe + bawang',
        customQty: '  1 bungkus  ',
        totalPrice: 5000,
      );

      expect(item.isCustom, isTrue);
      expect(item.quantity, isNull);
      expect(item.unitPrice, isNull);
      expect(item.customQty, '1 bungkus');
      expect(item.totalPrice, 5000);

      final restored = OrderItem.fromMap(item.toMap());
      expect(restored.isCustom, isTrue);
      expect(restored.customQty, '1 bungkus');
      expect(restored.totalPrice, 5000);
    });

    test('mode custom dengan customQty kosong dinormalisasi ke null', () {
      final item = OrderItem.custom(
        itemName: 'Es batu patokan',
        customQty: '   ',
        totalPrice: 2000,
      );

      expect(item.customQty, isNull);
    });
  });

  group('CustomerOrder', () {
    test('calculatedTotal menjumlahkan item perUnit dan custom secara akurat', () {
      final items = [
        OrderItem.perUnit(
          itemName: 'Es Teh',
          quantity: 2,
          unitPrice: 3000,
        ),
        OrderItem.custom(
          itemName: 'Cabe + bawang',
          customQty: 'patokan',
          totalPrice: 5000,
        ),
      ];

      final order = CustomerOrder(
        receiptNumber: 'KB-20261217-001',
        customerName: 'Pak Budi',
        customerAddress: 'Jl. Mawar No. 5',
        totalAmount: 11000,
        isPaid: false,
        items: items,
      );

      expect(order.calculatedTotal, 11000);
      expect(order.paymentStatusLabel, 'Belum Lunas');

      final restored = CustomerOrder.fromMap(order.toMap(), items: items);
      expect(restored.receiptNumber, 'KB-20261217-001');
      expect(restored.customerName, 'Pak Budi');
      expect(restored.customerAddress, 'Jl. Mawar No. 5');
      expect(restored.totalAmount, 11000);
      expect(restored.isPaid, isFalse);
      expect(restored.items.length, 2);
    });
  });
}
