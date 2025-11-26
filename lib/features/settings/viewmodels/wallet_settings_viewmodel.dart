import 'package:flutter/material.dart';
import '../../../data/models/wallet_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/wallet_repository.dart';
import '../../../data/repositories/transaction_repository.dart';

class WalletSettingsViewModel extends ChangeNotifier {
  final WalletRepository _walletRepository = WalletRepository();
  final TransactionRepository _transactionRepository = TransactionRepository();

  List<Wallet> _wallets = [];
  bool _isLoading = true;
  String? _errorMessage;
  
  // Cache for wallet balances
  final Map<String, double> _walletBalances = {};
  double _cachedTotalBalance = 0.0;

  List<Wallet> get wallets => _wallets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get totalBalance => _cachedTotalBalance;

  Future<void> initialize() async {
    await loadWallets();
  }

  Future<void> loadWallets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _wallets = await _walletRepository.getAllWallets();
      await _calculateBalances();
    } catch (e) {
      _errorMessage = 'Error loading wallets: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<double> getWalletBalance(String walletId) async {
    // Always recalculate to ensure accuracy
    final List<Transaction> transactions = 
        await _transactionRepository.getTransactionsByWallet(walletId);
    
    // Filter out transactions without walletId
    final validTransactions = transactions.where(
      (t) => t.walletId == walletId || t.walletId == null || (t.walletId?.isEmpty ?? true)
    ).toList();
    
    final income = validTransactions
        .where((t) => t.type == 'credit')
        .fold(0.0, (sum, t) => sum + t.amountRWF);
    final expenses = validTransactions
        .where((t) => t.type == 'debit')
        .fold(0.0, (sum, t) => sum + t.amountRWF + (t.fee ?? 0.0));
    final balance = income - expenses;
    
    _walletBalances[walletId] = balance;
    return balance;
  }

  Future<void> _calculateBalances() async {
    _walletBalances.clear();
    double total = 0.0;
    
    for (final wallet in _wallets.where((w) => w.isActive)) {
      final balance = await getWalletBalance(wallet.id);
      total += balance;
    }
    
    _cachedTotalBalance = total;
  }

  Future<bool> toggleWalletStatus(Wallet wallet) async {
    try {
      final updatedWallet = wallet.copyWith(
        isActive: !wallet.isActive,
        updatedAt: DateTime.now(),
      );
      await _walletRepository.updateWallet(updatedWallet);
      await loadWallets();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update wallet: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteWallet(String walletId) async {
    try {
      await _walletRepository.deleteWallet(walletId);
      await loadWallets();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete wallet: $e';
      notifyListeners();
      return false;
    }
  }

  /// Update an existing wallet
  Future<bool> updateWallet(Wallet wallet) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _walletRepository.updateWallet(wallet);
      await loadWallets();
      return true;
    } catch (e) {
      _errorMessage = 'Error updating wallet: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

