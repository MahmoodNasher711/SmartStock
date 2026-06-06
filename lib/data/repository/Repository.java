import 'package:logger/logger.dart';
import 'package:smartstock/data/models/product.dart';
import '../database_operation/database_services.dart';
import '../models/clients.dart';

class Repository {
  final LocalServices localDb = LocalServices();
  final logger = Logger();

  /// Get all clients
  Future<List<Client>> getAllClients() async {
    try {
      final value = await localDb.getClients();
      logger.d('Fetched Clients: $value');
      return value.map((e) => Client.fromJson(e)).toList();
    } catch (e) {
      logger.e('Error fetching clients: $e');
      return [];
    }
  }

  /// Insert client
  Future<int> insertClient(Client client) => localDb.createClient(client: client);

  /// Update client
  Future<int> updateClient(Client client) => localDb.updateClient(client: client);

  /// Delete client
  Future<int> deleteById(int id) => localDb.deleteClient(id: id);

  /// Get all products for a specific client
  Future<List<Product>> getAllProducts(int clientId) async {
    try {
      final value = await localDb.getProducts(clientId);
      logger.d('Fetched Products: $value');
      return value.map((e) => Product.fromJson(e)).toList();
    } catch (e) {
      logger.e('Error fetching products: $e');
      return [];
    }
  }

  /// Insert product
  Future<int> insertProduct(Product product) => localDb.createProduct(product: product);

  /// Update product
  Future<int> updateProduct(Product product) => localDb.updateProducts(product: product);

  /// Delete product
  Future<int> deleteProductById(int id) => localDb.deleteProduct(id: id);

  /// Get clients with products expiring today, tomorrow, or in two days
  Future<Map<String, List<Client>>> getGroupedExpiringClients(DateTime targetDate) async {
    final Map<String, List<Client>> groupedClients = {
      'today': <Client>[],
      'nextDay': <Client>[],
      'twoDays': <Client>[],
      'expired': <Client>[],
    };

    try {
      final rawClients = await localDb.getClients();
      final clients = rawClients.map((e) => Client.fromJson(e)).toList();
      final rawProducts = await localDb.getProducts(-1); // Fetch all products
      final products = rawProducts.map((e) => Product.fromJson(e)).toList();

      final Map<int, List<Product>> clientProducts = {};
      for (final product in products) {
        clientProducts.putIfAbsent(product.clientId, () => []).add(product);
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final Set<int> processedClients = {}; // Avoid duplicates

      for (final client in clients) {
        if (!clientProducts.containsKey(client.id)) continue;

        for (final product in clientProducts[client.id]!) {
          final endDate = DateTime.tryParse(product.endDate);

          if (endDate != null) {
            final diff = endDate.difference(today).inDays;

            if (!processedClients.contains(client.id)) {
              if (diff < 0) {
                groupedClients['expired']!.add(client);
              } else if (diff == 0) {
                groupedClients['today']!.add(client);
              } else if (diff == 1) {
                groupedClients['nextDay']!.add(client);
              } else if (diff == 2) {
                groupedClients['twoDays']!.add(client);
              }
              processedClients.add(client.id!);
            }
          }
        }
      }

      return groupedClients;
    } catch (e) {
      logger.e('Error grouping clients: $e');
      return groupedClients;
    }
  }
}