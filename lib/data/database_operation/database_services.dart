import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import '../local_database/local_database.dart';
import '../models/clients.dart';
import '../models/product.dart';

class LocalServices {
  final SqlDB sqlDb = SqlDB();

  Future<Database> _getDb() async {
    final Database? db = await sqlDb.db;
    if (db == null) {
      throw Exception("Database is not initialized.");
    }
    return db;
  }

  /// Add new client
  Future<int> createClient({required Client client}) async {
    final db = await _getDb();
    try {
      return await db.insert('clients', client.toJson());
    } catch (error) {
      // Ignore
      return -1;
    }
  }

  /// Get all clients
  Future<List<Map<String, dynamic>>> getClients() async {
    final db = await _getDb();
    try {
      return await db.query('clients');
    } catch (error) {
      // Ignore
      return [];
    }
  }

  /// Update client
  Future<int> updateClient({required Client client}) async {
    final db = await _getDb();
    try {
      return await db.update(
        'clients',
        client.toJson(),
        where: "id = ?",
        whereArgs: [client.id],
      );
    } catch (error) {
      // Ignore
      return -1;
    }
  }

  /// Delete client
  Future<int> deleteClient({required int id}) async {
    final db = await _getDb();
    try {
      // Delete all products associated with this client first (Cascade Delete)
      await db.delete('products', where: "clientId = ?", whereArgs: [id]);

      // Then delete the client
      return await db.delete('clients', where: "id = ?", whereArgs: [id]);
    } catch (error) {
      // Ignore
      return -1;
    }
  }

  /// Add new product
  Future<int> createProduct({required Product product}) async {
    final db = await _getDb();
    try {
      return await db.insert('products', product.toJson());
    } catch (error) {
      // Ignore
      return -1;
    }
  }

  /// Get all products for a client
  Future<List<Map<String, dynamic>>> getProducts(int clientId) async {
    final db = await _getDb();
    try {
      return await db.query(
        'products',
        where: 'clientId = ?',
        whereArgs: [clientId],
      );
    } catch (error) {
      // Ignore
      return [];
    }
  }

  /// Get all products globally (for Dashboard)
  Future<List<Map<String, dynamic>>> getAllGlobalProducts() async {
    final db = await _getDb();
    try {
      return await db.query('products');
    } catch (error) {
      // Ignore
      return [];
    }
  }

  /// Update product
  Future<int> updateProduct({required Product product}) async {
    final db = await _getDb();
    try {
      return await db.update(
        'products',
        product.toJson(),
        where: "id = ?",
        whereArgs: [product.id],
      );
    } catch (error) {
      // Ignore
      return -1;
    }
  }

  /// Delete product
  Future<int> deleteProduct({required int id}) async {
    final db = await _getDb();
    try {
      return await db.delete('products', where: "id = ?", whereArgs: [id]);
    } catch (error) {
      // Ignore
      return -1;
    }
  }

  /// Get clients with products expiring within 2 days
  Future<List<Map<String, dynamic>>> getClientsWithExpiringProducts(
    DateTime today,
  ) async {
    final db = await _getDb();
    final targetDate = DateFormat(
      'yyyy-MM-dd',
    ).format(today.add(const Duration(days: 2)));
    final startDate = DateFormat('yyyy-MM-dd').format(today);

    try {
      return await db.rawQuery(
        '''
        SELECT DISTINCT clients.id, clients.name
        FROM clients
        INNER JOIN products ON products.clientId = clients.id
        WHERE DATE(products.endDate) <= ? AND DATE(products.endDate) >= ?
      ''',
        [targetDate, startDate],
      );
    } catch (error) {
      // Ignore
      return [];
    }
  }

  /// Restore data transactionally
  Future<void> restoreDataTx(
    List<Client> clients,
    List<Product> products,
  ) async {
    final db = await _getDb();
    await db.transaction((txn) async {
      // 1. Clear current DB
      await txn.delete('products');
      await txn.delete('clients');

      // 2. Insert new data
      for (final client in clients) {
        await txn.insert('clients', client.toJson());
      }
      for (final product in products) {
        await txn.insert('products', product.toJson());
      }
    });
  }
}

