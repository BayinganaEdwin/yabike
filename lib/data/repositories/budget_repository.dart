import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/budget_model.dart';

/// Firestore repository for budget data access
/// Data is scoped to the authenticated user via userId field: budgets/{budgetId}
class BudgetRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get the current user ID
  String? get _userId => _auth.currentUser?.uid;

  /// Get the budgets collection reference (top-level collection)
  CollectionReference get _budgetsCollection {
    return _firestore.collection('budgets');
  }
  
  /// Ensure user is authenticated
  void _ensureAuthenticated() {
    if (_userId == null) {
      throw Exception('User must be authenticated to access budgets');
    }
  }

  /// Get all budgets for the current user
  Future<List<Budget>> getAllBudgets() async {
    _ensureAuthenticated();
    try {
      // Get all budgets and sort in memory to avoid index requirement
      final snapshot = await _budgetsCollection
          .where('userId', isEqualTo: _userId)
          .get();
      final budgets = snapshot.docs
          .map((doc) {
            try {
              final data = doc.data() as Map<String, dynamic>;
              return Budget.fromJson({
                'id': doc.id,
                ...data,
              });
            } catch (e) {
              return null;
            }
          })
          .whereType<Budget>()
          .toList();
      
      // Sort by createdAt descending in memory
      budgets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return budgets;
    } catch (e) {
      return [];
    }
  }

  /// Get active budgets only
  Future<List<Budget>> getActiveBudgets() async {
    _ensureAuthenticated();
    try {
      // Get all budgets and filter/sort in memory to avoid index requirement
      final allBudgets = await getAllBudgets();
      final activeBudgets = allBudgets
          .where((b) => b.isActive)
          .toList();
      return activeBudgets;
    } catch (e) {return [];
    }
  }

  /// Get budgets for a specific category
  Future<List<Budget>> getBudgetsByCategory(String category) async {
    try {
      // Get active budgets and filter by category in memory
      // (Firestore requires composite index for multiple where + orderBy)
      final activeBudgets = await getActiveBudgets();
      return activeBudgets
          .where((budget) => budget.category == category)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get budgets for a specific wallet
  Future<List<Budget>> getBudgetsByWallet(String walletId) async {
    try {
      // Get active budgets and filter by wallet in memory
      // (Firestore requires composite index for multiple where + orderBy)
      final activeBudgets = await getActiveBudgets();
      return activeBudgets
          .where((budget) => budget.walletId == walletId)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get budget by ID
  Future<Budget?> getBudgetById(String id) async {
    _ensureAuthenticated();
    try {
      final doc = await _budgetsCollection.doc(id).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        // Verify ownership
        if (data['userId'] == _userId) {
          return Budget.fromJson({
            'id': doc.id,
            ...data,
          });
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Add a new budget
  Future<void> addBudget(Budget budget) async {
    _ensureAuthenticated();
    final budgetData = budget.toJson();
    budgetData['userId'] = _userId; // Add userId to document
    await _budgetsCollection.doc(budget.id).set(budgetData);
  }

  /// Update an existing budget
  Future<void> updateBudget(Budget budget) async {
    _ensureAuthenticated();
    final updatedBudget = budget.copyWith(updatedAt: DateTime.now());
    final budgetData = updatedBudget.toJson();
    budgetData['userId'] = _userId; // Ensure userId is set
    await _budgetsCollection.doc(updatedBudget.id).update(budgetData);
  }

  /// Update budget spent amount
  Future<void> updateBudgetSpent(String budgetId, double spent) async {
    final budget = await getBudgetById(budgetId);
    if (budget != null) {
      final updatedBudget = budget.copyWith(
        spent: spent,
        updatedAt: DateTime.now(),
      );
      await updateBudget(updatedBudget);
    }
  }

  /// Delete a budget
  Future<void> deleteBudget(String id) async {
    _ensureAuthenticated();
    await _budgetsCollection.doc(id).delete();
  }

  /// Archive a budget (soft delete)
  Future<void> archiveBudget(String id) async {
    final budget = await getBudgetById(id);
    if (budget != null) {
      final archivedBudget = budget.copyWith(
        isActive: false,
        updatedAt: DateTime.now(),
      );
      await updateBudget(archivedBudget);
    }
  }

  /// Get total budget amount across all active budgets
  Future<double> getTotalBudgetAmount() async {
    final activeBudgets = await getActiveBudgets();
    double total = 0.0;
    for (final budget in activeBudgets) {
      total += budget.amount;
    }
    return total;
  }

  /// Get total spent across all active budgets
  Future<double> getTotalSpent() async {
    final activeBudgets = await getActiveBudgets();
    double total = 0.0;
    for (final budget in activeBudgets) {
      total += budget.spent;
    }
    return total;
  }

  /// Clear all budgets (for testing/debug)
  Future<void> clearAllBudgets() async {
    final snapshot = await _budgetsCollection.get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
