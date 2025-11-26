import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/transaction_model.dart';
import '../helpers/mock_data.dart';

void main() {
  group('Transaction Model', () {
    group('Constructor', () {
      test('should create transaction with required fields', () {
        final transaction = MockData.createTransaction();

        expect(transaction.id, isNotEmpty);
        expect(transaction.date, isA<DateTime>());
        expect(transaction.source, equals('test'));
        expect(transaction.rawMessage, equals('Test message'));
        expect(transaction.type, equals('credit'));
        expect(transaction.category, equals('Income'));
        expect(transaction.amount, equals(1000.0));
        expect(transaction.currency, equals('RWF'));
        expect(transaction.description, equals('Test transaction'));
      });

      test('should generate ID automatically if not provided', () {
        final transaction1 = MockData.createTransaction();
        final transaction2 = MockData.createTransaction();

        expect(transaction1.id, isNotEmpty);
        expect(transaction2.id, isNotEmpty);
        expect(transaction1.id, isNot(equals(transaction2.id)));
      });

      test('should use provided ID', () {
        final transaction = MockData.createTransaction(id: 'custom-id');

        expect(transaction.id, equals('custom-id'));
      });

      test('should handle optional fields', () {
        final transaction = MockData.createTransaction(
          fee: 100.0,
          walletId: 'wallet-123',
        );

        expect(transaction.fee, equals(100.0));
        expect(transaction.walletId, equals('wallet-123'));
      });
    });

    group('Computed Properties', () {
      test('isIncome should return true for credit transactions', () {
        final transaction = MockData.createTransaction(type: 'credit');

        expect(transaction.isIncome, isTrue);
        expect(transaction.isExpense, isFalse);
      });

      test('isExpense should return true for debit transactions', () {
        final transaction = MockData.createTransaction(type: 'debit');

        expect(transaction.isExpense, isTrue);
        expect(transaction.isIncome, isFalse);
      });
    });

    group('copyWith', () {
      test('should create a copy with updated fields', () {
        final original = MockData.createTransaction(
          amount: 1000.0,
          category: 'Food',
        );

        final copy = original.copyWith(
          amount: 2000.0,
          category: 'Transport',
        );

        expect(copy.amount, equals(2000.0));
        expect(copy.category, equals('Transport'));
        expect(copy.id, equals(original.id));
        expect(copy.source, equals(original.source));
      });

      test('should keep original values when not specified', () {
        final original = MockData.createTransaction(
          amount: 1000.0,
          category: 'Food',
          description: 'Original',
        );

        final copy = original.copyWith(amount: 2000.0);

        expect(copy.amount, equals(2000.0));
        expect(copy.category, equals('Food'));
        expect(copy.description, equals('Original'));
      });

      test('should handle updating all fields', () {
        final original = MockData.createTransaction();
        final newDate = DateTime(2024, 12, 31);

        final copy = original.copyWith(
          id: 'new-id',
          date: newDate,
          source: 'new-source',
          type: 'debit',
          amount: 5000.0,
          description: 'New description',
        );

        expect(copy.id, equals('new-id'));
        expect(copy.date, equals(newDate));
        expect(copy.source, equals('new-source'));
        expect(copy.type, equals('debit'));
        expect(copy.amount, equals(5000.0));
        expect(copy.description, equals('New description'));
      });
    });

    group('JSON Serialization', () {
      test('toJson should include all fields', () {
        final transaction = MockData.createTransaction(
          id: 'test-123',
          amount: 5000.0,
          category: 'Salary',
          fee: 100.0,
        );

        final json = transaction.toJson();

        expect(json['id'], equals('test-123'));
        expect(json['amount'], equals(5000.0));
        expect(json['category'], equals('Salary'));
        expect(json['type'], equals('credit'));
        expect(json['currency'], equals('RWF'));
        expect(json['fee'], equals(100.0));
        expect(json['date'], isA<String>());
      });

      test('fromJson should create transaction from JSON', () {
        final json = {
          'id': 'test-123',
          'date': '2024-01-15T00:00:00.000',
          'source': 'EQUITYBANK',
          'rawMessage': 'Transaction message',
          'type': 'debit',
          'category': 'Food',
          'amount': 2500.0,
          'currency': 'RWF',
          'amountRWF': 2500.0,
          'description': 'Lunch',
        };

        final transaction = Transaction.fromJson(json);

        expect(transaction.id, equals('test-123'));
        expect(transaction.amount, equals(2500.0));
        expect(transaction.category, equals('Food'));
        expect(transaction.type, equals('debit'));
        expect(transaction.source, equals('EQUITYBANK'));
      });

      test('should handle roundtrip serialization', () {
        final original = MockData.createTransaction(
          id: 'test-123',
          amount: 7500.0,
          category: 'Transport',
          type: 'debit',
          fee: 150.0,
        );

        final json = original.toJson();
        final decoded = Transaction.fromJson(json);

        expect(decoded.id, equals(original.id));
        expect(decoded.amount, equals(original.amount));
        expect(decoded.category, equals(original.category));
        expect(decoded.type, equals(original.type));
        expect(decoded.fee, equals(original.fee));
        expect(decoded.currency, equals(original.currency));
      });
    });

    group('Different Transaction Types', () {
      test('should handle income transaction', () {
        final transaction = MockData.createTransaction(
          type: 'credit',
          category: 'Salary',
          amount: 500000.0,
          description: 'Monthly salary',
        );

        expect(transaction.isIncome, isTrue);
        expect(transaction.type, equals('credit'));
      });

      test('should handle expense transaction', () {
        final transaction = MockData.createTransaction(
          type: 'debit',
          category: 'Food',
          amount: 5000.0,
          description: 'Groceries',
        );

        expect(transaction.isExpense, isTrue);
        expect(transaction.type, equals('debit'));
      });

      test('should handle transaction with fee', () {
        final transaction = MockData.createTransaction(
          amount: 10000.0,
          fee: 500.0,
        );

        expect(transaction.fee, equals(500.0));
      });

      test('should handle transaction without fee', () {
        final transaction = MockData.createTransaction();

        expect(transaction.fee, isNull);
      });
    });

    group('Currency Handling', () {
      test('should handle RWF currency', () {
        final transaction = MockData.createTransaction(
          amount: 1000.0,
          currency: 'RWF',
          amountRWF: 1000.0,
        );

        expect(transaction.currency, equals('RWF'));
        expect(transaction.amountRWF, equals(1000.0));
      });

      test('should handle USD currency with RWF conversion', () {
        final transaction = MockData.createTransaction(
          amount: 100.0,
          currency: 'USD',
          amountRWF: 144000.0,
        );

        expect(transaction.currency, equals('USD'));
        expect(transaction.amount, equals(100.0));
        expect(transaction.amountRWF, equals(144000.0));
      });
    });

    group('Wallet Association', () {
      test('should handle transaction with wallet', () {
        final transaction = MockData.createTransaction(
          walletId: 'wallet-123',
        );

        expect(transaction.walletId, equals('wallet-123'));
      });

      test('should handle transaction without wallet', () {
        final transaction = MockData.createTransaction();

        expect(transaction.walletId, isNull);
      });
    });

    group('Edge Cases', () {
      test('should handle zero amount', () {
        final transaction = MockData.createTransaction(amount: 0);

        expect(transaction.amount, equals(0.0));
      });

      test('should handle very large amounts', () {
        final transaction = MockData.createTransaction(
          amount: 999999999.99,
        );

        expect(transaction.amount, equals(999999999.99));
      });

      test('should handle empty description', () {
        final transaction = MockData.createTransaction(description: '');

        expect(transaction.description, isEmpty);
      });
    });
  });
}

