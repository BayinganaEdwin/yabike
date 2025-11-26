import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/notification_model.dart';

void main() {
  group('NotificationItem Model', () {
    group('Constructor', () {
      test('should create notification with required fields', () {
        final notification = NotificationItem(
          title: 'Budget Alert',
          message: 'You have exceeded your budget',
          type: 'budget',
        );

        expect(notification.id, isNotEmpty);
        expect(notification.title, equals('Budget Alert'));
        expect(notification.message, equals('You have exceeded your budget'));
        expect(notification.type, equals('budget'));
        expect(notification.isRead, isFalse);
        expect(notification.timestamp, isA<DateTime>());
      });

      test('should generate unique IDs', () {
        final notification1 = NotificationItem(
          title: 'Test 1',
          message: 'Message 1',
          type: 'budget',
        );

        final notification2 = NotificationItem(
          title: 'Test 2',
          message: 'Message 2',
          type: 'budget',
        );

        expect(notification1.id, isNot(equals(notification2.id)));
      });

      test('should use provided ID', () {
        final notification = NotificationItem(
          id: 'custom-id',
          title: 'Test',
          message: 'Message',
          type: 'budget',
        );

        expect(notification.id, equals('custom-id'));
      });

      test('should have default isRead as false', () {
        final notification = NotificationItem(
          title: 'Test',
          message: 'Message',
          type: 'budget',
        );

        expect(notification.isRead, isFalse);
      });

      test('should handle optional fields', () {
        final notification = NotificationItem(
          title: 'Test',
          message: 'Message',
          type: 'budget',
          payload: '{"budgetId": "123"}',
          icon: '🔔',
          isRead: true,
        );

        expect(notification.payload, equals('{"budgetId": "123"}'));
        expect(notification.icon, equals('🔔'));
        expect(notification.isRead, isTrue);
      });
    });

    group('getIcon', () {
      test('should return custom icon if provided', () {
        final notification = NotificationItem(
          title: 'Test',
          message: 'Message',
          type: 'budget',
          icon: '🎯',
        );

        expect(notification.getIcon(), equals('🎯'));
      });

      test('should return budget exceeded icon', () {
        final notification = NotificationItem(
          title: 'Budget Exceeded',
          message: 'You exceeded your budget',
          type: 'budget',
        );

        expect(notification.getIcon(), equals('🚨'));
      });

      test('should return budget alert icon', () {
        final notification = NotificationItem(
          title: 'Budget Alert',
          message: 'You are close to budget limit',
          type: 'budget',
        );

        expect(notification.getIcon(), equals('⚠️'));
      });

      test('should return default budget icon', () {
        final notification = NotificationItem(
          title: 'Budget Created',
          message: 'Your budget was created',
          type: 'budget',
        );

        expect(notification.getIcon(), equals('📊'));
      });

      test('should return transaction unusual icon', () {
        final notification = NotificationItem(
          title: 'Unusual Activity',
          message: 'Unusual transaction detected',
          type: 'transaction',
        );

        expect(notification.getIcon(), equals('⚡'));
      });

      test('should return default transaction icon', () {
        final notification = NotificationItem(
          title: 'New Transaction',
          message: 'You received money',
          type: 'transaction',
        );

        expect(notification.getIcon(), equals('💰'));
      });

      test('should return backup failed icon', () {
        final notification = NotificationItem(
          title: 'Backup Failed',
          message: 'Failed to backup data',
          type: 'backup',
        );

        expect(notification.getIcon(), equals('❌'));
      });

      test('should return default backup icon', () {
        final notification = NotificationItem(
          title: 'Backup Successful',
          message: 'Data backed up',
          type: 'backup',
        );

        expect(notification.getIcon(), equals('☁️'));
      });

      test('should return insight great icon', () {
        final notification = NotificationItem(
          title: 'Great Job!',
          message: 'You saved money this month',
          type: 'insight',
        );

        expect(notification.getIcon(), equals('🎉'));
      });

      test('should return default insight icon', () {
        final notification = NotificationItem(
          title: 'Spending Insight',
          message: 'Your spending pattern',
          type: 'insight',
        );

        expect(notification.getIcon(), equals('💡'));
      });

      test('should return default icon for unknown type', () {
        final notification = NotificationItem(
          title: 'Unknown',
          message: 'Unknown type',
          type: 'unknown',
        );

        expect(notification.getIcon(), equals('🔔'));
      });
    });

    group('copyWith', () {
      test('should create copy with updated fields', () {
        final original = NotificationItem(
          title: 'Original',
          message: 'Original message',
          type: 'budget',
          isRead: false,
        );

        final copy = original.copyWith(
          title: 'Updated',
          isRead: true,
        );

        expect(copy.title, equals('Updated'));
        expect(copy.isRead, isTrue);
        expect(copy.message, equals('Original message'));
        expect(copy.type, equals('budget'));
      });

      test('should keep original values when not specified', () {
        final original = NotificationItem(
          title: 'Test',
          message: 'Message',
          type: 'budget',
          payload: 'data',
        );

        final copy = original.copyWith(isRead: true);

        expect(copy.isRead, isTrue);
        expect(copy.title, equals('Test'));
        expect(copy.message, equals('Message'));
        expect(copy.payload, equals('data'));
      });
    });

    group('JSON Serialization', () {
      test('toJson should include all fields', () {
        final notification = NotificationItem(
          id: 'notif-123',
          title: 'Budget Alert',
          message: 'Budget warning',
          type: 'budget',
          payload: '{"budgetId":"123"}',
          isRead: true,
          icon: '⚠️',
        );

        final json = notification.toJson();

        expect(json['id'], equals('notif-123'));
        expect(json['title'], equals('Budget Alert'));
        expect(json['message'], equals('Budget warning'));
        expect(json['type'], equals('budget'));
        expect(json['payload'], equals('{"budgetId":"123"}'));
        expect(json['isRead'], isTrue);
        expect(json['icon'], equals('⚠️'));
        expect(json['timestamp'], isA<String>());
      });

      test('fromJson should create notification from JSON', () {
        final json = {
          'id': 'notif-456',
          'title': 'Transaction',
          'message': 'New transaction added',
          'type': 'transaction',
          'timestamp': '2024-01-15T10:30:00.000',
          'isRead': false,
        };

        final notification = NotificationItem.fromJson(json);

        expect(notification.id, equals('notif-456'));
        expect(notification.title, equals('Transaction'));
        expect(notification.message, equals('New transaction added'));
        expect(notification.type, equals('transaction'));
        expect(notification.isRead, isFalse);
      });

      test('should handle roundtrip serialization', () {
        final original = NotificationItem(
          id: 'test-123',
          title: 'Test Notification',
          message: 'Test message',
          type: 'insight',
          payload: 'test-payload',
          isRead: true,
          icon: '💡',
        );

        final json = original.toJson();
        final decoded = NotificationItem.fromJson(json);

        expect(decoded.id, equals(original.id));
        expect(decoded.title, equals(original.title));
        expect(decoded.message, equals(original.message));
        expect(decoded.type, equals(original.type));
        expect(decoded.payload, equals(original.payload));
        expect(decoded.isRead, equals(original.isRead));
        expect(decoded.icon, equals(original.icon));
      });
    });

    group('Notification Types', () {
      test('should handle budget notification type', () {
        final notification = NotificationItem(
          title: 'Budget',
          message: 'Budget message',
          type: 'budget',
        );

        expect(notification.type, equals('budget'));
      });

      test('should handle transaction notification type', () {
        final notification = NotificationItem(
          title: 'Transaction',
          message: 'Transaction message',
          type: 'transaction',
        );

        expect(notification.type, equals('transaction'));
      });

      test('should handle backup notification type', () {
        final notification = NotificationItem(
          title: 'Backup',
          message: 'Backup message',
          type: 'backup',
        );

        expect(notification.type, equals('backup'));
      });

      test('should handle insight notification type', () {
        final notification = NotificationItem(
          title: 'Insight',
          message: 'Insight message',
          type: 'insight',
        );

        expect(notification.type, equals('insight'));
      });
    });

    group('Read Status', () {
      test('should start as unread', () {
        final notification = NotificationItem(
          title: 'Test',
          message: 'Message',
          type: 'budget',
        );

        expect(notification.isRead, isFalse);
      });

      test('should allow marking as read', () {
        final notification = NotificationItem(
          title: 'Test',
          message: 'Message',
          type: 'budget',
          isRead: true,
        );

        expect(notification.isRead, isTrue);
      });

      test('should toggle read status with copyWith', () {
        final unread = NotificationItem(
          title: 'Test',
          message: 'Message',
          type: 'budget',
          isRead: false,
        );

        final read = unread.copyWith(isRead: true);

        expect(unread.isRead, isFalse);
        expect(read.isRead, isTrue);
      });
    });
  });
}

