import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/budget_model.dart';
import '../helpers/mock_data.dart';

void main() {
  group('Budget Model Extended', () {
    group('copyWith', () {
      test('should create copy with updated fields', () {
        final original = MockData.createBudget(
          name: 'Food Budget',
          amount: 100000.0,
          spent: 50000.0,
        );

        final copy = original.copyWith(
          name: 'Updated Budget',
          spent: 75000.0,
        );

        expect(copy.name, equals('Updated Budget'));
        expect(copy.spent, equals(75000.0));
        expect(copy.amount, equals(100000.0));
        expect(copy.id, equals(original.id));
      });

      test('should keep original values when not specified', () {
        final original = MockData.createBudget(
          name: 'Transport',
          category: 'Transport',
          amount: 50000.0,
        );

        final copy = original.copyWith(spent: 25000.0);

        expect(copy.spent, equals(25000.0));
        expect(copy.name, equals('Transport'));
        expect(copy.category, equals('Transport'));
        expect(copy.amount, equals(50000.0));
      });
    });

    group('Budget Periods', () {
      test('should handle daily budget', () {
        final budget = MockData.createBudget(period: 'daily');

        expect(budget.period, equals('daily'));
      });

      test('should handle weekly budget', () {
        final budget = MockData.createBudget(period: 'weekly');

        expect(budget.period, equals('weekly'));
      });

      test('should handle monthly budget', () {
        final budget = MockData.createBudget(period: 'monthly');

        expect(budget.period, equals('monthly'));
      });

      test('should handle yearly budget', () {
        final budget = MockData.createBudget(period: 'yearly');

        expect(budget.period, equals('yearly'));
      });
    });

    group('Date Ranges', () {
      test('should have valid date range', () {
        final budget = MockData.createBudget(
          startDate: DateTime(2024, 1, 1),
          endDate: DateTime(2024, 1, 31),
        );

        expect(budget.startDate.isBefore(budget.endDate), isTrue);
      });

      test('should handle same day budget', () {
        final date = DateTime(2024, 1, 15);
        final budget = MockData.createBudget(
          startDate: date,
          endDate: date,
        );

        expect(budget.startDate, equals(budget.endDate));
      });
    });

    group('Active Status', () {
      test('should be active by default', () {
        final budget = MockData.createBudget();

        expect(budget.isActive, isTrue);
      });

      test('should allow inactive budget', () {
        final budget = MockData.createBudget(isActive: false);

        expect(budget.isActive, isFalse);
      });
    });

    group('Wallet Association', () {
      test('should handle budget with wallet', () {
        final budget = Budget(
          name: 'Wallet Budget',
          category: 'Food',
          amount: 100000.0,
          period: 'monthly',
          startDate: DateTime(2024, 1, 1),
          endDate: DateTime(2024, 1, 31),
          walletId: 'wallet-123',
        );

        expect(budget.walletId, equals('wallet-123'));
      });

      test('should handle budget without wallet', () {
        final budget = MockData.createBudget();

        expect(budget.walletId, isNull);
      });
    });

    group('Categories', () {
      test('should handle different categories', () {
        final categories = ['Food', 'Transport', 'Entertainment', 'Shopping', 'Bills'];

        for (final category in categories) {
          final budget = MockData.createBudget(category: category);
          expect(budget.category, equals(category));
        }
      });
    });

    group('Amount Handling', () {
      test('should handle zero amount', () {
        final budget = MockData.createBudget(amount: 0.0);

        expect(budget.amount, equals(0.0));
        expect(budget.percentageUsed, equals(0.0));
      });

      test('should handle large amounts', () {
        final budget = MockData.createBudget(amount: 10000000.0);

        expect(budget.amount, equals(10000000.0));
      });

      test('should handle decimal amounts', () {
        final budget = MockData.createBudget(amount: 99999.99);

        expect(budget.amount, equals(99999.99));
      });
    });

    group('Spent Handling', () {
      test('should handle zero spent', () {
        final budget = MockData.createBudget(spent: 0.0);

        expect(budget.spent, equals(0.0));
        expect(budget.remaining, equals(budget.amount));
      });

      test('should handle partial spending', () {
        final budget = MockData.createBudget(
          amount: 100000.0,
          spent: 50000.0,
        );

        expect(budget.spent, equals(50000.0));
        expect(budget.remaining, equals(50000.0));
      });

      test('should handle full spending', () {
        final budget = MockData.createBudget(
          amount: 100000.0,
          spent: 100000.0,
        );

        expect(budget.spent, equals(100000.0));
        expect(budget.remaining, equals(0.0));
        expect(budget.isExceeded, isFalse);
      });

      test('should handle overspending', () {
        final budget = MockData.createBudget(
          amount: 100000.0,
          spent: 120000.0,
        );

        expect(budget.spent, equals(120000.0));
        expect(budget.remaining, equals(-20000.0));
        expect(budget.isExceeded, isTrue);
      });
    });

    group('JSON with all fields', () {
      test('should serialize complete budget', () {
        final budget = Budget(
          id: 'budget-123',
          name: 'Monthly Food',
          category: 'Food',
          amount: 100000.0,
          spent: 45000.0,
          period: 'monthly',
          startDate: DateTime(2024, 1, 1),
          endDate: DateTime(2024, 1, 31),
          isActive: true,
          walletId: 'wallet-456',
        );

        final json = budget.toJson();

        expect(json['id'], equals('budget-123'));
        expect(json['name'], equals('Monthly Food'));
        expect(json['category'], equals('Food'));
        expect(json['amount'], equals(100000.0));
        expect(json['spent'], equals(45000.0));
        expect(json['period'], equals('monthly'));
        expect(json['isActive'], isTrue);
        expect(json['walletId'], equals('wallet-456'));
      });

      test('should deserialize complete budget', () {
        final json = {
          'id': 'budget-789',
          'name': 'Weekly Shopping',
          'category': 'Shopping',
          'amount': 50000.0,
          'spent': 30000.0,
          'period': 'weekly',
          'startDate': '2024-01-08T00:00:00.000',
          'endDate': '2024-01-14T00:00:00.000',
          'isActive': true,
          'walletId': 'wallet-999',
          'createdAt': '2024-01-01T00:00:00.000',
          'updatedAt': '2024-01-10T00:00:00.000',
        };

        final budget = Budget.fromJson(json);

        expect(budget.id, equals('budget-789'));
        expect(budget.name, equals('Weekly Shopping'));
        expect(budget.amount, equals(50000.0));
        expect(budget.spent, equals(30000.0));
        expect(budget.period, equals('weekly'));
        expect(budget.walletId, equals('wallet-999'));
      });
    });
  });
}

