import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  // فتح قاعدة البيانات - تنشأ مرة واحدة فقط
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'mahsabi.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // ======== جدول الأصناف - المخزون ========
        await db.execute('''
          CREATE TABLE products(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT,
            barcode TEXT,
            buyPrice REAL,
            sellPrice REAL,
            stock INTEGER,
            minStock INTEGER
          )
        ''');

        // ======== جدول فواتير المبيعات ========
        await db.execute('''
          CREATE TABLE invoices(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customerName TEXT,
            paymentType TEXT,
            discount REAL,
            total REAL,
            date TEXT
          )
        ''');

        // ======== جدول تفاصيل الفاتورة ========
        await db.execute('''
          CREATE TABLE invoice_items(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            invoiceId INTEGER,
            productName TEXT,
            price REAL,
            qty INTEGER
          )
        ''');

        // ======== جدول الصيانة ========
        await db.execute('''
          CREATE TABLE repairs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customerName TEXT,
            customerPhone TEXT,
            deviceType TEXT,
            deviceModel TEXT,
            problem TEXT,
            notes TEXT,
            status TEXT,
            partsCost REAL,
            laborCost REAL,
            date TEXT
          )
        ''');

        // ======== جدول الديون ========
        await db.execute('''
          CREATE TABLE debts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            personName TEXT,
            type TEXT,
            amount REAL,
            date TEXT,
            isPaid INTEGER
          )
        ''');
      },
    );
  }

  // ============ دوال المخزون ============
  static Future<int> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    return await db.insert('products', product);
  }

  static Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await database;
    return await db.query('products', orderBy: 'id DESC');
  }

  static Future<int> updateProduct(int id, Map<String, dynamic> product) async {
    final db = await database;
    return await db.update('products', product, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ============ دوال المبيعات ============
  static Future<int> insertInvoice(Map<String, dynamic> invoice) async {
    final db = await database;
    return await db.insert('invoices', invoice);
  }

  static Future<int> insertInvoiceItem(Map<String, dynamic> item) async {
    final db = await database;
    return await db.insert('invoice_items', item);
  }

  static Future<List<Map<String, dynamic>>> getInvoices() async {
    final db = await database;
    return await db.query('invoices', orderBy: 'id DESC');
  }

  // خصم من المخزون بعد البيع
  static Future<void> decreaseStock(String productName, int qty) async {
    final db = await database;
    final result = await db.query('products', where: 'name = ?', whereArgs: [productName]);
    if (result.isNotEmpty) {
      final currentStock = result.first['stock'] as int;
      await db.update(
        'products',
        {'stock': currentStock - qty},
        where: 'name = ?',
        whereArgs: [productName],
      );
    }
  }

  // ============ دوال الصيانة ============
  static Future<int> insertRepair(Map<String, dynamic> repair) async {
    final db = await database;
    return await db.insert('repairs', repair);
  }

  static Future<List<Map<String, dynamic>>> getRepairs() async {
    final db = await database;
    return await db.query('repairs', orderBy: 'id DESC');
  }

  static Future<int> updateRepair(int id, Map<String, dynamic> repair) async {
    final db = await database;
    return await db.update('repairs', repair, where: 'id = ?', whereArgs: [id]);
  }
}
