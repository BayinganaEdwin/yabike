import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/transaction_model.dart';
import '../mocks/mock_transaction_repository.dart';

void main() {
  group('Transaction Model Integration Tests', () {
    late MockTransactionRepository repository;

    setUp(() {
      repository = MockTransactionRepository();
    });

    tearDown(() {
      repository.clear();
    });

    test('should add and retrieve transaction', () async {
      final transaction = Transaction(
        id: 'tx-1',
        date: DateTime.now(),
        source: 'EQUITYBANK',
        rawMessage: 'Test transaction',
        type: 'credit',
        category: 'Income',
        amount: 5000.0,
        currency: 'RWF',
        amountRWF: 5000.0,
        description: 'Salary payment',
        walletId: 'wallet-1',
      );

      await repository.addTransaction(transaction);
      final retrieved = await repository.getTransactionById('tx-1');

      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals('tx-1'));
      expect(retrieved.amount, equals(5000.0));
      expect(retrieved.type, equals('credit'));
    });

    test('should get recent transactions sorted by date', () async {
      final transactions = [
        Transaction(
          id: 'tx-1',
          date: DateTime(2024, 1, 1),
          source: 'EQUITYBANK',
          rawMessage: 'Transaction 1',
          type: 'credit',
          category: 'Income',
          amount: 1000.0,
          currency: 'RWF',
          amountRWF: 1000.0,
          description: 'Old transaction',
          walletId: 'wallet-1',
        ),
        Transaction(
          id: 'tx-2',
          date: DateTime(2024, 1, 15),
          source: 'EQUITYBANK',
          rawMessage: 'Transaction 2',
          type: 'debit',
          category: 'Food',
          amount: 500.0,
          currency: 'RWF',
          amountRWF: 500.0,
          description: 'Recent transaction',
          walletId: 'wallet-1',
        ),
      ];

      await repository.addTransactions(transactions);
      final recent = await repository.getRecentTransactions(limit: 10);

      expect(recent.length, equals(2));
      expect(recent.first.id, equals('tx-2')); // Most recent first
      expect(recent.last.id, equals('tx-1'));
    });

    test('should calculate total income correctly', () async {
      final transactions = [
        Transaction(
          id: 'tx-1',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Income 1',
          type: 'credit',
          category: 'Salary',
          amount: 10000.0,
          currency: 'RWF',
          amountRWF: 10000.0,
          description: 'Salary',
          walletId: 'wallet-1',
        ),
        Transaction(
          id: 'tx-2',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Income 2',
          type: 'credit',
          category: 'Bonus',
          amount: 5000.0,
          currency: 'RWF',
          amountRWF: 5000.0,
          description: 'Bonus',
          walletId: 'wallet-1',
        ),
        Transaction(
          id: 'tx-3',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Expense',
          type: 'debit',
          category: 'Food',
          amount: 2000.0,
          currency: 'RWF',
          amountRWF: 2000.0,
          description: 'Food',
          walletId: 'wallet-1',
        ),
      ];

      await repository.addTransactions(transactions);
      final totalIncome = await repository.getTotalIncome();

      expect(totalIncome, equals(15000.0));
    });

    test('should calculate total expenses correctly', () async {
      final transactions = [
        Transaction(
          id: 'tx-1',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Expense 1',
          type: 'debit',
          category: 'Food',
          amount: 3000.0,
          currency: 'RWF',
          amountRWF: 3000.0,
          description: 'Food',
          walletId: 'wallet-1',
        ),
        Transaction(
          id: 'tx-2',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Expense 2',
          type: 'debit',
          category: 'Transport',
          amount: 2000.0,
          currency: 'RWF',
          amountRWF: 2000.0,
          description: 'Transport',
          walletId: 'wallet-1',
        ),
      ];

      await repository.addTransactions(transactions);
      final totalExpenses = await repository.getTotalExpenses();

      expect(totalExpenses, equals(5000.0));
    });

    test('should filter transactions by wallet', () async {
      final transactions = [
        Transaction(
          id: 'tx-1',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Wallet 1 transaction',
          type: 'credit',
          category: 'Income',
          amount: 1000.0,
          currency: 'RWF',
          amountRWF: 1000.0,
          description: 'Income',
          walletId: 'wallet-1',
        ),
        Transaction(
          id: 'tx-2',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Wallet 2 transaction',
          type: 'credit',
          category: 'Income',
          amount: 2000.0,
          currency: 'RWF',
          amountRWF: 2000.0,
          description: 'Income',
          walletId: 'wallet-2',
        ),
      ];

      await repository.addTransactions(transactions);
      final wallet1Transactions = await repository.getTransactionsByWallet('wallet-1');

      expect(wallet1Transactions.length, equals(1));
      expect(wallet1Transactions.first.id, equals('tx-1'));
    });

    test('should update transaction', () async {
      final transaction = Transaction(
        id: 'tx-1',
        date: DateTime.now(),
        source: 'EQUITYBANK',
        rawMessage: 'Original',
        type: 'credit',
        category: 'Income',
        amount: 1000.0,
        currency: 'RWF',
        amountRWF: 1000.0,
        description: 'Original description',
        walletId: 'wallet-1',
      );

      await repository.addTransaction(transaction);

      final updated = transaction.copyWith(
        description: 'Updated description',
        category: 'Salary',
      );
      await repository.updateTransaction(updated);

      final retrieved = await repository.getTransactionById('tx-1');

      expect(retrieved!.description, equals('Updated description'));
      expect(retrieved.category, equals('Salary'));
    });

    test('should delete transaction', () async {
      final transaction = Transaction(
        id: 'tx-1',
        date: DateTime.now(),
        source: 'EQUITYBANK',
        rawMessage: 'Test',
        type: 'credit',
        category: 'Income',
        amount: 1000.0,
        currency: 'RWF',
        amountRWF: 1000.0,
        description: 'Test',
        walletId: 'wallet-1',
      );

      await repository.addTransaction(transaction);
      final success = await repository.deleteTransaction('tx-1');
      final retrieved = await repository.getTransactionById('tx-1');

      expect(success, isTrue);
      expect(retrieved, isNull);
    });

    test('should handle USD to RWF conversion', () {
      final transaction = Transaction(
        id: 'tx-1',
        date: DateTime.now(),
        source: 'EQUITYBANK',
        rawMessage: 'USD transaction',
        type: 'credit',
        category: 'Income',
        amount: 100.0,
        currency: 'USD',
        amountRWF: 144000.0, // 100 * 1440
        description: 'USD payment',
        walletId: 'wallet-1',
      );

      expect(transaction.currency, equals('USD'));
      expect(transaction.amount, equals(100.0));
      expect(transaction.amountRWF, equals(144000.0));
    });

    test('should handle transaction with fees', () {
      final transaction = Transaction(
        id: 'tx-1',
        date: DateTime.now(),
        source: 'M-MONEY',
        rawMessage: 'Transfer with fee',
        type: 'debit',
        category: 'Transfer',
        amount: 5000.0,
        currency: 'RWF',
        amountRWF: 5000.0,
        description: 'Money transfer',
        walletId: 'wallet-1',
        fee: 200.0,
      );

      expect(transaction.fee, equals(200.0));
    });

    test('should calculate income for specific wallet', () async {
      final transactions = [
        Transaction(
          id: 'tx-1',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Income wallet 1',
          type: 'credit',
          category: 'Income',
          amount: 10000.0,
          currency: 'RWF',
          amountRWF: 10000.0,
          description: 'Income',
          walletId: 'wallet-1',
        ),
        Transaction(
          id: 'tx-2',
          date: DateTime.now(),
          source: 'EQUITYBANK',
          rawMessage: 'Income wallet 2',
          type: 'credit',
          category: 'Income',
          amount: 5000.0,
          currency: 'RWF',
          amountRWF: 5000.0,
          description: 'Income',
          walletId: 'wallet-2',
        ),
      ];

      await repository.addTransactions(transactions);
      final wallet1Income = await repository.getTotalIncome(walletId: 'wallet-1');

      expect(wallet1Income, equals(10000.0));
    });

    test('should handle empty repository', () async {
      final transactions = await repository.getAllTransactions();
      final totalIncome = await repository.getTotalIncome();
      final totalExpenses = await repository.getTotalExpenses();

      expect(transactions, isEmpty);
      expect(totalIncome, equals(0.0));
      expect(totalExpenses, equals(0.0));
    });
  });
}

