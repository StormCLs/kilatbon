import 'package:kilatbon/data/database_helper.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/models/preset_form.dart';

class PresetRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<void> saveCustomerForms(List<CustomerSetForm> forms) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      for (final form in forms) {
        final name = form.nameController.text.trim();
        if (name.isEmpty) continue;

        final address = form.addressController.text.trim().isEmpty
            ? null
            : form.addressController.text.trim();
        final favorite = form.isFavorite.value;
        final existingId = form.initialPreset?.id;
        final createdAt = form.initialPreset?.createdAt ?? DateTime.now();

        final draftModel = CustomerPreset(
          id: existingId,
          name: name,
          address: address,
          isFavorite: favorite,
          createdAt: createdAt,
        );

        final map = Map<String, Object?>.from(draftModel.toMap())..remove('id');

        if (existingId != null) {
          // MODE EDIT: Update database & perbarui snapshot initialPreset di form
          await txn.update(
            'customer_presets',
            map,
            where: 'id = ?',
            whereArgs: [existingId],
          );
          form.initialPreset = draftModel;
        } else {
          // MODE BARU: Insert ke database, tangkap ID baru, lalu simpan ke form.initialPreset!
          final newId = await txn.insert('customer_presets', map);
          form.initialPreset = CustomerPreset(
            id: newId,
            name: name,
            address: address,
            isFavorite: favorite,
            createdAt: createdAt,
          );
        }
      }
    });
  }

  Future<void> saveItemForms(List<ItemSetForm> forms) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      for (final form in forms) {
        final name = form.nameController.text.trim();
        if (name.isEmpty) continue;

        final price = form.parsedPrice; // Ambil harga dari getter parsedPrice di ItemSetForm
        final favorite = form.isFavorite.value;
        final existingId = form.initialPreset?.id;
        final createdAt = form.initialPreset?.createdAt ?? DateTime.now();

        final draftModel = ItemPreset(
          id: existingId,
          name: name,
          defaultPrice: price,
          isFavorite: favorite,
          createdAt: createdAt,
        );

        final map = Map<String, Object?>.from(draftModel.toMap())..remove('id');

        if (existingId != null) {
          // MODE EDIT: Update database & perbarui snapshot initialPreset di form
          await txn.update(
            'item_presets',
            map,
            where: 'id = ?',
            whereArgs: [existingId],
          );
          form.initialPreset = draftModel;
        } else {
          // MODE BARU: Insert ke database, tangkap ID baru, lalu simpan ke form.initialPreset
          final newId = await txn.insert('item_presets', map);
          form.initialPreset = ItemPreset(
            id: newId,
            name: name,
            defaultPrice: price,
            isFavorite: favorite,
            createdAt: createdAt,
          );
        }
      }
    });
  }

  Future<void> insertCustomerPresetAll(List<CustomerPreset> preset) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      for (final items in preset) {
        final Map<String, dynamic> itemMap = items.toMap();
        itemMap.remove('id');
        await txn.insert('customer_presets', itemMap);
      }
    });
  }

  Future<void> insertItemPresetAll(List<ItemPreset> preset) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      for (final items in preset) {
        final Map<String, dynamic> itemMap = items.toMap();
        itemMap.remove('id');
        await txn.insert('item_presets', itemMap);
      }
    });
  }

  Future<void> updateCustomerPresetAll(List<CustomerPreset> presets) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      for (final preset in presets) {
        if (preset.id == null) continue; // Pastikan punya ID sebelum update
        final Map<String, Object?> map = Map<String, Object?>.from(preset.toMap())
          ..remove('id');

        await txn.update(
          'customer_presets',
          map,
          where: 'id = ?',
          whereArgs: [preset.id],
        );
      }
    });
  }

  Future<void> updateItemPresetAll(List<ItemPreset> presets) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      for (final preset in presets) {
        if (preset.id == null) continue; // Pastikan punya ID sebelum update
        final Map<String, Object?> map = Map<String, Object?>.from(preset.toMap())
          ..remove('id');

        await txn.update(
          'item_presets',
          map,
          where: 'id = ?',
          whereArgs: [preset.id],
        );
      }
    });
  }

  Future<List<CustomerPreset>> getAllCustomerPresets() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'customer_presets',
      orderBy: 'is_favorite DESC, name COLLATE NOCASE ASC',
      );

    return List.generate(maps.length, (i) {
      return CustomerPreset.fromMap(maps[i]);
    });
  }

  Future<List<ItemPreset>> getAllItemPresets() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'item_presets',
      orderBy: 'is_favorite DESC, name COLLATE NOCASE ASC',
    );

    return List.generate(maps.length, (i) {
      return ItemPreset.fromMap(maps[i]);
    });
  }

  Future<int> deleteCustomerPreset(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'customer_presets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteItemPreset(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'item_presets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}