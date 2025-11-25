import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';

/// Firestore repository for transaction data access
/// Data is scoped to the authenticated user via userId field: transactions/{transactionId}
class TransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get the current user ID
  String? get _userId => _auth.currentUser?.uid;

  /// Get the transactions collection reference (top-level collection)
  CollectionReference get _transactionsCollection {
    return _firestore.collection('transactions');
  }
  
  /// Ensure user is authenticated
  void _ensureAuthenticated() {
    if (_userId == null) {
      throw Exception('User must be authenticated to access transactions');
    }
  }

  /// Initialize (no-op for Firestore, but kept for compatibility)
  static Future<void> init() async {
    // Firestore doesn't need initialization
  }

  /// Get all transactions for the current user
  Future<List<Transaction>> getAllTransactions() async {
    _ensureAuthenticated();
    try {
      // Get all transactions for this user and sort in memory to avoid index requirement
      final snapshot = await _transactionsCollection
          .where('userId', isEqualTo: _userId)
          .get();
      final transactions = snapshot.docs
          .map((doc) {
            try {
              final data = doc.data() as Map<String, dynamic>;
              return Transaction.fromJson({
                'id': doc.id,
                ...data,
              });
            } catch (e) {return null;
            }
          })
          .whereType<Transaction>()
          .toList();
      
      // Sort by date descending in memory
      transactions.sort((a, b) => b.date.compareTo(a.date));
      
      return transactions;
    } catch (e) {
      return [];
    }
  }

  /// Get transactions for specific wallet
  Future<List<Transaction>> getTransactionsByWallet(String walletId) async {
    _ensureAuthenticated();
    try {
      // Get all transactions and filter by walletId in memory
      // This avoids needing a composite index for userId + walletId + date
      final allTransactions = await getAllTransactions();
      return allTransactions
          .where((t) => t.walletId == walletId)
          .toList();
    } catch (e) {return [];
    }
  }

  /// Get recent transactions (limit)
  Future<List<Transaction>> getRecentTransactions({int limit = 10}) async {
    _ensureAuthenticated();
    try {
      // Get all transactions and sort/limit in memory to avoid index requirement
      final allTransactions = await getAllTransactions();
      return allTransactions.take(limit).toList();
    } catch (e) {return [];
    }
  }

  /// Get transactions by date range
  Future<List<Transaction>> getTransactionsByDateRange(
      DateTime start, DateTime end) async {
    try {
      // Get all transactions and filter by date range in memory
      // (Firestore requires composite index for date range + orderBy)
      final allTransactions = await getAllTransactions();
      return allTransactions
          .where((t) => t.date.isAfter(start) && t.date.isBefore(end))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get transactions by category
  Future<List<Transaction>> getTransactionsByCategory(String category) async {
    _ensureAuthenticated();
    try {
      // Get all transactions and filter/sort in memory to avoid index requirement
      final allTransactions = await getAllTransactions();
      return allTransactions
          .where((t) => t.category == category)
          .toList();
    } catch (e) {return [];
    }
  }

  /// Get transactions by type (credit/debit)
  Future<List<Transaction>> getTransactionsByType(String type) async {
    _ensureAuthenticated();
    try {
      // Get all transactions and filter/sort in memory to avoid index requirement
      final allTransactions = await getAllTransactions();
      final filtered = allTransactions
          .where((t) => t.type == type)
          .toList();
      // Already sorted by date descending from getAllTransactions
      return filtered;
    } catch (e) {return [];
    }
  }

  /// Add a new transaction
  Future<void> addTransaction(Transaction transaction) async {
    _ensureAuthenticated();
    final transactionData = transaction.toJson();
    transactionData['userId'] = _userId; // Add userId to document
    await _transactionsCollection.doc(transaction.id).set(transactionData);
  }

  /// Add multiple transactions (for SMS import)
  Future<void> addTransactions(List<Transaction> transactions) async {
    _ensureAuthenticated();
    if (transactions.isEmpty) return;

    final batch = _firestore.batch();
    for (final transaction in transactions) {
      final docRef = _transactionsCollection.doc(transaction.id);
      final transactionData = transaction.toJson();
      transactionData['userId'] = _userId; // Add userId to document
      batch.set(docRef, transactionData);
    }
    await batch.commit();
  }

  /// Update transaction
  Future<void> updateTransaction(Transaction transaction) async {
    _ensureAuthenticated();
    final transactionData = transaction.toJson();
    transactionData['userId'] = _userId; // Ensure userId is set
    await _transactionsCollection.doc(transaction.id).update(transactionData);
  }

  /// Delete transaction
  Future<void> deleteTransaction(String id) async {
    await _transactionsCollection.doc(id).delete();
  }

  /// Clear all transactions (useful for re-importing)
  Future<void> clearAllTransactions() async {
    _ensureAuthenticated();
    final snapshot = await _transactionsCollection
        .where('userId', isEqualTo: _userId)
        .get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  /// Get total income
  Future<double> getTotalIncome(
      {String? walletId, DateTime? start, DateTime? end}) async {
    // Get all credit transactions and filter in memory for flexibility
    // (Firestore composite indexes would be needed for complex queries)
    List<Transaction> transactions = await getTransactionsByType('credit');

    if (walletId != null) {
      transactions = transactions
          .where((t) => t.walletId == walletId)
          .toList();
    }

    if (start != null && end != null) {
      transactions = transactions
          .where((t) => t.date.isAfter(start) && t.date.isBefore(end))
          .toList();
    }

    double total = 0.0;
    for (final transaction in transactions) {
      total += transaction.amountRWF;
    }
    return total;
  }

  /// Get total expenses
  Future<double> getTotalExpenses(
      {String? walletId, DateTime? start, DateTime? end}) async {
    // Get all debit transactions and filter in memory for flexibility
    // (Firestore composite indexes would be needed for complex queries)
    List<Transaction> transactions = await getTransactionsByType('debit');

    if (walletId != null) {
      transactions = transactions
          .where((t) => t.walletId == walletId)
          .toList();
    }

    if (start != null && end != null) {
      transactions = transactions
          .where((t) => t.date.isAfter(start) && t.date.isBefore(end))
          .toList();
    }

    double total = 0.0;
    for (final transaction in transactions) {
      total += transaction.amountRWF;
    }
    return total;
  }

  /// Get transactions grouped by date
  Future<Map<String, List<Transaction>>> getTransactionsGroupedByDate() async {
    final transactions = await getAllTransactions();
    final Map<String, List<Transaction>> grouped = {};

    for (final transaction in transactions) {
      final dateKey = _formatDateKey(transaction.date);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(transaction);
    }

    return grouped;
  }

  /// Get today's transactions
  Future<List<Transaction>> getTodayTransactions() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return getTransactionsByDateRange(startOfDay, endOfDay);
  }

  /// Get this month's transactions
  Future<List<Transaction>> getMonthTransactions() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return getTransactionsByDateRange(startOfMonth, endOfMonth);
  }

  /// Format date for grouping
  String _formatDateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final transactionDate = DateTime(date.year, date.month, date.day);

    if (transactionDate == today) {
      return 'Today';
    } else if (transactionDate == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    }
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  /// Check if any transactions exist
  Future<bool> hasTransactions() async {
    final snapshot = await _transactionsCollection.limit(1).get();
    return snapshot.docs.isNotEmpty;
  }

  /// Listen to transaction changes (real-time updates)
  Stream<List<Transaction>> watchTransactions() {
    _ensureAuthenticated();
    return _transactionsCollection
        .where('userId', isEqualTo: _userId)
        .snapshots()
        .map((snapshot) {
      final transactions = snapshot.docs
          .map((doc) {
            try {
              return Transaction.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              });
            } catch (e) {return null;
            }
          })
          .whereType<Transaction>()
          .toList();
      // Sort by date descending in memory
      transactions.sort((a, b) => b.date.compareTo(a.date));
      return transactions;
    });
  }

  /// Close (no-op for Firestore, but kept for compatibility)
  Future<void> close() async {
    // Firestore doesn't need closing
  }
}
