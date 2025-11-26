import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/shared/extensions/string_extensions.dart';

void main() {
  group('StringExtensions', () {
    group('capitalize', () {
      test('should capitalize first letter', () {
        expect('hello'.capitalize(), equals('Hello'));
      });

      test('should handle already capitalized string', () {
        expect('Hello'.capitalize(), equals('Hello'));
      });

      test('should handle empty string', () {
        expect(''.capitalize(), equals(''));
      });

      test('should handle single character', () {
        expect('a'.capitalize(), equals('A'));
      });

      test('should only capitalize first letter', () {
        expect('hello world'.capitalize(), equals('Hello world'));
      });

      test('should handle all caps', () {
        expect('HELLO'.capitalize(), equals('HELLO'));
      });

      test('should handle numbers', () {
        expect('123abc'.capitalize(), equals('123abc'));
      });
    });

    group('isEmail', () {
      test('should return true for valid email', () {
        expect('test@example.com'.isEmail(), isTrue);
      });

      test('should return true for email with subdomain', () {
        expect('user@mail.example.com'.isEmail(), isTrue);
      });

      test('should return true for email with numbers', () {
        expect('user123@example.com'.isEmail(), isTrue);
      });

      test('should return true for email with dots and dashes', () {
        expect('first.last@ex-ample.com'.isEmail(), isTrue);
      });

      test('should return false for invalid email without @', () {
        expect('testexample.com'.isEmail(), isFalse);
      });

      test('should return false for invalid email without domain', () {
        expect('test@'.isEmail(), isFalse);
      });

      test('should return false for invalid email without username', () {
        expect('@example.com'.isEmail(), isFalse);
      });

      test('should return false for empty string', () {
        expect(''.isEmail(), isFalse);
      });

      test('should return false for spaces in email', () {
        expect('test @example.com'.isEmail(), isFalse);
      });
    });

    group('isPhoneNumber', () {
      test('should return true for valid 250 prefix', () {
        expect('250788123456'.isPhoneNumber(), isTrue);
      });

      test('should return true for valid 07 prefix', () {
        expect('0788123456'.isPhoneNumber(), isTrue);
      });

      test('should handle spaces and still validate', () {
        expect('250 788 123 456'.isPhoneNumber(), isTrue);
      });

      test('should return false for invalid prefix', () {
        expect('078812345'.isPhoneNumber(), isFalse);
      });

      test('should return false for too short number', () {
        expect('25078812345'.isPhoneNumber(), isFalse);
      });

      test('should return false for too long number', () {
        expect('2507881234567'.isPhoneNumber(), isFalse);
      });

      test('should return false for letters', () {
        expect('250788ABCDEF'.isPhoneNumber(), isFalse);
      });

      test('should return false for empty string', () {
        expect(''.isPhoneNumber(), isFalse);
      });

      test('should return false for wrong country code', () {
        expect('254788123456'.isPhoneNumber(), isFalse);
      });
    });

    group('truncate', () {
      test('should truncate long string', () {
        final text = 'This is a very long string that needs truncation';
        expect(text.truncate(10), equals('This is a ...'));
      });

      test('should not truncate short string', () {
        final text = 'Short';
        expect(text.truncate(10), equals('Short'));
      });

      test('should handle exact length', () {
        final text = 'Exact size';
        expect(text.truncate(10), equals('Exact size'));
      });

      test('should handle empty string', () {
        expect(''.truncate(10), equals(''));
      });

      test('should handle zero length', () {
        expect('Hello'.truncate(0), equals('...'));
      });

      test('should handle single character', () {
        expect('Hello World'.truncate(1), equals('H...'));
      });

      test('should preserve exactly maxLength characters', () {
        final text = 'Hello World';
        expect(text.truncate(5), equals('Hello...'));
      });
    });
  });
}

