import 'package:yabike/data/models/transaction_model.dart';
import 'package:yabike/data/models/wallet_model.dart';
import 'package:yabike/data/models/budget_model.dart';

/// Mock data factory for testing
class MockData {
  MockData._();

  /// Create a mock transaction
  static Transaction createTransaction({
    String? id,
    DateTime? date,
    String source = 'test',
    String rawMessage = 'Test message',
    String type = 'credit',
    String category = 'Income',
    double amount = 1000.0,
    String currency = 'RWF',
    double? amountRWF,
    double? fee,
    String description = 'Test transaction',
    String? walletId,
  }) {
    return Transaction(
      id: id,
      date: date ?? DateTime(2024, 1, 15),
      source: source,
      rawMessage: rawMessage,
      type: type,
      category: category,
      amount: amount,
      currency: currency,
      amountRWF: amountRWF ?? amount,
      fee: fee,
      description: description,
      walletId: walletId,
    );
  }

  /// Create a mock wallet
  static Wallet createWallet({
    String? id,
    String name = 'Test Wallet',
    String type = 'momo',
    String? provider,
    double balance = 50000.0,
    String currency = 'RWF',
    bool isActive = true,
  }) {
    return Wallet(
      id: id,
      name: name,
      type: type,
      provider: provider,
      balance: balance,
      currency: currency,
      isActive: isActive,
    );
  }

  /// Create a mock budget
  static Budget createBudget({
    String? id,
    String name = 'Test Budget',
    String category = 'Food',
    double amount = 100000.0,
    double spent = 0.0,
    String period = 'monthly',
    DateTime? startDate,
    DateTime? endDate,
    bool isActive = true,
  }) {
    final start = startDate ?? DateTime(2024, 1, 1);
    final end = endDate ?? DateTime(2024, 1, 31);
    
    return Budget(
      id: id,
      name: name,
      category: category,
      amount: amount,
      spent: spent,
      period: period,
      startDate: start,
      endDate: end,
      isActive: isActive,
    );
  }
}

