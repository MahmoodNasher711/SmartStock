import 'package:workmanager/workmanager.dart';
import 'dart:convert';
import '../data/repository/repository.dart';
import '../data/repository/notification_repository.dart';
import '../data/models/notification.dart';
import 'notification_helper.dart';

import 'package:logger/logger.dart';

const checkProductsTask = 'check_expiring_products';
final _logger = Logger();

class BackgroundTask {
  static void initializeWorkManager() {
    _logger.d('WORKMANAGER INITIALIZED');
    Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  static void registerPeriodicTask() {
    _logger.d('PERIODIC TASK REGISTERED');
    Workmanager().registerPeriodicTask(
      '1', // Unique ID
      checkProductsTask,
      frequency: const Duration(hours: 24), // Runs every 24 hours
      initialDelay: const Duration(seconds: 10), // Adjust if needed
    );
  }
  static Future<Map<String, dynamic>> runManualScan() async {
    _logger.d('================= NOTIFICATION SCAN STARTED =================');
    final repository = Repository();
    final notificationRepo = NotificationRepository();
    
    int expiredCount = 0;
    int expiringSoonCount = 0;
    int notificationsCreated = 0;
    int notificationsSkipped = 0;
    
    // Fetch all products
    final allClients = await repository.getAllClients();
    _logger.d('Found ${allClients.length} clients to check.');
    
    final today = DateTime.now();
    
    for (var client in allClients) {
      final products = await repository.getAllProducts(client.id!);
      for (var product in products) {
        try {
          final endDate = DateTime.parse(product.endDate);
          final difference = endDate.difference(today).inDays;
          
          String? notifyType;
          String? title;
          String? body;
          
          if (difference < 0) {
            notifyType = 'product_expired';
            title = 'Expired Product Alert';
            body = 'Product "${product.name}" for client "${client.name}" has expired.';
            expiredCount++;
          } else if (difference <= 2) {
            notifyType = 'product_expiring_soon';
            title = 'Expiring Soon Alert';
            body = 'Product "${product.name}" for client "${client.name}" will expire in $difference days.';
            expiringSoonCount++;
          }
          
          if (notifyType != null) {
            _logger.d('Product: ${product.name}, End Date: ${product.endDate}, Difference in days: $difference');
            _logger.d('NotifyType is $notifyType for ${product.name}. Checking Deduplication...');
            
            // Deduplication Logic based on State Lifecycle
            final shouldNotify = await notificationRepo.shouldNotifyForProduct(
              entityId: product.id!,
              newType: notifyType,
              currentEndDate: product.endDate,
            );
            _logger.d('Should notify? $shouldNotify');
            
            if (shouldNotify) {
              final payload = jsonEncode({
                "version": 1,
                "type": notifyType,
                "entityId": product.id,
                "route": "alerts",
                "endDate": product.endDate,
              });
              
              final appNotification = AppNotification(
                title: title!,
                body: body!,
                type: notifyType,
                createdAt: DateTime.now().toIso8601String(),
                payload: payload,
              );
              
              await notificationRepo.insertNotification(appNotification);
              _logger.d('Notification inserted to DB.');
              final success = await NotificationHelper.showNotification(title, body, payload: payload);
              _logger.d('Notification shown: $success');
              notificationsCreated++;
            } else {
              _logger.d('Notification SKIPPED due to Deduplication.');
              notificationsSkipped++;
            }
          }
        } catch (e) {
          _logger.d('Error parsing product ${product.name}: $e');
        }
      }
    }
    
    // Test 4: Final Database Review
    final allNotifs = await notificationRepo.getAllNotifications();
    _logger.d('--- FINAL DATABASE REVIEW ---');
    _logger.d('Total Records in DB: \${allNotifs.length}');
    _logger.d('Top 5 Newest Notifications:');
    for (int i = 0; i < allNotifs.length && i < 5; i++) {
      final n = allNotifs[i];
      _logger.d('  [\${i + 1}] ID: \${n.id} | Type: \${n.type} | CreatedAt: \${n.createdAt} | IsRead: \${n.isRead}');
    }
    _logger.d('-----------------------------');

    _logger.d('================= NOTIFICATION SCAN ENDED =================');
    
    return {
      'expired': expiredCount,
      'expiringSoon': expiringSoonCount,
      'created': notificationsCreated,
      'skipped': notificationsSkipped,
    };
  }
}
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == 'check_expiring_products') {
      _logger.d('BACKGROUND TASK STARTED');
      await BackgroundTask.runManualScan();
      _logger.d('BACKGROUND TASK COMPLETED');
    }
    return Future.value(true);
  });
}
