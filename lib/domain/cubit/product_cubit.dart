import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartstock/data/models/product.dart';
import '../../data/models/clients.dart';
import '../../data/repository/repository.dart';
import 'package:logger/logger.dart';
import '../../util/notification_helper.dart';

part 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final Repository repository;
  final logger = Logger();

  ProductCubit(this.repository) : super(GetInitial());

  List<Product> allProducts = [];

  // Fetch products by client ID
  Future<void> getAllProducts(int clientId) async {
    try {
      emit(GetProductInitial());
      allProducts = await repository.getAllProducts(clientId);
      emit(GetProductLoaded(products: allProducts));
    } catch (e) {
      logger.e("Error fetching products: ${e.toString()}");
      emit(GetProductFailed());
    }
  }

  // Fetch all products across all clients
  Future<void> fetchAllGlobalProducts() async {
    try {
      emit(GetProductInitial());
      allProducts = await repository.getAllGlobalProducts();
      emit(GetProductLoaded(products: allProducts));
    } catch (e) {
      logger.e("Error fetching all products: ${e.toString()}");
      emit(GetProductFailed());
    }
  }

  // Add a new product for a client
  Future<void> insertProduct({required Product product}) async {
    emit(CreateProductInitial());
    try {
      await repository.insertProduct(product);
      emit(CreateProductLoaded());
      await getAllProducts(product.clientId); // Refresh list
    } catch (e) {
      logger.e('Error inserting product:${e.toString()}');
      emit(CreateProductFailed());
    }
  }

  Future<void> updateProduct({required Product product}) async {
    emit(UpdateProductInitial());
    try {
      await repository.updateProduct(product);
      emit(UpdateProductLoaded());
      await getAllProducts(product.clientId); // Refresh list
    } catch (e) {
      logger.e('Error updating product: ${e.toString()}');
      emit(UpdateProductFailed());
    }
  }

  Future<void> deleteProduct({required int id, required int clientId}) async {
    emit(DeleteProductInitial());
    try {
      await repository.deleteProductById(id);
      emit(DeleteProductLoaded());
      await getAllProducts(clientId); // Refresh list
    } catch (e) {
      logger.e('Error deleting product:${e.toString()}');
      emit(DeleteProductFailed());
    }
  }
  // Check for expiring products and notify users
  Future<void> checkAndNotifyExpiringProducts() async {
    emit(CheckExpiringInitial());
    try {
      final today = DateTime.now();
      final targetDate = today.add(const Duration(days: 2));

      // Get grouped clients
      final groupedClients = await repository.getGroupedExpiringClients(targetDate);

      // Safely cast or retrieve the lists
      final todayClients = groupedClients['today'] ?? <Client>[];
      final nextDayClients = groupedClients['nextDay'] ?? <Client>[];
      final twoDayClients = groupedClients['twoDays'] ?? <Client>[];
      final expiredClients = groupedClients['expired'] ?? <Client>[];

      // Notify for each category
      if (todayClients.isNotEmpty) {
        await NotificationHelper.showNotification(
          'Products Expiring Today!',
          '${todayClients.length} client(s) have products expiring today.',
          payload: 'expiring_today',
        );
      }
      if (nextDayClients.isNotEmpty) {
        await NotificationHelper.showNotification(
          'Products Expiring Tomorrow!',
          '${nextDayClients.length} client(s) have products expiring tomorrow.',
          payload: 'expiring_tomorrow',
        );
      }
      if (twoDayClients.isNotEmpty) {
        await NotificationHelper.showNotification(
          'Products Expiring in 2 Days!',
          '${twoDayClients.length} client(s) have products expiring in 2 days.',
          payload: 'expiring_two_days',
        );
      }
      if (expiredClients.isNotEmpty) {
        await NotificationHelper.showNotification(
          'Expired Products!',
          '${expiredClients.length} client(s) have expired products.',
          payload: 'expired',
        );
      }

      // Emit the success state with grouped data
      emit(CheckExpiringSuccess({
        'today': todayClients,
        'nextDay': nextDayClients,
        'twoDays': twoDayClients,
        'expired': expiredClients,
      }));
    } catch (e) {
      logger.e('Error in checkAndNotifyExpiringProducts: $e');
      emit(CheckExpiringFailed());
    }
  }

}