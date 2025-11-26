import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/notification_model.dart';
import 'package:yabike/features/notifications/viewmodels/notification_inbox_viewmodel.dart';
import '../mocks/mock_notification_service.dart';

void main() {
  late MockNotificationService mockService;
  late NotificationInboxViewModel viewModel;

  setUp(() {
    mockService = MockNotificationService();
    viewModel = NotificationInboxViewModel(notificationService: mockService);
  });

  tearDown(() {
    mockService.reset();
  });

  group('NotificationInboxViewModel', () {
    group('Initialization', () {
      test('should start with loading state', () {
        expect(viewModel.isLoading, isTrue);
      });

      test('should have empty notifications initially', () {
        expect(viewModel.notifications, isEmpty);
      });

      test('should have default filter as "all"', () {
        expect(viewModel.filter, equals('all'));
      });

      test('should load notifications on initialize', () async {
        final notification = NotificationItem(
          title: 'Test',
          message: 'Test message',
          type: 'budget',
        );
        mockService.addNotification(notification);

        await viewModel.initialize();

        expect(viewModel.isLoading, isFalse);
        expect(viewModel.notifications, hasLength(1));
        expect(viewModel.notifications.first.title, equals('Test'));
      });

      test('should handle empty notifications on initialize', () async {
        await viewModel.initialize();

        expect(viewModel.isLoading, isFalse);
        expect(viewModel.notifications, isEmpty);
      });

      test('should handle errors during initialize silently', () async {
        mockService.shouldFail = true;

        await viewModel.initialize();

        expect(viewModel.isLoading, isFalse);
        expect(viewModel.notifications, isEmpty);
      });
    });

    group('Filtering', () {
      setUp(() async {
        mockService.addNotifications([
          NotificationItem(title: 'Budget 1', message: 'Message', type: 'budget'),
          NotificationItem(title: 'Transaction 1', message: 'Message', type: 'transaction'),
          NotificationItem(title: 'Budget 2', message: 'Message', type: 'budget'),
          NotificationItem(title: 'Backup 1', message: 'Message', type: 'backup'),
          NotificationItem(title: 'Insight 1', message: 'Message', type: 'insight'),
        ]);
        await viewModel.initialize();
      });

      test('should show all notifications with "all" filter', () {
        viewModel.setFilter('all');

        expect(viewModel.filteredNotifications, hasLength(5));
      });

      test('should filter budget notifications', () {
        viewModel.setFilter('budget');

        expect(viewModel.filteredNotifications, hasLength(2));
        expect(viewModel.filteredNotifications.every((n) => n.type == 'budget'), isTrue);
      });

      test('should filter transaction notifications', () {
        viewModel.setFilter('transaction');

        expect(viewModel.filteredNotifications, hasLength(1));
        expect(viewModel.filteredNotifications.first.type, equals('transaction'));
      });

      test('should filter backup notifications', () {
        viewModel.setFilter('backup');

        expect(viewModel.filteredNotifications, hasLength(1));
        expect(viewModel.filteredNotifications.first.type, equals('backup'));
      });

      test('should filter insight notifications', () {
        viewModel.setFilter('insight');

        expect(viewModel.filteredNotifications, hasLength(1));
        expect(viewModel.filteredNotifications.first.type, equals('insight'));
      });

      test('should return empty list for non-matching filter', () {
        viewModel.setFilter('unknown');

        expect(viewModel.filteredNotifications, isEmpty);
      });
    });

    group('Unread Count', () {
      test('should count unread notifications', () async {
        mockService.addNotifications([
          NotificationItem(title: 'Test 1', message: 'Message', type: 'budget', isRead: false),
          NotificationItem(title: 'Test 2', message: 'Message', type: 'budget', isRead: true),
          NotificationItem(title: 'Test 3', message: 'Message', type: 'budget', isRead: false),
        ]);
        await viewModel.initialize();

        expect(viewModel.unreadCount, equals(2));
      });

      test('should return 0 for all read notifications', () async {
        mockService.addNotifications([
          NotificationItem(title: 'Test 1', message: 'Message', type: 'budget', isRead: true),
          NotificationItem(title: 'Test 2', message: 'Message', type: 'budget', isRead: true),
        ]);
        await viewModel.initialize();

        expect(viewModel.unreadCount, equals(0));
      });

      test('should return 0 for empty notifications', () async {
        await viewModel.initialize();

        expect(viewModel.unreadCount, equals(0));
      });
    });

    group('Mark as Read', () {
      late String notificationId;

      setUp(() async {
        final notification = NotificationItem(
          title: 'Test',
          message: 'Message',
          type: 'budget',
          isRead: false,
        );
        notificationId = notification.id;
        mockService.addNotification(notification);
        await viewModel.initialize();
      });

      test('should mark notification as read', () async {
        expect(viewModel.unreadCount, equals(1));

        await viewModel.markAsRead(notificationId);

        expect(viewModel.unreadCount, equals(0));
      });

      test('should reload notifications after marking as read', () async {
        await viewModel.markAsRead(notificationId);

        expect(viewModel.notifications, hasLength(1));
      });

      test('should handle errors when marking as read silently', () async {
        mockService.shouldFail = true;

        await viewModel.markAsRead(notificationId);

        // Should not throw, should handle silently
        expect(viewModel.notifications, hasLength(1));
      });
    });

    group('Mark All as Read', () {
      setUp(() async {
        mockService.addNotifications([
          NotificationItem(title: 'Test 1', message: 'Message', type: 'budget', isRead: false),
          NotificationItem(title: 'Test 2', message: 'Message', type: 'budget', isRead: false),
          NotificationItem(title: 'Test 3', message: 'Message', type: 'budget', isRead: false),
        ]);
        await viewModel.initialize();
      });

      test('should mark all notifications as read', () async {
        expect(viewModel.unreadCount, equals(3));

        await viewModel.markAllAsRead();

        expect(viewModel.unreadCount, equals(0));
      });

      test('should reload notifications after marking all as read', () async {
        await viewModel.markAllAsRead();

        expect(viewModel.notifications, hasLength(3));
      });

      test('should handle errors when marking all as read silently', () async {
        mockService.shouldFail = true;

        await viewModel.markAllAsRead();

        // Should not throw, should handle silently
        expect(viewModel.notifications, hasLength(3));
      });
    });

    group('Clear Notifications', () {
      setUp(() async {
        mockService.addNotifications([
          NotificationItem(title: 'Test 1', message: 'Message', type: 'budget'),
          NotificationItem(title: 'Test 2', message: 'Message', type: 'budget'),
        ]);
        await viewModel.initialize();
      });

      test('should clear all notifications', () async {
        expect(viewModel.notifications, hasLength(2));

        await viewModel.clearNotifications();

        expect(viewModel.notifications, isEmpty);
      });

      test('should reload after clearing notifications', () async {
        await viewModel.clearNotifications();

        expect(viewModel.isLoading, isFalse);
      });

      test('should handle errors when clearing notifications silently', () async {
        mockService.shouldFail = true;

        await viewModel.clearNotifications();

        // Should not throw, should handle silently
        expect(viewModel.notifications, hasLength(2));
      });
    });

    group('Filter Changes', () {
      test('should notify listeners when filter changes', () {
        var notified = false;
        viewModel.addListener(() => notified = true);

        viewModel.setFilter('budget');

        expect(notified, isTrue);
        expect(viewModel.filter, equals('budget'));
      });

      test('should handle multiple filter changes', () {
        viewModel.setFilter('budget');
        expect(viewModel.filter, equals('budget'));

        viewModel.setFilter('transaction');
        expect(viewModel.filter, equals('transaction'));

        viewModel.setFilter('all');
        expect(viewModel.filter, equals('all'));
      });
    });

    group('Mixed Scenarios', () {
      test('should handle multiple operations in sequence', () async {
        // Add notifications
        mockService.addNotifications([
          NotificationItem(title: 'Budget', message: 'Message', type: 'budget', isRead: false),
          NotificationItem(title: 'Transaction', message: 'Message', type: 'transaction', isRead: false),
        ]);
        await viewModel.initialize();

        expect(viewModel.notifications, hasLength(2));
        expect(viewModel.unreadCount, equals(2));

        // Filter budget
        viewModel.setFilter('budget');
        expect(viewModel.filteredNotifications, hasLength(1));

        // Mark all as read
        await viewModel.markAllAsRead();
        expect(viewModel.unreadCount, equals(0));

        // Clear filter
        viewModel.setFilter('all');
        expect(viewModel.filteredNotifications, hasLength(2));
      });

      test('should maintain filter after reload', () async {
        mockService.addNotifications([
          NotificationItem(title: 'Budget 1', message: 'Message', type: 'budget'),
          NotificationItem(title: 'Transaction 1', message: 'Message', type: 'transaction'),
        ]);
        await viewModel.initialize();

        viewModel.setFilter('budget');
        expect(viewModel.filteredNotifications, hasLength(1));

        await viewModel.initialize();
        expect(viewModel.filter, equals('budget'));
        expect(viewModel.filteredNotifications, hasLength(1));
      });
    });

    group('Edge Cases', () {
      test('should handle very large notification list', () async {
        final notifications = List.generate(
          100,
          (index) => NotificationItem(
            title: 'Test $index',
            message: 'Message $index',
            type: index % 2 == 0 ? 'budget' : 'transaction',
          ),
        );
        mockService.addNotifications(notifications);
        await viewModel.initialize();

        expect(viewModel.notifications, hasLength(100));
        expect(viewModel.unreadCount, equals(100));
      });

      test('should handle rapid filter changes', () {
        for (var i = 0; i < 10; i++) {
          viewModel.setFilter(i % 2 == 0 ? 'budget' : 'transaction');
        }

        expect(viewModel.filter, equals('transaction'));
      });

      test('should handle empty string as filter', () async {
        mockService.addNotification(
          NotificationItem(title: 'Test', message: 'Message', type: 'budget'),
        );
        await viewModel.initialize();

        viewModel.setFilter('');

        expect(viewModel.filteredNotifications, isEmpty);
      });
    });
  });
}

