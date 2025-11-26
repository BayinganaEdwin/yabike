import 'package:yabike/data/models/notification_model.dart';
import 'package:yabike/data/services/i_notification_service.dart';

class MockNotificationService implements INotificationService {
  final List<NotificationItem> _notifications = [];
  bool shouldFail = false;

  @override
  Future<List<NotificationItem>> getNotifications() async {
    if (shouldFail) throw Exception('Failed to get notifications');
    return List.from(_notifications);
  }

  @override
  Future<int> getUnreadCount() async {
    if (shouldFail) throw Exception('Failed to get unread count');
    return _notifications.where((n) => !n.isRead).length;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    if (shouldFail) throw Exception('Failed to mark as read');
    
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead() async {
    if (shouldFail) throw Exception('Failed to mark all as read');
    
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }

  @override
  Future<void> clearNotifications() async {
    if (shouldFail) throw Exception('Failed to clear notifications');
    _notifications.clear();
  }

  // Test helper methods
  void addNotification(NotificationItem notification) {
    _notifications.add(notification);
  }

  void addNotifications(List<NotificationItem> notifications) {
    _notifications.addAll(notifications);
  }

  void clear() {
    _notifications.clear();
  }

  void reset() {
    _notifications.clear();
    shouldFail = false;
  }
}

