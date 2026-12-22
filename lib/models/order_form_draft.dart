import 'package:flutter/material.dart';
import 'package:kilatbon/models/order_item.dart';

class CustomerFormDraft {
  final nameController = TextEditingController();
  final addressController = TextEditingController();

  CustomerFormDraft({String? initialName, String? initialAddress}) {
    nameController.text = initialName ?? '';
    addressController.text = initialAddress ?? '';
  }

  late final Listenable listenable = Listenable.merge([
    nameController,
    addressController,
  ]);

  bool get hasAnyInput {
    return nameController.text.trim().isNotEmpty;
  }

  void dispose() {
    nameController.dispose();
    addressController.dispose();
  }
}

class CustomItemDraft {
  final nameController = TextEditingController();
  final qtyController = TextEditingController();
  final priceController = TextEditingController(text: '0');

  late final Listenable listenable = Listenable.merge([
    nameController,
    qtyController,
    priceController,
  ]);

  CustomItemDraft({
    String? initialName,
    String? initialQty,
    String? initialPrice,
  }) {
    nameController.text = initialName ?? '';
    qtyController.text = initialQty ?? '';
    priceController.text = initialPrice ?? '0';
  }

  // Tetap int agar aman dipakai untuk perhitungan total
  int get parsedPrice {
    final clean = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  // Helper untuk mengecek apakah field harga berisi angka yang valid (tidak kosong)
  bool get hasValidPriceText {
    final clean = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return clean.isNotEmpty && int.tryParse(clean) != null;
  }

  bool get isValidItem {
    return nameController.text.trim().isNotEmpty && hasValidPriceText;
  }

  bool get hasAnyInput {
    final hasName = nameController.text.trim().isNotEmpty;
    final hasQty = qtyController.text.trim().isNotEmpty;
    final hasPrice = hasValidPriceText && parsedPrice > 0;
    
    return hasName || hasQty || hasPrice;
  }

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }
}

class UnitItemDraft {
  final OrderItem orderDraft;
  final qtyController = TextEditingController();

  UnitItemDraft({required this.orderDraft}) {
    qtyController.text = orderDraft.quantity.toString();
  }

  Listenable get listenable => qtyController;

  // Helper untuk membaca angka qty secara bersih (0 jika kosong/tidak valid)
  int get parsedQty {
    final clean = qtyController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  // Valid jika teks tidak kosong dan angka kuantitas minimal 1 (sesuai assert OrderItem.perUnit)
  bool get isValidItem {
    final clean = qtyController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return clean.isNotEmpty && parsedQty > 0;
  }

  // Mengecek apakah field qty berisi teks (untuk konsistensi dengan CustomItemDraft)
  bool get hasAnyInput {
    return qtyController.text.trim().isNotEmpty;
  }

  OrderItem toOrderItem() {
    final safeQty = parsedQty > 0 ? parsedQty : 1;

    return OrderItem.perUnit(
      itemName: orderDraft.itemName,
      quantity: safeQty,
      unitPrice: orderDraft.unitPrice!,
    );
  }

  void dispose() {
    qtyController.dispose();
  }
}
