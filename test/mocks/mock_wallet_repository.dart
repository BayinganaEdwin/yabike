import 'package:yabike/data/models/wallet_model.dart';

/// Mock wallet repository for testing
class MockWalletRepository {
  final List<Wallet> _wallets = [];

  Future<List<Wallet>> getActiveWallets() async {
    return _wallets.where((w) => w.isActive).toList();
  }

  Future<List<Wallet>> getAllWallets() async {
    return List.from(_wallets);
  }

  Future<Wallet?> getWalletById(String id) async {
    try {
      return _wallets.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<bool> addWallet(Wallet wallet) async {
    _wallets.add(wallet);
    return true;
  }

  Future<bool> updateWallet(Wallet wallet) async {
    final index = _wallets.indexWhere((w) => w.id == wallet.id);
    if (index != -1) {
      _wallets[index] = wallet;
      return true;
    }
    return false;
  }

  Future<bool> deleteWallet(String id) async {
    final index = _wallets.indexWhere((w) => w.id == id);
    if (index != -1) {
      _wallets.removeAt(index);
      return true;
    }
    return false;
  }

  Future<double> getTotalBalance() async {
    return _wallets.fold<double>(0.0, (sum, wallet) => sum + wallet.balance);
  }

  void clear() {
    _wallets.clear();
  }
}

