import 'package:yabike/data/models/transaction_model.dart';

/// Mock transaction repository for testing
class MockTransactionRepository {
  final List<Transaction> _transactions = [];

  Future<List<Transaction>> getAllTransactions() async {
    return List.from(_transactions);
  }

  Future<List<Transaction>> getRecentTransactions({int limit = 10}) async {
    final sorted = List<Transaction>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList();
  }

  Future<List<Transaction>> getTransactionsByWallet(String walletId) async {
    return _transactions.where((t) => t.walletId == walletId).toList();
  }

  Future<Transaction?> getTransactionById(String id) async {
    try {
      return _transactions.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<bool> addTransaction(Transaction transaction) async {
    _transactions.add(transaction);
    return true;
  }

  Future<bool> addTransactions(List<Transaction> transactions) async {
    _transactions.addAll(transactions);
    return true;
  }

  Future<bool> updateTransaction(Transaction transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      return true;
    }
    return false;
  }

  Future<bool> deleteTransaction(String id) async {
    final index = _transactions.indexWhere((t) => t.id == id);
    if (index != -1) {
      _transactions.removeAt(index);
      return true;
    }
    return false;
  }

  Future<double> getTotalIncome({String? walletId}) async {
    var transactions = _transactions;
    if (walletId != null) {
      transactions = transactions.where((t) => t.walletId == walletId).toList();
    }
    return transactions
        .where((t) => t.type == 'credit')
        .fold<double>(0.0, (sum, t) => sum + t.amountRWF);
  }

  Future<double> getTotalExpenses({String? walletId}) async {
    var transactions = _transactions;
    if (walletId != null) {
      transactions = transactions.where((t) => t.walletId == walletId).toList();
    }
    return transactions
        .where((t) => t.type == 'debit')
        .fold<double>(0.0, (sum, t) => sum + t.amountRWF);
  }

  void clear() {
    _transactions.clear();
  }
}

