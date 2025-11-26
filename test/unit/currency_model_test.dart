import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/models/currency_model.dart';

void main() {
  group('CurrencyModel', () {
    test('should create currency with all fields', () {
      const currency = CurrencyModel(
        code: 'RWF',
        name: 'Rwandan Franc',
        symbol: 'FRw',
        flag: '🇷🇼',
      );

      expect(currency.code, equals('RWF'));
      expect(currency.name, equals('Rwandan Franc'));
      expect(currency.symbol, equals('FRw'));
      expect(currency.flag, equals('🇷🇼'));
    });

    test('should compare currencies by code', () {
      const currency1 = CurrencyModel(code: 'RWF', name: 'Franc', symbol: 'FRw', flag: '🇷🇼');
      const currency2 = CurrencyModel(code: 'RWF', name: 'Different Name', symbol: 'FRw', flag: '🇷🇼');
      const currency3 = CurrencyModel(code: 'USD', name: 'Dollar', symbol: '\$', flag: '🇺🇸');

      expect(currency1 == currency2, isTrue);
      expect(currency1 == currency3, isFalse);
    });

    test('should have consistent hashCode for same currency code', () {
      const currency1 = CurrencyModel(code: 'RWF', name: 'Franc', symbol: 'FRw', flag: '🇷🇼');
      const currency2 = CurrencyModel(code: 'RWF', name: 'Franc', symbol: 'FRw', flag: '🇷🇼');

      expect(currency1.hashCode, equals(currency2.hashCode));
    });
  });

  group('Currencies', () {
    test('should have RWF currency', () {
      expect(Currencies.rwf.code, equals('RWF'));
      expect(Currencies.rwf.name, equals('Rwandan Franc'));
      expect(Currencies.rwf.symbol, equals('FRw'));
      expect(Currencies.rwf.flag, equals('🇷🇼'));
    });

    test('should have USD currency', () {
      expect(Currencies.usd.code, equals('USD'));
      expect(Currencies.usd.name, equals('US Dollar'));
      expect(Currencies.usd.symbol, equals('\$'));
      expect(Currencies.usd.flag, equals('🇺🇸'));
    });

    test('should have EUR currency', () {
      expect(Currencies.eur.code, equals('EUR'));
      expect(Currencies.eur.name, equals('Euro'));
      expect(Currencies.eur.symbol, equals('€'));
      expect(Currencies.eur.flag, equals('🇪🇺'));
    });

    test('should have GBP currency', () {
      expect(Currencies.gbp.code, equals('GBP'));
      expect(Currencies.gbp.name, equals('British Pound'));
      expect(Currencies.gbp.symbol, equals('£'));
      expect(Currencies.gbp.flag, equals('🇬🇧'));
    });

    test('should have KES currency', () {
      expect(Currencies.kes.code, equals('KES'));
      expect(Currencies.kes.name, equals('Kenyan Shilling'));
      expect(Currencies.kes.symbol, equals('KSh'));
      expect(Currencies.kes.flag, equals('🇰🇪'));
    });

    test('should have UGX currency', () {
      expect(Currencies.ugx.code, equals('UGX'));
      expect(Currencies.ugx.name, equals('Ugandan Shilling'));
      expect(Currencies.ugx.symbol, equals('USh'));
      expect(Currencies.ugx.flag, equals('🇺🇬'));
    });

    test('should have TZS currency', () {
      expect(Currencies.tzs.code, equals('TZS'));
      expect(Currencies.tzs.name, equals('Tanzanian Shilling'));
      expect(Currencies.tzs.symbol, equals('TSh'));
      expect(Currencies.tzs.flag, equals('🇹🇿'));
    });

    test('should have all currencies in list', () {
      expect(Currencies.all.length, equals(7));
      expect(Currencies.all, contains(Currencies.rwf));
      expect(Currencies.all, contains(Currencies.usd));
      expect(Currencies.all, contains(Currencies.eur));
      expect(Currencies.all, contains(Currencies.gbp));
      expect(Currencies.all, contains(Currencies.kes));
      expect(Currencies.all, contains(Currencies.ugx));
      expect(Currencies.all, contains(Currencies.tzs));
    });

    group('findByCode', () {
      test('should find RWF by code', () {
        final currency = Currencies.findByCode('RWF');

        expect(currency, isNotNull);
        expect(currency!.code, equals('RWF'));
      });

      test('should find USD by code', () {
        final currency = Currencies.findByCode('USD');

        expect(currency, isNotNull);
        expect(currency!.code, equals('USD'));
      });

      test('should find EUR by code', () {
        final currency = Currencies.findByCode('EUR');

        expect(currency, isNotNull);
        expect(currency!.code, equals('EUR'));
      });

      test('should return null for unknown code', () {
        final currency = Currencies.findByCode('UNKNOWN');

        expect(currency, isNull);
      });

      test('should be case sensitive', () {
        final currency = Currencies.findByCode('rwf');

        expect(currency, isNull);
      });

      test('should find all defined currencies', () {
        for (final currency in Currencies.all) {
          final found = Currencies.findByCode(currency.code);
          expect(found, isNotNull);
          expect(found!.code, equals(currency.code));
        }
      });
    });
  });
}

