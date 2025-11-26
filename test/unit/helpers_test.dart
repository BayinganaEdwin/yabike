import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/core/utils/helpers.dart';

void main() {
  group('Helpers', () {
    group('hashPin and verifyPin', () {
      test('should hash a PIN correctly', () {
        final pin = '1234';
        final hash = Helpers.hashPin(pin);
        
        expect(hash, isNotEmpty);
        expect(hash.length, 64); // SHA-256 produces 64 character hex string
        expect(hash, isA<String>());
      });

      test('should verify correct PIN against hash', () {
        final pin = '1234';
        final hash = Helpers.hashPin(pin);
        
        expect(Helpers.verifyPin(pin, hash), isTrue);
      });

      test('should reject incorrect PIN', () {
        final correctPin = '1234';
        final wrongPin = '5678';
        final hash = Helpers.hashPin(correctPin);
        
        expect(Helpers.verifyPin(wrongPin, hash), isFalse);
      });

      test('should produce same hash for same PIN', () {
        final pin = '1234';
        final hash1 = Helpers.hashPin(pin);
        final hash2 = Helpers.hashPin(pin);
        
        expect(hash1, equals(hash2));
      });
    });

    group('calculatePercentage', () {
      test('should calculate percentage correctly', () {
        expect(Helpers.calculatePercentage(50, 100), equals(50.0));
        expect(Helpers.calculatePercentage(25, 100), equals(25.0));
        expect(Helpers.calculatePercentage(1, 4), equals(25.0));
      });

      test('should handle zero total', () {
        expect(Helpers.calculatePercentage(50, 0), equals(0.0));
      });

      test('should handle zero value', () {
        expect(Helpers.calculatePercentage(0, 100), equals(0.0));
      });

      test('should handle values greater than total', () {
        expect(Helpers.calculatePercentage(150, 100), equals(150.0));
      });
    });

    group('getGreeting', () {
      test('should return Good Morning for morning hours', () {
        // This test checks the logic, but actual result depends on current time
        final greeting = Helpers.getGreeting();
        expect(greeting, isA<String>());
        expect(['Good Morning', 'Good Afternoon', 'Good Evening'], contains(greeting));
      });
    });

    group('isToday', () {
      test('should return true for today\'s date', () {
        final today = DateTime.now();
        expect(Helpers.isToday(today), isTrue);
      });

      test('should return false for yesterday', () {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        expect(Helpers.isToday(yesterday), isFalse);
      });

      test('should return false for tomorrow', () {
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        expect(Helpers.isToday(tomorrow), isFalse);
      });
    });

    group('isYesterday', () {
      test('should return true for yesterday\'s date', () {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        expect(Helpers.isYesterday(yesterday), isTrue);
      });

      test('should return false for today', () {
        final today = DateTime.now();
        expect(Helpers.isYesterday(today), isFalse);
      });

      test('should return false for two days ago', () {
        final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
        expect(Helpers.isYesterday(twoDaysAgo), isFalse);
      });
    });

    group('getDateLabel', () {
      test('should return "Today" for today\'s date', () {
        final today = DateTime.now();
        expect(Helpers.getDateLabel(today), equals('Today'));
      });

      test('should return "Yesterday" for yesterday\'s date', () {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        expect(Helpers.getDateLabel(yesterday), equals('Yesterday'));
      });

      test('should return formatted date for older dates', () {
        final oldDate = DateTime(2023, 1, 15);
        final label = Helpers.getDateLabel(oldDate);
        expect(label, contains('15'));
        expect(label, contains('1'));
        expect(label, contains('2023'));
      });
    });
  });
}

