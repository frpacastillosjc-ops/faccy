import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'facilitrack.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        // Upgrade logic (can stay or be moved to onOpen for simpler sync)
      },
      onOpen: (db) async {
        // Ensure therequested admin credentials are set every time the database opens
        final adminPass = _hashPassword('admin');
        final countResult = await db.query(
          'users',
          where: 'username = ?',
          whereArgs: ['admin'],
        );

        if (countResult.isEmpty) {
          await db.insert('users', {
            'username': 'admin',
            'email': 'superadmin@gmail.com',
            'password': adminPass,
            'role': 'admin',
          });
        } else {
          await db.update(
            'users',
            {
              'email': 'superadmin@gmail.com',
              'password': adminPass,
              'role': 'admin',
            },
            where: 'username = ?',
            whereArgs: ['admin'],
          );
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT DEFAULT 'user',
        created_at TEXT DEFAULT (datetime('now'))
      )
    ''');

    // 2. Suppliers
    await db.execute('''
      CREATE TABLE suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        contact TEXT,
        address TEXT,
        created_at TEXT DEFAULT (datetime('now'))
      )
    ''');

    // 3. Products
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_name TEXT NOT NULL,
        category TEXT,
        description TEXT,
        quantity INTEGER DEFAULT 0,
        price REAL DEFAULT 0.00,
        created_at TEXT DEFAULT (datetime('now'))
      )
    ''');

    // 4. Inventory
    await db.execute('''
      CREATE TABLE inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_name TEXT NOT NULL,
        category TEXT,
        stock INTEGER DEFAULT 0,
        reorder_level INTEGER DEFAULT 10,
        location TEXT,
        last_updated TEXT DEFAULT (datetime('now')),
        created_at TEXT DEFAULT (datetime('now'))
      )
    ''');

    // 5. Inventory Logs
    await db.execute('''
      CREATE TABLE inventory_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        inventory_id INTEGER,
        action TEXT,
        changed_by INTEGER,
        quantity_change INTEGER,
        timestamp TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (inventory_id) REFERENCES inventory(id) ON DELETE CASCADE,
        FOREIGN KEY (changed_by) REFERENCES users(id) ON DELETE SET NULL
      )
    ''');

    // 6. Orders
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_date TEXT NOT NULL,
        user_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // 7. Order Items
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id)
      )
    ''');

    // 8. Maintenance Reports
    await db.execute('''
      CREATE TABLE maintenance_reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        issue TEXT NOT NULL,
        location TEXT NOT NULL,
        status TEXT DEFAULT 'pending',
        created_at TEXT DEFAULT (datetime('now'))
      )
    ''');

    // 9. Maintenance Tasks
    await db.execute('''
      CREATE TABLE maintenance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        status TEXT DEFAULT 'pending',
        due_date TEXT,
        created_by INTEGER,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // 10. Receiving Records
    await db.execute('''
      CREATE TABLE receiving_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        document_no TEXT,
        date_received TEXT,
        received_from TEXT,
        facility_to TEXT,
        total_items INTEGER DEFAULT 0,
        total_cost REAL DEFAULT 0.00,
        total_price REAL DEFAULT 0.00,
        status TEXT DEFAULT 'Created',
        created_at TEXT DEFAULT (datetime('now'))
      )
    ''');

    // Seed default admin
    final adminPass = _hashPassword('admin');
    await db.insert('users', {
      'username': 'admin',
      'email': 'superadmin@gmail.com',
      'password': adminPass,
      'role': 'admin',
    });

    // Seed mock users
    await db.insert('users', {
      'username': 'student',
      'email': 'student@gmail.com',
      'password': adminPass,
      'role': 'user',
    });
    await db.insert('users', {
      'username': 'manager1',
      'email': 'manager@facilitrack.com',
      'password': adminPass,
      'role': 'user',
    });

    // Seed suppliers
    await db.insert('suppliers', {
      'name': 'Tech Solutions Inc.',
      'contact': 'John Doe - 555-0101',
      'address': '123 Tech Park, Silicon Valley',
    });
    await db.insert('suppliers', {
      'name': 'Office Supplies Co.',
      'contact': 'Jane Smith - 555-0202',
      'address': '456 Paper St, New York',
    });
    await db.insert('suppliers', {
      'name': 'Global Cleaners',
      'contact': 'Mike Brown - 555-0303',
      'address': '789 Soap Ave, Chicago',
    });

    // Seed products
    await db.insert('products', {
      'product_name': 'Ergonomic Office Chair',
      'category': 'Furniture',
      'description': 'High-back mesh chair',
      'quantity': 50,
      'price': 150.00,
    });
    await db.insert('products', {
      'product_name': 'Dell Latitude Laptop',
      'category': 'Electronics',
      'description': 'i7, 16GB RAM, 512GB SSD',
      'quantity': 20,
      'price': 1200.00,
    });
    await db.insert('products', {
      'product_name': 'Projector',
      'category': 'Electronics',
      'description': '1080p Wireless Projector',
      'quantity': 5,
      'price': 450.00,
    });
    await db.insert('products', {
      'product_name': 'Whiteboard Markers (Pack)',
      'category': 'Stationery',
      'description': 'Red, Blue, Black, Green',
      'quantity': 100,
      'price': 15.00,
    });
    await db.insert('products', {
      'product_name': 'Cleaning Solution (5L)',
      'category': 'Cleaning',
      'description': 'Multi-purpose cleaner',
      'quantity': 30,
      'price': 25.00,
    });

    // Seed inventory
    await db.insert('inventory', {
      'item_name': 'A4 Paper Ream',
      'category': 'Stationery',
      'stock': 500,
      'reorder_level': 50,
      'location': 'Storage Room A',
    });
    await db.insert('inventory', {
      'item_name': 'Batteries AA',
      'category': 'Electronics',
      'stock': 200,
      'reorder_level': 20,
      'location': 'Cabinet 2',
    });
    await db.insert('inventory', {
      'item_name': 'Light Bulbs (LED)',
      'category': 'Maintenance',
      'stock': 100,
      'reorder_level': 10,
      'location': 'Maintenance Closet',
    });

    // Seed maintenance reports
    await db.insert('maintenance_reports', {
      'username': 'employee1',
      'issue': 'Air conditioner in Meeting Room B is leaking water.',
      'location': 'Meeting Room B',
      'status': 'pending',
    });
    await db.insert('maintenance_reports', {
      'username': 'manager1',
      'issue': 'Projector in Conference Hall not displaying colors correctly.',
      'location': 'Conference Hall',
      'status': 'in_progress',
    });
    await db.insert('maintenance_reports', {
      'username': 'employee1',
      'issue': 'Desks on 2nd floor are wobbly.',
      'location': '2nd Floor Office',
      'status': 'done',
    });
    await db.insert('maintenance_reports', {
      'username': 'admin',
      'issue': 'Main entrance door hinge is squeaking.',
      'location': 'Main Entrance',
      'status': 'pending',
    });

    // Seed orders
    final now = DateTime.now().toIso8601String().split('T')[0];
    await db.insert('orders', {'order_date': now, 'user_id': 1});
    await db.insert('orders', {'order_date': now, 'user_id': 1});

    // Seed order items
    await db.insert('order_items', {
      'order_id': 1,
      'product_id': 4,
      'quantity': 10,
      'price': 150.00,
    });
    await db.insert('order_items', {
      'order_id': 2,
      'product_id': 2,
      'quantity': 2,
      'price': 2400.00,
    });
  }

  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ──────────── User Operations ────────────

  Future<Map<String, dynamic>?> authenticateUser(
    String usernameOrEmail,
    String password,
  ) async {
    final db = await database;
    final hash = _hashPassword(password);
    final results = await db.query(
      'users',
      where: '(username = ? OR email = ?) AND password = ?',
      whereArgs: [usernameOrEmail, usernameOrEmail, hash],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> registerUser(
    String username,
    String email,
    String password,
  ) async {
    final db = await database;
    final hash = _hashPassword(password);
    return await db.insert('users', {
      'username': username,
      'email': email,
      'password': hash,
      'role': 'user',
    });
  }

  Future<bool> usernameOrEmailExists(String username, String email) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'username = ? OR email = ?',
      whereArgs: [username, email],
      limit: 1,
    );
    return results.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users', orderBy: 'id DESC');
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateUser(int id, Map<String, dynamic> data) async {
    final db = await database;
    if (data.containsKey('password') && data['password'] != null) {
      data['password'] = _hashPassword(data['password']);
    }
    return await db.update('users', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // ──────────── Product Operations ────────────

  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await database;
    return await db.query('products', orderBy: 'product_name ASC');
  }

  Future<List<Map<String, dynamic>>> getRecentProducts({int limit = 5}) async {
    final db = await database;
    return await db.query('products', orderBy: 'id DESC', limit: limit);
  }

  Future<int> getProductCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as total FROM products');
    return result.first['total'] as int;
  }

  Future<int> getTotalInventoryQuantity() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM products',
    );
    return (result.first['total'] as num).toInt();
  }

  Future<int> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    return await db.insert('products', product);
  }

  Future<int> updateProduct(int id, Map<String, dynamic> product) async {
    final db = await database;
    return await db.update(
      'products',
      product,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getProductById(int id) async {
    final db = await database;
    final results = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  // ──────────── Inventory Operations ────────────

  Future<List<Map<String, dynamic>>> getInventory({String? search}) async {
    final db = await database;
    if (search != null && search.isNotEmpty) {
      return await db.query(
        'inventory',
        where: 'item_name LIKE ? OR category LIKE ?',
        whereArgs: ['%$search%', '%$search%'],
        orderBy: 'item_name ASC',
      );
    }
    return await db.query('inventory', orderBy: 'item_name ASC');
  }

  Future<int> getInventoryItemCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as total FROM inventory');
    return result.first['total'] as int;
  }

  Future<int> getLowStockCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as low FROM inventory WHERE stock < 5',
    );
    return result.first['low'] as int;
  }

  Future<int> getOutOfStockCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as out_count FROM inventory WHERE stock = 0',
    );
    return result.first['out_count'] as int;
  }

  Future<int> insertInventoryItem(Map<String, dynamic> item) async {
    final db = await database;
    return await db.insert('inventory', item);
  }

  Future<int> updateInventoryItem(int id, Map<String, dynamic> item) async {
    final db = await database;
    item['last_updated'] = DateTime.now().toIso8601String();
    return await db.update('inventory', item, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteInventoryItem(int id) async {
    final db = await database;
    return await db.delete('inventory', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getInventoryItemById(int id) async {
    final db = await database;
    final results = await db.query(
      'inventory',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  // ──────────── Supplier Operations ────────────

  Future<List<Map<String, dynamic>>> getAllSuppliers() async {
    final db = await database;
    return await db.query('suppliers', orderBy: 'id DESC');
  }

  Future<int> insertSupplier(Map<String, dynamic> supplier) async {
    final db = await database;
    return await db.insert('suppliers', supplier);
  }

  Future<int> updateSupplier(int id, Map<String, dynamic> supplier) async {
    final db = await database;
    return await db.update(
      'suppliers',
      supplier,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteSupplier(int id) async {
    final db = await database;
    return await db.delete('suppliers', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getSupplierById(int id) async {
    final db = await database;
    final results = await db.query(
      'suppliers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  // ──────────── Order Operations ────────────

  Future<List<Map<String, dynamic>>> getAllOrders() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT o.id, o.order_date, u.username,
        (SELECT SUM(quantity * price) FROM order_items WHERE order_id = o.id) as total_amount
      FROM orders o
      LEFT JOIN users u ON o.user_id = u.id
      ORDER BY o.order_date DESC
    ''');
  }

  Future<int> insertOrder({
    required int userId,
    required String orderDate,
    required List<Map<String, dynamic>> items,
  }) async {
    final db = await database;
    return await db.transaction((txn) async {
      final orderId = await txn.insert('orders', {
        'order_date': orderDate,
        'user_id': userId,
      });

      for (var item in items) {
        await txn.insert('order_items', {
          'order_id': orderId,
          'product_id': item['product_id'],
          'quantity': item['quantity'],
          'price': item['price'],
        });
      }
      return orderId;
    });
  }

  Future<int> insertOrderItem(Map<String, dynamic> item) async {
    final db = await database;
    return await db.insert('order_items', item);
  }

  Future<List<Map<String, dynamic>>> getOrderItems(int orderId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT oi.*, p.product_name
      FROM order_items oi
      LEFT JOIN products p ON oi.product_id = p.id
      WHERE oi.order_id = ?
    ''',
      [orderId],
    );
  }

  // ──────────── Maintenance Operations ────────────

  Future<List<Map<String, dynamic>>> getMaintenanceTasks() async {
    final db = await database;
    return await db.query('maintenance', orderBy: 'due_date DESC');
  }

  Future<int> insertMaintenanceTask(Map<String, dynamic> task) async {
    final db = await database;
    return await db.insert('maintenance', task);
  }

  Future<int> updateMaintenanceTask(int id, Map<String, dynamic> task) async {
    final db = await database;
    return await db.update(
      'maintenance',
      task,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteMaintenanceTask(int id) async {
    final db = await database;
    return await db.delete('maintenance', where: 'id = ?', whereArgs: [id]);
  }

  // ──────────── Maintenance Report Operations ────────────

  Future<List<Map<String, dynamic>>> getMaintenanceReports() async {
    final db = await database;
    return await db.query('maintenance_reports', orderBy: 'created_at DESC');
  }

  Future<List<Map<String, dynamic>>> getMaintenanceReportsByUser(String username) async {
    final db = await database;
    return await db.query(
      'maintenance_reports',
      where: 'username = ?',
      whereArgs: [username],
      orderBy: 'created_at DESC',
    );
  }

  Future<int> getPendingReportCount() async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as total FROM maintenance_reports WHERE status = 'pending' OR status = 'in_progress'",
    );
    return result.first['total'] as int;
  }

  Future<int> getPendingTaskCount() async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as total FROM maintenance WHERE status = 'pending' OR status = 'in_progress'",
    );
    return result.first['total'] as int;
  }

  Future<int> getReportCountByUser(String username) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM maintenance_reports WHERE username = ?',
      [username],
    );
    return result.first['total'] as int;
  }

  Future<Map<String, dynamic>?> getLatestReport() async {
    final db = await database;
    final results = await db.query(
      'maintenance_reports',
      orderBy: 'created_at DESC',
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<Map<String, dynamic>?> getMostActiveUser() async {
    final db = await database;
    final results = await db.rawQuery('''
      SELECT username, COUNT(*) as report_count
      FROM maintenance_reports
      GROUP BY username
      ORDER BY report_count DESC
      LIMIT 1
    ''');
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> insertMaintenanceReport(Map<String, dynamic> report) async {
    final db = await database;
    return await db.insert('maintenance_reports', report);
  }

  Future<int> updateReportStatus(int id, String status) async {
    final db = await database;
    return await db.update(
      'maintenance_reports',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ──────────── Receiving Operations ────────────

  Future<List<Map<String, dynamic>>> getReceivingRecords() async {
    final db = await database;
    return await db.query('receiving_records', orderBy: 'date_received DESC');
  }

  Future<int> insertReceivingRecord(Map<String, dynamic> record) async {
    final db = await database;
    return await db.insert('receiving_records', record);
  }

  // ──────────── Report Queries ────────────

  Future<List<Map<String, dynamic>>> getOrdersReport({
    String? startDate,
    String? endDate,
  }) async {
    final db = await database;
    String sql = '''
      SELECT o.id, o.order_date, u.username, p.product_name, oi.quantity,
        (oi.quantity * oi.price) AS total
      FROM orders o
      JOIN order_items oi ON o.id = oi.order_id
      JOIN products p ON oi.product_id = p.id
      JOIN users u ON o.user_id = u.id
      WHERE 1=1
    ''';
    final args = <dynamic>[];

    if (startDate != null && endDate != null) {
      sql += ' AND o.order_date BETWEEN ? AND ?';
      args.addAll([startDate, endDate]);
    }
    sql += ' ORDER BY o.order_date DESC';

    return await db.rawQuery(sql, args);
  }

  Future<List<Map<String, dynamic>>> getProductsReport({
    String? category,
  }) async {
    final db = await database;
    String sql =
        'SELECT id, product_name, category, quantity, price FROM products WHERE 1=1';
    final args = <dynamic>[];

    if (category != null && category.isNotEmpty) {
      sql += ' AND category = ?';
      args.add(category);
    }
    sql += ' ORDER BY product_name ASC';

    return await db.rawQuery(sql, args);
  }

  Future<List<Map<String, dynamic>>> getInventoryReport() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT category, SUM(quantity) as total_quantity, SUM(quantity * price) as total_value
      FROM products
      GROUP BY category
      ORDER BY category ASC
    ''');
  }

  Future<List<Map<String, dynamic>>> getMaintenanceReport() async {
    final db = await database;
    return await db.query('maintenance_reports', orderBy: 'created_at DESC');
  }

  Future<Map<String, dynamic>?> getLatestProduct() async {
    final db = await database;
    final results = await db.query(
      'products',
      columns: ['product_name', 'created_at'],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateMaintenanceReportStatus(int id, String status) async {
    final db = await database;
    return await db.update(
      'maintenance_reports',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertUser(String username, String email, String password, String role) async {
    final db = await database;
    final hash = _hashPassword(password);
    return await db.insert('users', {
      'username': username,
      'email': email,
      'password': hash,
      'role': role,
    });
  }
}