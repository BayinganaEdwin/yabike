import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/budget_model.dart';

void main() {
  group('Budget Model', () {
    group('Computed Properties', () {
      test('remaining should calculate correctly', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 300.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.remaining, equals(700.0));
      });

      test('remaining should handle zero spent', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 0.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.remaining, equals(1000.0));
      });

      test('remaining should handle negative when exceeded', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 1500.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.remaining, equals(-500.0));
      });

      test('percentageUsed should calculate correctly', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 500.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.percentageUsed, equals(50.0));
      });

      test('percentageUsed should return 0 for zero amount', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 0.0,
          spent: 100.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.percentageUsed, equals(0.0));
      });

      test('percentageUsed should clamp at 100', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 2000.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.percentageUsed, equals(100.0));
      });

      test('isExceeded should return true when spent exceeds amount', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 1500.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.isExceeded, isTrue);
      });

      test('isExceeded should return false when spent is less than amount', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 500.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.isExceeded, isFalse);
      });

      test('status should return "exceeded" when percentage >= 100', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 1000.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.status, equals('exceeded'));
      });

      test('status should return "critical" when percentage >= 80', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 850.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.status, equals('critical'));
      });

      test('status should return "warning" when percentage >= 60', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 650.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.status, equals('warning'));
      });

      test('status should return "good" when percentage < 60', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 500.0,
          period: 'monthly',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );

        expect(budget.status, equals('good'));
      });

      test('daysRemaining should calculate correctly', () {
        final now = DateTime.now();
        final endDate = now.add(const Duration(days: 10));
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 0.0,
          period: 'monthly',
          startDate: now,
          endDate: endDate,
        );

        // Allow some tolerance since time passes during test execution
        final daysRemaining = budget.daysRemaining;
        expect(daysRemaining, greaterThanOrEqualTo(9));
        expect(daysRemaining, lessThanOrEqualTo(10));
      });
    });

    group('JSON Serialization', () {
      test('toJson should include all fields', () {
        final budget = Budget(
          name: 'Test Budget',
          category: 'Food',
          amount: 1000.0,
          spent: 300.0,
          period: 'monthly',
          startDate: DateTime(2024, 1, 1),
          endDate: DateTime(2024, 1, 31),
          walletId: 'wallet123',
        );

        final json = budget.toJson();

        expect(json['name'], equals('Test Budget'));
        expect(json['category'], equals('Food'));
        expect(json['amount'], equals(1000.0));
        expect(json['spent'], equals(300.0));
        expect(json['period'], equals('monthly'));
        expect(json['isActive'], isTrue);
        expect(json['walletId'], equals('wallet123'));
        expect(json['id'], isA<String>());
      });

      test('fromJson should create Budget from JSON', () {
        final json = {
          'id': 'test-id',
          'name': 'Test Budget',
          'category': 'Food',
          'amount': 1000.0,
          'spent': 300.0,
          'period': 'monthly',
          'startDate': '2024-01-01T00:00:00.000Z',
          'endDate': '2024-01-31T00:00:00.000Z',
          'isActive': true,
          'walletId': 'wallet123',
          'createdAt': '2024-01-01T00:00:00.000Z',
          'updatedAt': '2024-01-01T00:00:00.000Z',
        };

        final budget = Budget.fromJson(json);

        expect(budget.id, equals('test-id'));
        expect(budget.name, equals('Test Budget'));
        expect(budget.category, equals('Food'));
        expect(budget.amount, equals(1000.0));
        expect(budget.spent, equals(300.0));
        expect(budget.period, equals('monthly'));
        expect(budget.isActive, isTrue);
        expect(budget.walletId, equals('wallet123'));
      });
    });
  });
}

