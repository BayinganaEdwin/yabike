import '../models/notification_model.dart';

/// Interface for notification service
/// This allows for dependency injection and testing
abstract class INotificationService {
  /// Get all notifications
  Future<List<NotificationItem>> getNotifications();

  /// Get unread notification count
  Future<int> getUnreadCount();

  /// Mark notification as read by ID
  Future<void> markAsRead(String notificationId);

  /// Mark all notifications as read
  Future<void> markAllAsRead();

  /// Clear all notifications
  Future<void> clearNotifications();
}

