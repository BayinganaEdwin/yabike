import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/wallet_model.dart';

/// Firestore repository for wallet data access
/// Data is scoped to the authenticated user via userId field: wallets/{walletId}
class WalletRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get the current user ID
  String? get _userId => _auth.currentUser?.uid;

  /// Get the wallets collection reference (top-level collection)
  CollectionReference get _walletsCollection {
    return _firestore.collection('wallets');
  }
  
  /// Ensure user is authenticated
  void _ensureAuthenticated() {
    if (_userId == null) {
      throw Exception('User must be authenticated to access wallets');
    }
  }

  /// Initialize (no-op for Firestore, but kept for compatibility)
  static Future<void> init() async {
    // Firestore doesn't need initialization
  }

  /// Get all wallets for the current user
  Future<List<Wallet>> getAllWallets() async {
    _ensureAuthenticated();
    try {
      final snapshot = await _walletsCollection
          .where('userId', isEqualTo: _userId)
          .get();
      final wallets = snapshot.docs
          .map((doc) {
            try {
              final data = doc.data() as Map<String, dynamic>;
              return Wallet.fromJson({
                'id': doc.id,
                ...data,
              });
            } catch (e) {
              return null;
            }
          })
          .whereType<Wallet>()
          .toList();
      return wallets;
    } catch (e) {
      return [];
    }
  }

  /// Get active wallets only
  Future<List<Wallet>> getActiveWallets() async {
    final allWallets = await getAllWallets();
    return allWallets.where((wallet) => wallet.isActive).toList();
  }

  /// Get wallet by ID
  Future<Wallet?> getWalletById(String id) async {
    _ensureAuthenticated();
    try {
      final doc = await _walletsCollection.doc(id).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        // Verify ownership
        if (data['userId'] == _userId) {
          return Wallet.fromJson({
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

  /// Add a new wallet
  Future<void> addWallet(Wallet wallet) async {
    _ensureAuthenticated();
    final userId = _userId!; // Safe to use ! since _ensureAuthenticated() checks this
    final walletData = wallet.toJson();
    walletData['userId'] = userId; // Add userId to document
    await _walletsCollection.doc(wallet.id).set(walletData);
  }

  /// Add multiple wallets (for SMS import)
  Future<void> addWallets(List<Wallet> wallets) async {
    _ensureAuthenticated();
    if (wallets.isEmpty) return;

    final batch = _firestore.batch();
    for (final wallet in wallets) {
      final docRef = _walletsCollection.doc(wallet.id);
      final walletData = wallet.toJson();
      walletData['userId'] = _userId; // Add userId to document
      batch.set(docRef, walletData);
    }
    await batch.commit();
  }

  /// Update wallet
  Future<void> updateWallet(Wallet wallet) async {
    _ensureAuthenticated();
    final walletData = wallet.toJson();
    walletData['userId'] = _userId; // Ensure userId is set
    await _walletsCollection.doc(wallet.id).update(walletData);
  }

  /// Delete wallet
  Future<void> deleteWallet(String id) async {
    await _walletsCollection.doc(id).delete();
  }

  /// Update wallet balance
  Future<void> updateWalletBalance(String walletId, double newBalance) async {
    final wallet = await getWalletById(walletId);
    if (wallet != null) {
      final updatedWallet = wallet.copyWith(
        balance: newBalance,
        updatedAt: DateTime.now(),
      );
      await updateWallet(updatedWallet);
    }
  }

  /// Get total balance across all active wallets
  Future<double> getTotalBalance() async {
    final activeWallets = await getActiveWallets();
    double total = 0.0;
    for (final wallet in activeWallets) {
      total += wallet.balance;
    }
    return total;
  }

  /// Get total balance in specific currency
  Future<double> getTotalBalanceInCurrency(String currency) async {
    final activeWallets = await getActiveWallets();
    double total = 0.0;
    for (final wallet in activeWallets) {
      if (wallet.currency == currency) {
        total += wallet.balance;
      }
    }
    return total;
  }

  /// Check if any wallets exist
  Future<bool> hasWallets() async {
    _ensureAuthenticated();
    final snapshot = await _walletsCollection
        .where('userId', isEqualTo: _userId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  /// Get wallets by type (bank, momo, cash)
  Future<List<Wallet>> getWalletsByType(String type) async {
    final activeWallets = await getActiveWallets();
    return activeWallets.where((wallet) => wallet.type == type).toList();
  }

  /// Get wallets by provider
  Future<List<Wallet>> getWalletsByProvider(String provider) async {
    final activeWallets = await getActiveWallets();
    return activeWallets
        .where((wallet) => wallet.provider == provider)
        .toList();
  }

  /// Listen to wallet changes (real-time updates)
  Stream<List<Wallet>> watchWallets() {
    _ensureAuthenticated();
    return _walletsCollection
        .where('userId', isEqualTo: _userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Wallet.fromJson({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
    });
  }

  /// Close (no-op for Firestore, but kept for compatibility)
  Future<void> close() async {
    // Firestore doesn't need closing
  }
}
