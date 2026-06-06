import 'package:logger/logger.dart';
import 'package:smartstock/data/models/product.dart';
import '../database_operation/database_services.dart';
import '../models/clients.dart';

class Repository {
  final LocalServices localDb = LocalServices();
  final logger = Logger();

  ///get
  Future<List<Client>> getAllClients() async {
    List<Client> clients = [];
    List<Map<String, dynamic>> value = await localDb.getClients();
    clients = value.map((e) => Client.fromJson(e)).toList();
    return clients;
  }

  ///insert
  Future<int> insertClient(Client client) =>
      localDb.createClient(client: client);

  ///update
  Future<int> updateClient(Client client) =>
      localDb.updateClient(client: client);

  ///delete
  Future<int> deleteById(int id) => localDb.deleteClient(id: id);

  ///get products
  Future<List<Product>> getAllProducts(int clientId) async {
    List<Product> products = [];
    List<Map<String, dynamic>> value = await localDb.getProducts(clientId);
    products = value.map((e) => Product.fromJson(e)).toList();
    return products;
  }

  ///get all products globally
  Future<List<Product>> getAllGlobalProducts() async {
    List<Product> products = [];
    List<Map<String, dynamic>> value = await localDb.getAllGlobalProducts();
    products = value.map((e) => Product.fromJson(e)).toList();
    return products;
  }

  ///insert
  Future<int> insertProduct(Product product) =>
      localDb.createProduct(product: product);

  ///update
  Future<int> updateProduct(Product product) =>
      localDb.updateProduct(product: product);

  ///delete
  Future<int> deleteProductById(int id) => localDb.deleteProduct(id: id);

  /////

  // Get clients with products expiring today, tomorrow, and in two days
  Future<Map<String, List<Client>>> getGroupedExpiringClients(DateTime targetDate) async {
    final Map<String, List<Client>> groupedClients = {
      'today': <Client>[], // Ensure modifiable lists
      'nextDay': <Client>[],
      'twoDays': <Client>[],
      'expired': <Client>[],
    };

    try {
      final rawClients = await localDb.getClients();
      final clients = rawClients.map((e) => Client.fromJson(e)).toList();

      for (final client in clients) {
        final products = await localDb.getProducts(client.id!);
        for (final productData in products) {
          final product = Product.fromJson(productData);
          final endDate = DateTime.tryParse(product.endDate);

          if (endDate != null) {
            final diff = endDate.difference(DateTime.now()).inDays;

            // Ensure you're adding to the correct modifiable list
            if (diff < 0) {
              groupedClients['expired']!.add(client);
            } else if (diff == 0) {
              groupedClients['today']!.add(client);
            } else if (diff == 1) {
              groupedClients['nextDay']!.add(client);
            } else if (diff == 2) {
              groupedClients['twoDays']!.add(client);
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
