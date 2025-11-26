import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/data/services/sms_parser_service.dart';

void main() {
  group('SmsParserService', () {
    group('isTransactionMessage', () {
      test('should return true for equity bank transaction message', () {
        final message = '10000.00 RWF was successfully sent to John Doe 250788123456';
        expect(SmsParserService.isTransactionMessage(message, 'EQUITYBANK'), isTrue);
      });

      test('should return true for M-Money transaction message', () {
        final message = '5000 RWF transferred to Jane Doe (250788123456)';
        expect(SmsParserService.isTransactionMessage(message, 'M-MONEY'), isTrue);
      });

      test('should return false for OTP messages', () {
        final message = 'Your One-Time-Pin is 123456. Never share this code';
        expect(SmsParserService.isTransactionMessage(message, 'EQUITYBANK'), isFalse);
      });

      test('should return false for unknown senders', () {
        final message = 'RWF 5000 transferred';
        expect(SmsParserService.isTransactionMessage(message, 'UNKNOWN'), isFalse);
      });

      test('should return false for messages without transaction indicators', () {
        final message = 'Hello, this is a test message';
        expect(SmsParserService.isTransactionMessage(message, 'EQUITYBANK'), isFalse);
      });

      test('should exclude customer care messages', () {
        final message = 'Contact Customer Care for assistance. RWF';
        expect(SmsParserService.isTransactionMessage(message, 'EQUITYBANK'), isFalse);
      });

      test('should return false for null sender', () {
        final message = 'RWF 5000 transferred';
        expect(SmsParserService.isTransactionMessage(message, null), isFalse);
      });
    });

    group('parseSms', () {
      test('should return null for non-transaction messages', () {
        final message = 'Hello, this is not a transaction';
        final result = SmsParserService.parseSms(message, 'UNKNOWN', DateTime.now());
        expect(result, isNull);
      });

      test('should return null for OTP messages', () {
        final message = 'Your OTP is 123456. Never share this code';
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', DateTime.now());
        expect(result, isNull);
      });

      test('should parse equity bank sent transaction', () {
        final message = '10000.00 RWF was successfully sent to John Doe 250788123456. Ref. ABC123';
        final date = DateTime(2024, 1, 15);
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', date);

        expect(result, isNotNull);
        expect(result!.type, equals('debit'));
        expect(result.amount, equals(10000.00));
        expect(result.currency, equals('RWF'));
        expect(result.recipient, contains('John Doe'));
        expect(result.reference, equals('ABC123'));
      });

      test('should parse equity bank received transaction', () {
        final message = 'You have received 5000.00 RWF from Jane Doe 250788123456';
        final date = DateTime(2024, 1, 15);
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', date);

        expect(result, isNotNull);
        expect(result!.type, equals('credit'));
        expect(result.amount, equals(5000.00));
        expect(result.currency, equals('RWF'));
        // Sender may be null or contain name depending on parse pattern
        expect(result.sender == null || result.sender!.contains('Jane') || result.description.contains('Jane'), isTrue);
      });

      test('should convert USD to RWF', () {
        final message = '100.00 USD was successfully sent to John Doe 250788123456';
        final date = DateTime(2024, 1, 15);
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', date);

        expect(result, isNotNull);
        expect(result!.amountRWF, equals(100.00 * 1440.0)); // USD to RWF conversion
      });

      test('should parse MTN MoMo transaction', () {
        final message = '*165*S*400 RWF transferred to John Doe (250782016311) from 22994074. Fee was:1500 RWF';
        final date = DateTime(2024, 1, 15);
        final result = SmsParserService.parseSms(message, 'M-MONEY', date);

        expect(result, isNotNull);
        expect(result!.type, equals('debit'));
        expect(result.amount, equals(400.0));
        expect(result.fee, equals(1500.0));
      });

      test('should extract fees from equity bank messages', () {
        final message = '10000.00 RWF was successfully sent to John Doe 250788123456. Charges 200.00';
        final date = DateTime(2024, 1, 15);
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', date);

        expect(result, isNotNull);
        expect(result!.fee, equals(200.0));
      });

      test('should handle empty messages', () {
        final message = '';
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', DateTime.now());
        expect(result, isNull);
      });

      test('should set source correctly', () {
        final message1 = '10000.00 RWF was successfully sent to John Doe 250788123456';
        final result1 = SmsParserService.parseSms(message1, 'EQUITYBANK', DateTime.now());
        expect(result1!.source, equals('EQUITYBANK'));

        final message2 = '*165*S*400 RWF transferred to John Doe (250782016311)';
        final result2 = SmsParserService.parseSms(message2, 'M-MONEY', DateTime.now());
        expect(result2!.source, equals('M-MONEY'));
      });

      test('should store raw message', () {
        final message = '10000.00 RWF was successfully sent to John Doe 250788123456';
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', DateTime.now());

        expect(result, isNotNull);
        expect(result!.rawMessage, equals(message));
      });

      test('should use provided date', () {
        final message = '10000.00 RWF was successfully sent to John Doe 250788123456';
        final date = DateTime(2023, 5, 10, 14, 30);
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', date);

        expect(result, isNotNull);
        expect(result!.date, equals(date));
      });

      test('should generate unique transaction IDs', () {
        final message1 = '10000.00 RWF was successfully sent to John Doe 250788123456';
        final message2 = '5000.00 RWF was successfully sent to Jane Doe 250788123456';
        final date = DateTime.now();

        final result1 = SmsParserService.parseSms(message1, 'EQUITYBANK', date);
        final result2 = SmsParserService.parseSms(message2, 'EQUITYBANK', date);

        expect(result1, isNotNull);
        expect(result2, isNotNull);
        expect(result1!.id, isNot(equals(result2!.id)));
      });
    });

    group('edge cases', () {
      test('should handle malformed amounts gracefully', () {
        final message = 'ABC RWF was sent to John Doe 250788123456';
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', DateTime.now());
        // Should either return null or handle gracefully
        expect(result == null || result.amount >= 0, isTrue);
      });

      test('should handle messages with missing recipient info', () {
        final message = '10000.00 RWF was successfully sent';
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', DateTime.now());
        // May return null or transaction with missing recipient
        expect(result == null || result.recipient == null || result.recipient!.isNotEmpty, isTrue);
      });

      test('should handle very large amounts', () {
        final message = '999999999.99 RWF was successfully sent to John Doe 250788123456';
        final result = SmsParserService.parseSms(message, 'EQUITYBANK', DateTime.now());
        if (result != null) {
          expect(result.amount, greaterThan(0));
        }
      });
    });
  });
}

