import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/core/utils/validators.dart';

void main() {
  group('Validators', () {
    group('required', () {
      test('should return null for non-empty value', () {
        expect(Validators.required('test'), isNull);
        expect(Validators.required('  test  '), isNull);
      });

      test('should return error message for null value', () {
        expect(Validators.required(null), isNotNull);
        expect(Validators.required(null), contains('required'));
      });

      test('should return error message for empty string', () {
        expect(Validators.required(''), isNotNull);
        expect(Validators.required('   '), isNotNull);
      });

      test('should use custom field name in error message', () {
        final error = Validators.required(null, fieldName: 'Email');
        expect(error, contains('Email'));
      });
    });

    group('amount', () {
      test('should return null for valid amount', () {
        expect(Validators.amount('100'), isNull);
        expect(Validators.amount('100.50'), isNull);
        expect(Validators.amount('0.01'), isNull);
      });

      test('should return error for null value', () {
        expect(Validators.amount(null), isNotNull);
        expect(Validators.amount(null), contains('required'));
      });

      test('should return error for empty string', () {
        expect(Validators.amount(''), isNotNull);
      });

      test('should return error for invalid number', () {
        expect(Validators.amount('abc'), isNotNull);
        expect(Validators.amount('12.34.56'), isNotNull);
      });

      test('should return error for zero or negative amount', () {
        expect(Validators.amount('0'), isNotNull);
        expect(Validators.amount('-10'), isNotNull);
        expect(Validators.amount('0.00'), isNotNull);
      });
    });

    group('email', () {
      test('should return null for valid email', () {
        expect(Validators.email('test@example.com'), isNull);
        expect(Validators.email('user.name@domain.co.uk'), isNull);
        expect(Validators.email('test123@test.io'), isNull);
      });

      test('should return null for empty email (optional)', () {
        expect(Validators.email(null), isNull);
        expect(Validators.email(''), isNull);
      });

      test('should return error for invalid email format', () {
        expect(Validators.email('invalid'), isNotNull);
        expect(Validators.email('test@'), isNotNull);
        expect(Validators.email('@example.com'), isNotNull);
        expect(Validators.email('test.example.com'), isNotNull);
      });
    });

    group('phoneNumber', () {
      test('should return null for valid Rwanda phone number (250 format)', () {
        expect(Validators.phoneNumber('250788123456'), isNull);
        expect(Validators.phoneNumber('250 788 123 456'), isNull);
      });

      test('should return null for valid Rwanda phone number (07 format)', () {
        expect(Validators.phoneNumber('07881234567'), isNull); // 07 + 9 digits
        expect(Validators.phoneNumber('07 881 234 567'), isNull);
      });

      test('should return error for null value', () {
        expect(Validators.phoneNumber(null), isNotNull);
      });

      test('should return error for empty string', () {
        expect(Validators.phoneNumber(''), isNotNull);
      });

      test('should return error for invalid phone number', () {
        expect(Validators.phoneNumber('123456'), isNotNull);
        expect(Validators.phoneNumber('25078812345'), isNotNull); // Too short
        expect(Validators.phoneNumber('2507881234567'), isNotNull); // Too long
        expect(Validators.phoneNumber('+250788123456'), isNotNull); // Wrong format
      });
    });

    group('walletName', () {
      test('should return null for valid wallet name', () {
        expect(Validators.walletName('My Wallet'), isNull);
        expect(Validators.walletName('Savings Account'), isNull);
      });

      test('should return error for null value', () {
        expect(Validators.walletName(null), isNotNull);
      });

      test('should return error for empty string', () {
        expect(Validators.walletName(''), isNotNull);
        expect(Validators.walletName('   '), isNotNull);
      });
    });
  });
}

