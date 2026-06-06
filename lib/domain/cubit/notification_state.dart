import '../../data/models/notification.dart';

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<AppNotification> notifications;
  final int unreadCount;

  NotificationLoaded(this.notifications, this.unreadCount);
}

class NotificationError extends NotificationState {
  final String message;

  NotificationError(this.message);
}
