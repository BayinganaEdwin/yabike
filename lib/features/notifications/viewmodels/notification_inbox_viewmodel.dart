import 'package:flutter/material.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/services/i_notification_service.dart';
import '../../../data/services/notification_service.dart';

class NotificationInboxViewModel extends ChangeNotifier {
  final INotificationService _notificationService;

  NotificationInboxViewModel({
    INotificationService? notificationService,
  }) : _notificationService = notificationService ?? NotificationService();

  List<NotificationItem> _notifications = [];
  String _filter = 'all'; // all, budget, transaction, backup, insight
  bool _isLoading = true;

  List<NotificationItem> get notifications => _notifications;
  String get filter => _filter;
  bool get isLoading => _isLoading;

  List<NotificationItem> get filteredNotifications {
    if (_filter == 'all') return _notifications;
    return _notifications.where((n) => n.type == _filter).toList();
  }

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await _notificationService.getNotifications();
    } catch (e) {
      // Handle error silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationService.markAsRead(notificationId);
      await initialize();
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _notificationService.markAllAsRead();
      await initialize();
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> clearNotifications() async {
    try {
      await _notificationService.clearNotifications();
      await initialize();
    } catch (e) {
      // Handle error silently
    }
  }
}

