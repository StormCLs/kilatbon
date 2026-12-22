import 'package:kilatbon/data/database_helper.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';

class PresetRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<int> insertCustomerPreset(CustomerPreset preset) async {
    final db = await _dbHelper.database;
    final Map<String, dynamic> map = preset.toMap()..remove('id');
    return await db.insert('customer_presets', map);
  }

  Future<int> insertItemPreset(ItemPreset preset) async {
    final db = await _dbHelper.database;
    final Map<String, dynamic> map = preset.toMap()..remove('id');
    return await db.insert('item_presets', map);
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

  Future<int> updateCustomerPreset(CustomerPreset preset) async {
    final db = await _dbHelper.database;
    final Map<String, Object?> map = Map<String, Object?>.from(preset.toMap())
      ..remove('id');

    return await db.update(
      'customer_presets',
      map,
      where: 'id = ?',
      whereArgs: [preset.id],
    );
  }

  Future<int> updateItemPreset(ItemPreset preset) async {
    final db = await _dbHelper.database;
    final Map<String, Object?> map = Map<String, Object?>.from(preset.toMap())
      ..remove('id');

    return await db.update(
      'item_presets',
      map,
      where: 'id = ?',
      whereArgs: [preset.id],
    );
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