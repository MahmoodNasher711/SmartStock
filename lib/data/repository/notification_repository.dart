import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../local_database/local_database.dart';
import '../models/notification.dart';

class NotificationRepository {
  final SqlDB _sqlDB = SqlDB();

  Future<int> insertNotification(AppNotification notification) async {
    final db = await _sqlDB.db;
    
    final id = await db.insert('notifications', notification.toJson());
    
    // Apply Retention Policy (keep only max 100)
    await _enforceRetentionPolicy();
    
    return id;
  }

  Future<List<AppNotification>> getAllNotifications() async {
    final db = await _sqlDB.db;
    final results = await db.query(
      'notifications',
      orderBy: 'createdAt DESC',
    );
    return results.map((e) => AppNotification.fromJson(e)).toList();
  }

  Future<int> getUnreadCount() async {
    final db = await _sqlDB.db;
    final results = await db.rawQuery(
      'SELECT COUNT(*) as count FROM notifications WHERE isRead = 0'
    );
    if (results.isNotEmpty) {
      return Sqflite.firstIntValue(results) ?? 0;
    }
    return 0;
  }

  Future<int> markAsRead(int id) async {
    final db = await _sqlDB.db;
    return await db.update(
      'notifications',
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> markAllAsRead() async {
    final db = await _sqlDB.db;
    return await db.update(
      'notifications',
      {'isRead': 1},
      where: 'isRead = 0',
    );
  }

  Future<int> deleteNotification(int id) async {
    final db = await _sqlDB.db;
    return await db.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearAllNotifications() async {
    final db = await _sqlDB.db;
    return await db.delete('notifications');
  }

  Future<void> _enforceRetentionPolicy() async {
    final db = await _sqlDB.db;
    // Keep only the most recent 100 notifications
    await db.execute('''
      DELETE FROM notifications 
      WHERE id NOT IN (
        SELECT id FROM notifications 
        ORDER BY createdAt DESC 
        LIMIT 100
      )
    ''');
  }

  /// Deduplication Logic based on State Lifecycle
  Future<bool> shouldNotifyForProduct({
    required int entityId,
    required String newType,
    required String currentEndDate,
  }) async {
    final db = await _sqlDB.db;
    
    // Fetch all product-related notifications
    final results = await db.query(
      'notifications',
      where: "type LIKE 'product_%'",
      orderBy: 'createdAt DESC',
    );
    
    final notifications = results.map((e) => AppNotification.fromJson(e)).toList();
    
    // Find the latest notification for this specific entityId
    for (var notif in notifications) {
      if (notif.payload != null) {
        try {
          final payloadData = jsonDecode(notif.payload!);
          if (payloadData['entityId'] == entityId) {
            // Found the last notification for this product!
            
            // If the expiry date of the product has changed since this notification, 
            // it means the product entered a new lifecycle (e.g. was renewed/made safe).
            // In that case, we MUST notify again regardless of the type.
            final notifEndDate = payloadData['endDate'] as String?;
            if (notifEndDate != currentEndDate) {
              return true;
            }

            // OPTION B: Daily reminder for expired products
            if (newType == 'product_expired' && notif.type == 'product_expired') {
              try {
                final notifDate = DateTime.parse(notif.createdAt);
                final today = DateTime.now();
                final hoursSince = today.difference(notifDate).inHours;
                
                print('--- Deduplication Log for Expired Product ---');
                print('Last Notification Date: \${notifDate.toIso8601String()}');
                print('Current Date: \${today.toIso8601String()}');
                print('Hours Since Last Notification: \$hoursSince');
                
                if (notifDate.year == today.year && 
                    notifDate.month == today.month && 
                    notifDate.day == today.day) {
                  print('Daily Reminder Allowed = false (Already sent today)');
                  print('---------------------------------------------');
                  return false; // Already notified today
                }
                print('Daily Reminder Allowed = true (New day!)');
                print('---------------------------------------------');
                return true; // Notified on a previous day, remind again!
              } catch (_) {}
            }

            // Otherwise, only notify if the state (type) has changed
            return notif.type != newType;
          }
        } catch (e) {
          // Ignore parse errors
        }
      }
    }
    
    // No previous notification found for this product, so we should notify
    return true;
  }
}
