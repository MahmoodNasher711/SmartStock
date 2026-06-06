import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Initialize Notifications
  static Future<void> initializeNotifications(
      Function(String?)? onNotificationResponse) async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && onNotificationResponse != null) {
          onNotificationResponse(response.payload);
        }
      },
    );

    // Request permissions for Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Show Notification with Logo
  static Future<bool> showNotification(String title, String body,
      {String? payload}) async {
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'smartstock_alerts_channel_v2', // NEW Channel ID to bypass cache
        'SmartStock Alerts', // Channel Name
        importance: Importance.max,
        priority: Priority.high,
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(''),
        enableVibration: true,
        playSound: true,
      );

      const NotificationDetails platformDetails =
      NotificationDetails(android: androidDetails);

      await _notificationsPlugin.show(
        DateTime.now().millisecond, // Unique Notification ID
        title,
        body,
        platformDetails,
        payload: payload,
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}