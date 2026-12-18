import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._init();

  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDB('kilatbon.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customer_presets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT,
        is_favorite INTEGER NOT NULL DEFAULT 0, /* 0 = not favorite, 1 = favorite */
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE item_presets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        default_price INTEGER NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0, /* 0 = not favorite, 1 = favorite */
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        receipt_number TEXT NOT NULL UNIQUE,
        customer_name TEXT NOT NULL,
        customer_address TEXT,
        total_amount INTEGER NOT NULL,
        is_paid INTEGER NOT NULL DEFAULT 0, /* 0 = not paid, 1 = paid */
        is_exported INTEGER NOT NULL DEFAULT 0, /* 0 = not exported, 1 = exported */
        created_at INTEGER NOT NULL,
        paid_at INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
        item_name TEXT NOT NULL,
        is_custom INTEGER NOT NULL DEFAULT 0, /* 0 = not custom, 1 = custom */
        quantity INTEGER,
        unit_price INTEGER,
        custom_qty TEXT,
        total_price INTEGER NOT NULL
      )
    ''');
  }
}