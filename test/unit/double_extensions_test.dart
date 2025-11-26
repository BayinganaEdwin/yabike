import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/shared/extensions/double_extensions.dart';

void main() {
  group('DoubleExtensions', () {
    group('toCurrency', () {
      test('should format whole numbers without decimals', () {
        expect(1000.0.toCurrency(), equals('1000 RWF'));
      });

      test('should format decimal numbers with decimals', () {
        expect(1000.50.toCurrency(), equals('1000.50 RWF'));
      });

      test('should handle zero', () {
        expect(0.0.toCurrency(), equals('0 RWF'));
      });

      test('should handle negative numbers', () {
        expect((-500.0).toCurrency(), equals('-500 RWF'));
      });

      test('should handle different currencies', () {
        expect(1000.0.toCurrency(currency: 'USD'), equals('1000 USD'));
        expect(1000.0.toCurrency(currency: 'EUR'), equals('1000 EUR'));
      });

      test('should format large numbers', () {
        expect(1000000.0.toCurrency(), equals('1000000 RWF'));
      });

      test('should format small decimals', () {
        expect(0.99.toCurrency(), equals('0.99 RWF'));
      });

      test('should handle very small numbers', () {
        expect(0.01.toCurrency(), equals('0.01 RWF'));
      });
    });

    group('toPercentage', () {
      test('should format percentage with default decimals', () {
        expect(75.5.toPercentage(), equals('75.5%'));
      });

      test('should format percentage with custom decimals', () {
        expect(75.555.toPercentage(decimals: 2), equals('75.56%'));
      });

      test('should handle whole numbers', () {
        expect(100.0.toPercentage(), equals('100.0%'));
      });

      test('should handle zero', () {
        expect(0.0.toPercentage(), equals('0.0%'));
      });

      test('should handle negative percentages', () {
        expect((-25.5).toPercentage(), equals('-25.5%'));
      });

      test('should handle no decimals', () {
        expect(75.5.toPercentage(decimals: 0), equals('76%'));
      });

      test('should handle many decimals', () {
        expect(33.33333.toPercentage(decimals: 3), equals('33.333%'));
      });

      test('should handle very small percentages', () {
        expect(0.01.toPercentage(decimals: 2), equals('0.01%'));
      });
    });

    group('clampDouble', () {
      test('should clamp value within range', () {
        expect(5.0.clampDouble(0, 10), equals(5.0));
      });

      test('should clamp value to minimum', () {
        expect((-5.0).clampDouble(0, 10), equals(0.0));
      });

      test('should clamp value to maximum', () {
        expect(15.0.clampDouble(0, 10), equals(10.0));
      });

      test('should handle value equal to minimum', () {
        expect(0.0.clampDouble(0, 10), equals(0.0));
      });

      test('should handle value equal to maximum', () {
        expect(10.0.clampDouble(0, 10), equals(10.0));
      });

      test('should handle negative ranges', () {
        expect((-5.0).clampDouble(-10, -1), equals(-5.0));
      });

      test('should handle decimal ranges', () {
        expect(0.5.clampDouble(0.0, 1.0), equals(0.5));
      });

      test('should clamp decimal to min', () {
        expect(0.05.clampDouble(0.1, 1.0), equals(0.1));
      });

      test('should clamp decimal to max', () {
        expect(1.5.clampDouble(0.0, 1.0), equals(1.0));
      });
    });
  });
}

