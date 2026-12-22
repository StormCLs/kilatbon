import 'package:flutter/material.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';

sealed class BasePresetForm {
  final nameController = TextEditingController();
  final isFavorite = ValueNotifier<bool>(false);

  Listenable get listenable;
  bool get hasChanged;
  bool get hasAnyInput;

  void dispose() {
    nameController.dispose();
    isFavorite.dispose();
  }
}

// 2. Turunkan CustomerSetForm dari BasePresetForm
class CustomerSetForm extends BasePresetForm {
  CustomerPreset? initialPreset;
  final addressController = TextEditingController();

  @override
  late final Listenable listenable = Listenable.merge([
    nameController,
    addressController,
    isFavorite,
  ]);

  CustomerSetForm({this.initialPreset}) {
    nameController.text = initialPreset?.name ?? '';
    addressController.text = initialPreset?.address ?? '';
    isFavorite.value = initialPreset?.isFavorite ?? false;
  }

  @override
  bool get hasChanged {
    if (initialPreset == null) {
      return nameController.text.trim().isNotEmpty ||
          addressController.text.trim().isNotEmpty ||
          isFavorite.value;
    }
    final nameChanged = nameController.text.trim() != initialPreset!.name;
    final addressChanged = addressController.text.trim() != (initialPreset!.address ?? '');
    final favoriteChanged = isFavorite.value != initialPreset!.isFavorite;
    return nameChanged || addressChanged || favoriteChanged;
  }

  @override
  bool get hasAnyInput => nameController.text.trim().isNotEmpty;

  @override
  void dispose() {
    super.dispose();
    addressController.dispose();
  }
}

// 3. Turunkan ItemSetForm dari BasePresetForm
class ItemSetForm extends BasePresetForm {
  ItemPreset? initialPreset;
  final priceController = TextEditingController();

  @override
  late final Listenable listenable = Listenable.merge([
    nameController,
    priceController,
    isFavorite,
  ]);

  ItemSetForm({this.initialPreset}) {
    nameController.text = initialPreset?.name ?? '';
    priceController.text =
        initialPreset != null ? initialPreset!.defaultPrice.toString() : '0';
    isFavorite.value = initialPreset?.isFavorite ?? false;
  }

  int get parsedPrice {
    final clean = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  @override
  bool get hasChanged {
    if (initialPreset == null) {
      return nameController.text.trim().isNotEmpty || parsedPrice > 0 || isFavorite.value;
    }
    final nameChanged = nameController.text.trim() != initialPreset!.name;
    final priceChanged = parsedPrice != initialPreset!.defaultPrice;
    final favoriteChanged = isFavorite.value != initialPreset!.isFavorite;
    return nameChanged || priceChanged || favoriteChanged;
  }

  @override
  bool get hasAnyInput => nameController.text.trim().isNotEmpty && parsedPrice > 0;

  @override
  void dispose() {
    super.dispose();
    priceController.dispose();
  }
}
