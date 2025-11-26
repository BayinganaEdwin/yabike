import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/wallet_model.dart';
import '../helpers/mock_data.dart';

void main() {
  group('Wallet Model', () {
    group('Constructor', () {
      test('should create wallet with required fields', () {
        final wallet = MockData.createWallet();

        expect(wallet.id, isNotEmpty);
        expect(wallet.name, equals('Test Wallet'));
        expect(wallet.type, equals('momo'));
        expect(wallet.balance, equals(50000.0));
        expect(wallet.currency, equals('RWF'));
        expect(wallet.isActive, isTrue);
        expect(wallet.createdAt, isA<DateTime>());
        expect(wallet.updatedAt, isA<DateTime>());
      });

      test('should generate ID automatically if not provided', () {
        final wallet1 = MockData.createWallet();
        final wallet2 = MockData.createWallet();

        expect(wallet1.id, isNotEmpty);
        expect(wallet2.id, isNotEmpty);
        expect(wallet1.id, isNot(equals(wallet2.id)));
      });

      test('should use provided ID', () {
        final wallet = MockData.createWallet(name: 'Custom Wallet');

        expect(wallet.name, equals('Custom Wallet'));
      });

      test('should have default balance of 0', () {
        final wallet = Wallet(name: 'Empty Wallet', type: 'cash');

        expect(wallet.balance, equals(0.0));
      });

      test('should have default currency RWF', () {
        final wallet = Wallet(name: 'Default', type: 'cash');

        expect(wallet.currency, equals('RWF'));
      });

      test('should be active by default', () {
        final wallet = Wallet(name: 'Active Wallet', type: 'bank');

        expect(wallet.isActive, isTrue);
      });
    });

    group('Wallet Types', () {
      test('should handle mobile money wallet', () {
        final wallet = MockData.createWallet(
          type: 'momo',
          provider: 'MTN',
        );

        expect(wallet.type, equals('momo'));
        expect(wallet.provider, equals('MTN'));
      });

      test('should handle bank wallet', () {
        final wallet = MockData.createWallet(
          type: 'bank',
          provider: 'EquityBank',
        );

        expect(wallet.type, equals('bank'));
        expect(wallet.provider, equals('EquityBank'));
      });

      test('should handle cash wallet', () {
        final wallet = MockData.createWallet(type: 'cash');

        expect(wallet.type, equals('cash'));
      });
    });

    group('copyWith', () {
      test('should create a copy with updated fields', () {
        final original = MockData.createWallet(
          name: 'Original',
          balance: 10000.0,
        );

        final copy = original.copyWith(
          name: 'Updated',
          balance: 20000.0,
        );

        expect(copy.name, equals('Updated'));
        expect(copy.balance, equals(20000.0));
        expect(copy.id, equals(original.id));
      });

      test('should keep original values when not specified', () {
        final original = MockData.createWallet(
          name: 'MTN MoMo',
          type: 'momo',
          provider: 'MTN',
        );

        final copy = original.copyWith(balance: 15000.0);

        expect(copy.balance, equals(15000.0));
        expect(copy.name, equals('MTN MoMo'));
        expect(copy.type, equals('momo'));
        expect(copy.provider, equals('MTN'));
      });

      test('should handle updating all fields', () {
        final original = MockData.createWallet();

        final copy = original.copyWith(
          id: 'new-id',
          name: 'New Name',
          type: 'bank',
          provider: 'New Bank',
          balance: 99999.0,
          currency: 'USD',
          isActive: false,
        );

        expect(copy.id, equals('new-id'));
        expect(copy.name, equals('New Name'));
        expect(copy.type, equals('bank'));
        expect(copy.provider, equals('New Bank'));
        expect(copy.balance, equals(99999.0));
        expect(copy.currency, equals('USD'));
        expect(copy.isActive, isFalse);
      });
    });

    group('JSON Serialization', () {
      test('toJson should include all fields', () {
        final wallet = MockData.createWallet(
          name: 'MTN MoMo',
          type: 'momo',
          provider: 'MTN',
          balance: 50000.0,
        );

        final json = wallet.toJson();

        expect(json['name'], equals('MTN MoMo'));
        expect(json['type'], equals('momo'));
        expect(json['provider'], equals('MTN'));
        expect(json['balance'], equals(50000.0));
        expect(json['currency'], equals('RWF'));
        expect(json['isActive'], isTrue);
        expect(json['createdAt'], isA<String>());
        expect(json['updatedAt'], isA<String>());
      });

      test('fromJson should create wallet from JSON', () {
        final json = {
          'id': 'wallet-123',
          'name': 'Equity Bank',
          'type': 'bank',
          'provider': 'EquityBank',
          'balance': 100000.0,
          'currency': 'RWF',
          'isActive': true,
          'createdAt': '2024-01-01T00:00:00.000',
          'updatedAt': '2024-01-15T00:00:00.000',
        };

        final wallet = Wallet.fromJson(json);

        expect(wallet.id, equals('wallet-123'));
        expect(wallet.name, equals('Equity Bank'));
        expect(wallet.type, equals('bank'));
        expect(wallet.provider, equals('EquityBank'));
        expect(wallet.balance, equals(100000.0));
      });

      test('should handle roundtrip serialization', () {
        final original = MockData.createWallet(
          name: 'Test Wallet',
          type: 'momo',
          provider: 'Airtel',
          balance: 75000.0,
          currency: 'RWF',
        );

        final json = original.toJson();
        final decoded = Wallet.fromJson(json);

        expect(decoded.name, equals(original.name));
        expect(decoded.type, equals(original.type));
        expect(decoded.provider, equals(original.provider));
        expect(decoded.balance, equals(original.balance));
        expect(decoded.currency, equals(original.currency));
      });
    });

    group('Balance Management', () {
      test('should handle positive balance', () {
        final wallet = MockData.createWallet(balance: 50000.0);

        expect(wallet.balance, equals(50000.0));
        expect(wallet.balance, isPositive);
      });

      test('should handle zero balance', () {
        final wallet = MockData.createWallet(balance: 0.0);

        expect(wallet.balance, equals(0.0));
      });

      test('should handle negative balance', () {
        final wallet = MockData.createWallet(balance: -1000.0);

        expect(wallet.balance, equals(-1000.0));
        expect(wallet.balance, isNegative);
      });

      test('should handle very large balance', () {
        final wallet = MockData.createWallet(balance: 999999999.99);

        expect(wallet.balance, equals(999999999.99));
      });
    });

    group('Currency Support', () {
      test('should handle RWF currency', () {
        final wallet = MockData.createWallet(currency: 'RWF');

        expect(wallet.currency, equals('RWF'));
      });

      test('should handle USD currency', () {
        final wallet = MockData.createWallet(currency: 'USD');

        expect(wallet.currency, equals('USD'));
      });

      test('should handle EUR currency', () {
        final wallet = MockData.createWallet(currency: 'EUR');

        expect(wallet.currency, equals('EUR'));
      });

      test('should handle other currencies', () {
        final wallet = MockData.createWallet(currency: 'KES');

        expect(wallet.currency, equals('KES'));
      });
    });

    group('Wallet Status', () {
      test('should handle active wallet', () {
        final wallet = MockData.createWallet(isActive: true);

        expect(wallet.isActive, isTrue);
      });

      test('should handle inactive wallet', () {
        final wallet = MockData.createWallet(isActive: false);

        expect(wallet.isActive, isFalse);
      });
    });

    group('Providers', () {
      test('should handle MTN provider', () {
        final wallet = MockData.createWallet(provider: 'MTN');

        expect(wallet.provider, equals('MTN'));
      });

      test('should handle Airtel provider', () {
        final wallet = MockData.createWallet(provider: 'Airtel');

        expect(wallet.provider, equals('Airtel'));
      });

      test('should handle null provider', () {
        final wallet = MockData.createWallet();

        expect(wallet.provider, isNull);
      });
    });

    group('Timestamps', () {
      test('should have valid createdAt timestamp', () {
        final wallet = MockData.createWallet();

        expect(wallet.createdAt, isA<DateTime>());
        expect(wallet.createdAt.isBefore(DateTime.now()), isTrue);
      });

      test('should have valid updatedAt timestamp', () {
        final wallet = MockData.createWallet();

        expect(wallet.updatedAt, isA<DateTime>());
        expect(wallet.updatedAt.isBefore(DateTime.now()), isTrue);
      });
    });
  });
}

