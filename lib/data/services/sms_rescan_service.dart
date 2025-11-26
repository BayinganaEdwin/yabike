import 'package:sms_advanced/sms_advanced.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/wallet_repository.dart';
import 'sms_parser_service.dart';
import 'notification_service.dart';

/// Service for rescanning SMS messages and importing new transactions
class SmsRescanService {
  final TransactionRepository _transactionRepository = TransactionRepository();
  final WalletRepository _walletRepository = WalletRepository();
  
  static const String _lastScanKey = 'last_sms_scan_timestamp';
  static const String _lastScanCountKey = 'last_sms_scan_count';

  /// Rescan SMS messages and import new transactions
  /// Returns the number of new transactions imported
  /// 
  /// [forceFullScan] - If true, scans all messages. If false (default), only scans new messages since last scan.
  /// [requestPermission] - If true, will request permission if not granted. Default is false (silent check).
  Future<int> rescanAndImportNewTransactions({
    bool forceFullScan = false,
    bool requestPermission = false,
  }) async {
    try {
      // Check if we have permission
      var status = await Permission.sms.status;
      
      // Request permission if not granted and requestPermission is true
      if (!status.isGranted && requestPermission) {
        status = await Permission.sms.request();
      }
      
      if (!status.isGranted) {
        return 0;
      }

      // Get last scan timestamp
      final prefs = await SharedPreferences.getInstance();
      final lastScanTimestamp = prefs.getInt(_lastScanKey);
      
      DateTime? scanFromDate;
      if (!forceFullScan && lastScanTimestamp != null) {
        scanFromDate = DateTime.fromMillisecondsSinceEpoch(lastScanTimestamp);
      }

      // Get existing transaction IDs to avoid duplicates
      final List<Transaction> existingTransactions = await _transactionRepository.getAllTransactions();
      final existingIds = existingTransactions.map((t) => t.id).toSet();

      // Query SMS messages from known senders
      final query = SmsQuery();
      final List<SmsMessage> allMessages = [];

      // Get messages from Equity Bank (only after last scan date if incremental)
      try {
        final equityMessages = await query.querySms(
          address: 'EQUITYBANK',
          start: scanFromDate?.millisecondsSinceEpoch,
        );
        allMessages.addAll(equityMessages);
      } catch (e) {
        // Error querying SMS - continue with other sources
      }

      // Get messages from MTN MoMo (only after last scan date if incremental)
      try {
        final momoMessages = await query.querySms(
          address: 'M-Money',
          start: scanFromDate?.millisecondsSinceEpoch,
        );
        allMessages.addAll(momoMessages);
      } catch (e) {
        // Error querying SMS - continue with other sources
      }
      
      // If no new messages, return early
      if (allMessages.isEmpty) {
        return 0;
      }

      // Parse messages and collect new transactions
      final List<Transaction> newTransactions = [];

      for (final message in allMessages) {
        try {
          final address = message.address ?? '';
          final body = message.body ?? '';
          final date = message.date ?? DateTime.now();

          // Skip empty messages
          if (body.trim().isEmpty) {
            continue;
          }

          // Parse the SMS
          final transaction = SmsParserService.parseSms(body, address, date);

          if (transaction != null) {
            // Check if this is a new transaction
            if (!existingIds.contains(transaction.id)) {
              try {
                // Get or create wallet for this transaction
                final walletId = await _getWalletForTransaction(transaction);
                if (walletId != null) {
                  final updatedTransaction = transaction.copyWith(
                    walletId: walletId,
                  );
                  newTransactions.add(updatedTransaction);
                } else {
                  // If no wallet found, still add the transaction
                  newTransactions.add(transaction);
                }
              } catch (e) {
                // Wallet creation/retrieval failed - still add transaction even if wallet creation failed
                newTransactions.add(transaction);
              }
            }
            // Note: Duplicates are automatically skipped by checking existing transaction IDs
          }
          // Note: Failed parsing is handled silently - message is skipped
        } catch (e) {
          // Unexpected error during parsing - skip this message
        }
      }

      // Save new transactions to database
      if (newTransactions.isNotEmpty) {
        await _transactionRepository.addTransactions(newTransactions);
        
        // Update wallet balances based on new transactions
        await _updateWalletBalancesFromTransactions(newTransactions);
      }
      
      // Update last scan timestamp
      await prefs.setInt(_lastScanKey, DateTime.now().millisecondsSinceEpoch);
      await prefs.setInt(_lastScanCountKey, allMessages.length);
      
      // Notify user about new transactions
      if (newTransactions.isNotEmpty) {
        await NotificationService().notifyNewTransactions(newTransactions.length);
      }

      return newTransactions.length;
    } catch (e) {
      // Error during rescan - return 0
      return 0;
    }
  }

  /// Reset the last scan timestamp to force a full rescan on next import
  /// Useful for troubleshooting or when user wants to re-import all transactions
  Future<void> resetLastScanTimestamp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_lastScanKey);
      await prefs.remove(_lastScanCountKey);
    } catch (e) {
      // Error resetting scan timestamp - continue silently
    }
  }

  /// Get the last scan timestamp
  Future<DateTime?> getLastScanTimestamp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestamp = prefs.getInt(_lastScanKey);
      if (timestamp != null) {
        return DateTime.fromMillisecondsSinceEpoch(timestamp);
      }
      return null;
    } catch (e) {return null;
    }
  }

  /// Get or create the appropriate wallet for a transaction based on its source
  Future<String?> _getWalletForTransaction(Transaction transaction) async {
    final wallets = await _walletRepository.getActiveWallets();
    
    if (transaction.source == 'EQUITYBANK') {
      // Find or create Equity Bank wallet
      try {
        final existingWallet = wallets.firstWhere(
          (w) => w.provider == 'EquityBank' || w.name.toLowerCase().contains('equity'),
          orElse: () => throw StateError('Not found'),
        );
        return existingWallet.id;
      } catch (e) {
        // Wallet doesn't exist, create it
        final newWallet = Wallet(
          name: 'Equity Bank',
          type: 'bank',
          provider: 'EquityBank',
          currency: transaction.currency,
          balance: 0.0,
        );
        await _walletRepository.addWallet(newWallet);
        return newWallet.id;
      }
    } else if (transaction.source == 'M-MONEY') {
      // Find or create MTN MoMo wallet
      try {
        final existingWallet = wallets.firstWhere(
          (w) => w.provider == 'MTN' || 
                 w.name.toLowerCase().contains('mtn') || 
                 w.name.toLowerCase().contains('momo'),
          orElse: () => throw StateError('Not found'),
        );
        return existingWallet.id;
      } catch (e) {
        // Wallet doesn't exist, create it
        try {
          final newWallet = Wallet(
            name: 'MTN MoMo',
            type: 'momo',
            provider: 'MTN',
            currency: transaction.currency,
            balance: 0.0,
          );
          await _walletRepository.addWallet(newWallet);
          return newWallet.id;
        } catch (walletError) {// Return null - transaction will still be added without wallet
          return null;
        }
      }
    }
    
    // For unknown sources, create a generic wallet
    // Check if a wallet with this source/provider already exists
    try {
      final existingWallet = wallets.firstWhere(
        (w) => w.provider == transaction.source || w.name == transaction.source,
        orElse: () => throw StateError('Not found'),
      );
      return existingWallet.id;
    } catch (e) {
      // Create a new wallet for this unknown source
      try {
        final newWallet = Wallet(
          name: transaction.source,
          type: 'cash',
          provider: transaction.source,
          currency: transaction.currency,
          balance: 0.0,
        );
        await _walletRepository.addWallet(newWallet);
        return newWallet.id;
      } catch (walletError) {// Return null - transaction will still be added without wallet
        return null;
      }
    }
  }

  /// Update wallet balances based on transactions
  /// For MTN MoMo, uses balance from SMS message if available, otherwise calculates from transactions
  Future<void> _updateWalletBalancesFromTransactions(List<Transaction> transactions) async {
    try {
      // Group transactions by wallet ID
      final Map<String, List<Transaction>> transactionsByWallet = {};
      for (final transaction in transactions) {
        if (transaction.walletId != null && transaction.walletId!.isNotEmpty) {
          if (!transactionsByWallet.containsKey(transaction.walletId)) {
            transactionsByWallet[transaction.walletId!] = [];
          }
          transactionsByWallet[transaction.walletId!]!.add(transaction);
        }
      }

      // Update each wallet's balance
      for (final entry in transactionsByWallet.entries) {
        final walletId = entry.key;
        final walletTransactions = entry.value;

        try {
          final wallet = await _walletRepository.getWalletById(walletId);
          if (wallet != null) {
            double newBalance;
            
            // For MTN MoMo, prioritize balance from SMS message if available
            if (wallet.provider == 'MTN' || wallet.type == 'momo') {
              // Find the most recent transaction with a balance
              Transaction? latestTransactionWithBalance;
              for (final transaction in walletTransactions) {
                if (transaction.balanceRWF != null && transaction.balanceRWF! > 0) {
                  if (latestTransactionWithBalance == null || 
                      transaction.date.isAfter(latestTransactionWithBalance.date)) {
                    latestTransactionWithBalance = transaction;
                  }
                }
              }
              
              if (latestTransactionWithBalance != null && latestTransactionWithBalance.balanceRWF != null) {
                // Use the balance from the SMS message (most accurate)
                newBalance = latestTransactionWithBalance.balanceRWF!;
              } else {
                // Calculate from transactions if no balance in SMS
                double netChange = 0.0;
                for (final transaction in walletTransactions) {
                  if (transaction.type == 'credit') {
                    // Income: money received, refunds, adjustments
                    netChange += transaction.amountRWF;
                  } else if (transaction.type == 'debit') {
                    // Expenses: money sent, payments, withdrawals
                    netChange -= transaction.amountRWF;
                    // Also subtract fees if present
                    if (transaction.fee != null && transaction.fee! > 0) {
                      netChange -= transaction.fee!;
                    }
                  }
                }
                newBalance = wallet.balance + netChange;
              }
            } else {
              // For other wallets (Equity Bank, etc.), calculate from transactions
              double netChange = 0.0;
              for (final transaction in walletTransactions) {
                if (transaction.type == 'credit') {
                  netChange += transaction.amountRWF;
                } else if (transaction.type == 'debit') {
                  netChange -= transaction.amountRWF;
                  // Also subtract fees if present
                  if (transaction.fee != null && transaction.fee! > 0) {
                    netChange -= transaction.fee!;
                  }
                }
              }
              newBalance = wallet.balance + netChange;
            }

            // Update wallet balance
            await _walletRepository.updateWalletBalance(walletId, newBalance);
          }
        } catch (e) {
        // Error querying SMS - continue with other sources
      }
      }
    } catch (e) {
      // Error resetting scan timestamp - continue silently
    }
  }
}
