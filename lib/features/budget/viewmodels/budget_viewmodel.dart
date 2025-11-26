import 'package:flutter/material.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/budget_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../data/services/notification_service.dart';

class BudgetViewModel extends ChangeNotifier {
  final BudgetRepository _budgetRepository = BudgetRepository();
  final TransactionRepository _transactionRepository = TransactionRepository();

  bool _isLoading = false;
  List<Budget> _budgets = [];
  Budget? _editingBudget; // Budget being edited

  bool get isLoading => _isLoading;
  List<Budget> get budgets => _budgets;
  Budget? get editingBudget => _editingBudget;
  bool get isEditMode => _editingBudget != null;
  
  bool get hasBudgets => _budgets.isNotEmpty;
  
  // Cache for computed values
  double _cachedTotalBudgetAmount = 0.0;
  double _cachedTotalSpent = 0.0;
  
  double get totalBudgetAmount => _cachedTotalBudgetAmount;
  double get totalSpent => _cachedTotalSpent;
  double get totalRemaining => _cachedTotalBudgetAmount - _cachedTotalSpent;
  double get overallPercentage => _cachedTotalBudgetAmount > 0 
      ? (_cachedTotalSpent / _cachedTotalBudgetAmount * 100).clamp(0, 100) 
      : 0;

  /// Initialize and load budgets
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadBudgets();
      await _updateBudgetSpending();
    } catch (e) {
      // Error during initialization - continue silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load all budgets from repository
  Future<void> _loadBudgets() async {
    _budgets = await _budgetRepository.getActiveBudgets();
    _cachedTotalBudgetAmount = await _budgetRepository.getTotalBudgetAmount();
    _cachedTotalSpent = await _budgetRepository.getTotalSpent();
  }

  /// Update budget spending based on transactions
  Future<void> _updateBudgetSpending() async {
    final List<Transaction> allTransactions = await _transactionRepository.getAllTransactions();
    
    for (final budget in _budgets) {
      // Get transactions within budget period
      final List<Transaction> transactions = allTransactions
          .where((t) => 
              t.type == 'debit' && // Only expenses
              t.category == budget.category &&
              t.date.isAfter(budget.startDate) &&
              t.date.isBefore(budget.endDate))
          .toList();

      // Calculate total spent
      final spent = transactions.fold(0.0, (sum, t) => sum + t.amountRWF);

      // Update if different
      if (spent != budget.spent) {
        await _budgetRepository.updateBudgetSpent(budget.id, spent);
        
        // Check budget alerts
        await NotificationService().checkBudgetAlert(budget, spent);
      }
    }

    // Reload budgets after update
    await _loadBudgets();
  }

  /// Refresh budgets
  Future<void> refresh() async {
    await initialize();
  }

  /// Add a new budget
  Future<void> addBudget(Budget budget) async {
    await _budgetRepository.addBudget(budget);
    // Reload budgets immediately to show the new budget
    await _loadBudgets();
    notifyListeners();
  }

  /// Update an existing budget
  Future<void> updateBudget(Budget budget) async {
    await _budgetRepository.updateBudget(budget);
    await refresh();
  }

  /// Delete a budget
  Future<void> deleteBudget(String id) async {
    await _budgetRepository.deleteBudget(id);
    await refresh();
  }

  /// Archive a budget
  Future<void> archiveBudget(String id) async {
    await _budgetRepository.archiveBudget(id);
    await refresh();
  }

  /// Get budget by ID
  Budget? getBudgetById(String id) {
    try {
      return _budgets.firstWhere((b) => b.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get budgets by status
  List<Budget> getBudgetsByStatus(String status) {
    return _budgets.where((b) => b.status == status).toList();
  }

  /// Get exceeded budgets
  List<Budget> getExceededBudgets() {
    return _budgets.where((b) => b.isExceeded).toList();
  }

  /// Get near limit budgets (>80%)
  List<Budget> getNearLimitBudgets() {
    return _budgets.where((b) => b.percentageUsed >= 80 && !b.isExceeded).toList();
  }

  /// Set budget for editing
  void setEditingBudget(Budget budget) {
    _editingBudget = budget;
    notifyListeners();
  }

  /// Clear editing budget
  void clearEditingBudget() {
    _editingBudget = null;
    notifyListeners();
  }
}
