import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/wallet_model.dart';
import '../mocks/mock_wallet_repository.dart';

void main() {
  group('Wallet Model Integration Tests', () {
    late MockWalletRepository repository;

    setUp(() {
      repository = MockWalletRepository();
    });

    tearDown(() {
      repository.clear();
    });

    test('should add and retrieve wallet', () async {
      final wallet = Wallet(
        id: 'wallet-1',
        name: 'Test Wallet',
        type: 'momo',
        currency: 'RWF',
        balance: 10000.0,
        isActive: true,
      );

      await repository.addWallet(wallet);
      final retrieved = await repository.getWalletById('wallet-1');

      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals('wallet-1'));
      expect(retrieved.name, equals('Test Wallet'));
      expect(retrieved.balance, equals(10000.0));
    });

    test('should get only active wallets', () async {
      final wallet1 = Wallet(
        id: 'wallet-1',
        name: 'Active Wallet',
        type: 'momo',
        currency: 'RWF',
        balance: 5000.0,
        isActive: true,
      );

      final wallet2 = Wallet(
        id: 'wallet-2',
        name: 'Inactive Wallet',
        type: 'momo',
        currency: 'RWF',
        balance: 3000.0,
        isActive: false,
      );

      await repository.addWallet(wallet1);
      await repository.addWallet(wallet2);

      final activeWallets = await repository.getActiveWallets();

      expect(activeWallets.length, equals(1));
      expect(activeWallets.first.id, equals('wallet-1'));
    });

    test('should calculate total balance across wallets', () async {
      final wallet1 = Wallet(
        id: 'wallet-1',
        name: 'Wallet 1',
        type: 'momo',
        currency: 'RWF',
        balance: 10000.0,
        isActive: true,
      );

      final wallet2 = Wallet(
        id: 'wallet-2',
        name: 'Wallet 2',
        type: 'bank',
        currency: 'RWF',
        balance: 15000.0,
        isActive: true,
      );

      await repository.addWallet(wallet1);
      await repository.addWallet(wallet2);

      final totalBalance = await repository.getTotalBalance();

      expect(totalBalance, equals(25000.0));
    });

    test('should update wallet', () async {
      final wallet = Wallet(
        id: 'wallet-1',
        name: 'Original Name',
        type: 'momo',
        currency: 'RWF',
        balance: 10000.0,
        isActive: true,
      );

      await repository.addWallet(wallet);

      final updated = wallet.copyWith(name: 'Updated Name', balance: 20000.0);
      await repository.updateWallet(updated);

      final retrieved = await repository.getWalletById('wallet-1');

      expect(retrieved!.name, equals('Updated Name'));
      expect(retrieved.balance, equals(20000.0));
    });

    test('should delete wallet', () async {
      final wallet = Wallet(
        id: 'wallet-1',
        name: 'Test Wallet',
        type: 'momo',
        currency: 'RWF',
        balance: 10000.0,
        isActive: true,
      );

      await repository.addWallet(wallet);
      final success = await repository.deleteWallet('wallet-1');
      final retrieved = await repository.getWalletById('wallet-1');

      expect(success, isTrue);
      expect(retrieved, isNull);
    });

    test('should return false when deleting non-existent wallet', () async {
      final success = await repository.deleteWallet('non-existent');
      expect(success, isFalse);
    });

    test('should handle multiple wallets of different types', () async {
      final wallets = [
        Wallet(
          id: 'wallet-1',
          name: 'MoMo Wallet',
          type: 'momo',
          currency: 'RWF',
          balance: 5000.0,
          isActive: true,
        ),
        Wallet(
          id: 'wallet-2',
          name: 'Bank Account',
          type: 'bank',
          currency: 'RWF',
          balance: 50000.0,
          isActive: true,
        ),
        Wallet(
          id: 'wallet-3',
          name: 'Cash',
          type: 'cash',
          currency: 'RWF',
          balance: 2000.0,
          isActive: true,
        ),
      ];

      for (final wallet in wallets) {
        await repository.addWallet(wallet);
      }

      final allWallets = await repository.getAllWallets();

      expect(allWallets.length, equals(3));
      expect(allWallets.map((w) => w.type).toSet(), equals({'momo', 'bank', 'cash'}));
    });

    test('should handle zero balance wallet', () async {
      final wallet = Wallet(
        id: 'wallet-1',
        name: 'Empty Wallet',
        type: 'momo',
        currency: 'RWF',
        balance: 0.0,
        isActive: true,
      );

      await repository.addWallet(wallet);
      final totalBalance = await repository.getTotalBalance();

      expect(totalBalance, equals(0.0));
    });

    test('wallet copyWith should preserve unchanged values', () {
      final original = Wallet(
        id: 'wallet-1',
        name: 'Test Wallet',
        type: 'momo',
        currency: 'RWF',
        balance: 10000.0,
        createdAt: DateTime(2024, 1, 1),
        isActive: true,
      );

      final copied = original.copyWith(balance: 20000.0);

      expect(copied.id, equals(original.id));
      expect(copied.name, equals(original.name));
      expect(copied.currency, equals(original.currency));
      expect(copied.balance, equals(20000.0)); // Changed
      expect(copied.type, equals(original.type));
      expect(copied.isActive, equals(original.isActive));
    });
  });
}

