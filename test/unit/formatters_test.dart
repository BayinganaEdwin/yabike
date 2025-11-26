import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/core/utils/formatters.dart';

void main() {
  group('Formatters', () {
    group('currency', () {
      test('should format whole numbers without decimals', () {
        expect(Formatters.currency(1000), equals('1,000 RWF'));
        expect(Formatters.currency(50000), equals('50,000 RWF'));
      });

      test('should format decimal numbers with decimals', () {
        expect(Formatters.currency(1000.50), equals('1,000.50 RWF'));
        expect(Formatters.currency(99.99), equals('99.99 RWF'));
      });

      test('should handle different currencies', () {
        expect(Formatters.currency(1000, currency: 'USD'), equals('1,000 USD'));
        expect(Formatters.currency(1000, currency: 'EUR'), equals('1,000 EUR'));
      });

      test('should handle zero', () {
        expect(Formatters.currency(0), equals('0 RWF'));
      });
    });

    group('currencyWithSymbol', () {
      test('should format RWF with FRw symbol', () {
        final result = Formatters.currencyWithSymbol(1000, currency: 'RWF');
        expect(result, contains('FRw'));
        expect(result, contains('1,000'));
      });

      test('should format USD with \$ symbol', () {
        final result = Formatters.currencyWithSymbol(100, currency: 'USD');
        expect(result, contains('\$'));
        expect(result, contains('100'));
      });

      test('should format EUR with € symbol', () {
        final result = Formatters.currencyWithSymbol(100, currency: 'EUR');
        expect(result, contains('€'));
        expect(result, contains('100'));
      });
    });

    group('date', () {
      test('should format date with default format', () {
        final date = DateTime(2024, 1, 15);
        expect(Formatters.date(date), equals('15 Jan 2024'));
      });

      test('should format date with custom format', () {
        final date = DateTime(2024, 1, 15);
        expect(Formatters.date(date, format: 'yyyy-MM-dd'), equals('2024-01-15'));
      });
    });

    group('time', () {
      test('should format time with default format', () {
        final dateTime = DateTime(2024, 1, 15, 14, 30);
        expect(Formatters.time(dateTime), equals('14:30'));
      });

      test('should format time with custom format', () {
        final dateTime = DateTime(2024, 1, 15, 14, 30);
        expect(Formatters.time(dateTime, format: 'hh:mm a'), equals('02:30 PM'));
      });
    });

    group('dateTime', () {
      test('should format datetime with default format', () {
        final dateTime = DateTime(2024, 1, 15, 14, 30);
        expect(Formatters.dateTime(dateTime), equals('15 Jan 2024, 14:30'));
      });
    });

    group('relativeTime', () {
      test('should return "Just now" for recent times', () {
        final now = DateTime.now();
        final recent = now.subtract(const Duration(seconds: 30));
        expect(Formatters.relativeTime(recent), equals('Just now'));
      });

      test('should return minutes ago', () {
        final now = DateTime.now();
        final past = now.subtract(const Duration(minutes: 5));
        expect(Formatters.relativeTime(past), equals('5m ago'));
      });

      test('should return hours ago', () {
        final now = DateTime.now();
        final past = now.subtract(const Duration(hours: 3));
        expect(Formatters.relativeTime(past), equals('3h ago'));
      });

      test('should return days ago', () {
        final now = DateTime.now();
        final past = now.subtract(const Duration(days: 2));
        expect(Formatters.relativeTime(past), equals('2d ago'));
      });

      test('should return weeks ago', () {
        final now = DateTime.now();
        final past = now.subtract(const Duration(days: 14));
        expect(Formatters.relativeTime(past), equals('2w ago'));
      });

      test('should return months ago', () {
        final now = DateTime.now();
        final past = now.subtract(const Duration(days: 60));
        expect(Formatters.relativeTime(past), equals('2mo ago'));
      });

      test('should return years ago', () {
        final now = DateTime.now();
        final past = now.subtract(const Duration(days: 400));
        expect(Formatters.relativeTime(past), equals('1y ago'));
      });
    });

    group('phoneNumber', () {
      test('should format 250 prefix number', () {
        expect(
          Formatters.phoneNumber('250788123456'),
          equals('+250 788 123 456'),
        );
      });

      test('should format 07 prefix number', () {
        expect(
          Formatters.phoneNumber('0788123456'),
          equals('+250 788 123 456'),
        );
      });

      test('should handle already formatted numbers', () {
        final phone = '123456';
        expect(Formatters.phoneNumber(phone), equals(phone));
      });

      test('should remove non-digit characters', () {
        expect(
          Formatters.phoneNumber('+250-788-123-456'),
          equals('+250 788 123 456'),
        );
      });
    });

    group('percentage', () {
      test('should format percentage with default decimals', () {
        expect(Formatters.percentage(75.5), equals('75.5%'));
      });

      test('should format percentage with custom decimals', () {
        expect(Formatters.percentage(75.555, decimals: 2), equals('75.56%'));
      });

      test('should handle whole numbers', () {
        expect(Formatters.percentage(100), equals('100.0%'));
      });

      test('should handle zero', () {
        expect(Formatters.percentage(0), equals('0.0%'));
      });
    });

    group('compactNumber', () {
      test('should format billions', () {
        expect(Formatters.compactNumber(1500000000), equals('1.5B'));
        expect(Formatters.compactNumber(2300000000), equals('2.3B'));
      });

      test('should format millions', () {
        expect(Formatters.compactNumber(1500000), equals('1.5M'));
        expect(Formatters.compactNumber(2300000), equals('2.3M'));
      });

      test('should format thousands', () {
        expect(Formatters.compactNumber(1500), equals('1.5K'));
        expect(Formatters.compactNumber(2300), equals('2.3K'));
      });

      test('should format small numbers', () {
        expect(Formatters.compactNumber(999), equals('999'));
        expect(Formatters.compactNumber(500), equals('500'));
      });

      test('should handle zero', () {
        expect(Formatters.compactNumber(0), equals('0'));
      });
    });
  });
}

