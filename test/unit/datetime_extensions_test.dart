import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/shared/extensions/datetime_extensions.dart';

void main() {
  group('DateTimeExtensions', () {
    group('isToday', () {
      test('should return true for current date', () {
        final now = DateTime.now();

        expect(now.isToday, isTrue);
      });

      test('should return false for yesterday', () {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));

        expect(yesterday.isToday, isFalse);
      });

      test('should return false for tomorrow', () {
        final tomorrow = DateTime.now().add(const Duration(days: 1));

        expect(tomorrow.isToday, isFalse);
      });

      test('should return true regardless of time', () {
        final morning = DateTime(DateTime.now().year, DateTime.now().month,
            DateTime.now().day, 6, 0);
        final evening = DateTime(DateTime.now().year, DateTime.now().month,
            DateTime.now().day, 22, 30);

        expect(morning.isToday, isTrue);
        expect(evening.isToday, isTrue);
      });
    });

    group('isYesterday', () {
      test('should return true for yesterday\'s date', () {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));

        expect(yesterday.isYesterday, isTrue);
      });

      test('should return false for today', () {
        final today = DateTime.now();

        expect(today.isYesterday, isFalse);
      });

      test('should return false for two days ago', () {
        final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));

        expect(twoDaysAgo.isYesterday, isFalse);
      });

      test('should return true regardless of time', () {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        final yesterdayMorning =
            DateTime(yesterday.year, yesterday.month, yesterday.day, 8, 0);
        final yesterdayEvening =
            DateTime(yesterday.year, yesterday.month, yesterday.day, 20, 0);

        expect(yesterdayMorning.isYesterday, isTrue);
        expect(yesterdayEvening.isYesterday, isTrue);
      });
    });

    group('dateLabel', () {
      test('should return "Today" for today\'s date', () {
        final today = DateTime.now();

        expect(today.dateLabel, equals('Today'));
      });

      test('should return "Yesterday" for yesterday\'s date', () {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));

        expect(yesterday.dateLabel, equals('Yesterday'));
      });

      test('should return formatted date for older dates', () {
        final date = DateTime(2024, 1, 15);

        expect(date.dateLabel, equals('15/1/2024'));
      });

      test('should return formatted date for future dates', () {
        final date = DateTime(2025, 12, 25);

        expect(date.dateLabel, equals('25/12/2025'));
      });
    });

    group('relativeTime', () {
      test('should return "Just now" for recent times', () {
        final now = DateTime.now();
        final recent = now.subtract(const Duration(seconds: 30));

        expect(recent.relativeTime, equals('Just now'));
      });

      test('should return minutes ago', () {
        final fiveMinutesAgo = DateTime.now().subtract(const Duration(minutes: 5));

        expect(fiveMinutesAgo.relativeTime, equals('5m ago'));
      });

      test('should return hours ago', () {
        final twoHoursAgo = DateTime.now().subtract(const Duration(hours: 2));

        expect(twoHoursAgo.relativeTime, equals('2h ago'));
      });

      test('should return days ago', () {
        final threeDaysAgo = DateTime.now().subtract(const Duration(days: 3));

        expect(threeDaysAgo.relativeTime, equals('3d ago'));
      });

      test('should return weeks ago', () {
        final twoWeeksAgo = DateTime.now().subtract(const Duration(days: 14));

        expect(twoWeeksAgo.relativeTime, equals('2w ago'));
      });

      test('should return months ago', () {
        final twoMonthsAgo = DateTime.now().subtract(const Duration(days: 60));

        expect(twoMonthsAgo.relativeTime, equals('2mo ago'));
      });

      test('should return years ago', () {
        final oneYearAgo = DateTime.now().subtract(const Duration(days: 365));

        expect(oneYearAgo.relativeTime, equals('1y ago'));
      });
    });

    group('isInCurrentMonth', () {
      test('should return true for current month', () {
        final now = DateTime.now();

        expect(now.isInCurrentMonth, isTrue);
      });

      test('should return false for last month', () {
        final lastMonth = DateTime.now().subtract(const Duration(days: 35));

        expect(lastMonth.isInCurrentMonth, isFalse);
      });

      test('should return false for next month', () {
        final nextMonth = DateTime.now().add(const Duration(days: 35));

        expect(nextMonth.isInCurrentMonth, isFalse);
      });

      test('should return true for first day of current month', () {
        final now = DateTime.now();
        final firstDay = DateTime(now.year, now.month, 1);

        expect(firstDay.isInCurrentMonth, isTrue);
      });

      test('should return true for last day of current month', () {
        final now = DateTime.now();
        final lastDay = DateTime(now.year, now.month + 1, 0);

        expect(lastDay.isInCurrentMonth, isTrue);
      });
    });

    group('startOfDay', () {
      test('should return midnight of the date', () {
        final date = DateTime(2024, 6, 15, 14, 30, 45);

        final start = date.startOfDay;

        expect(start.year, equals(2024));
        expect(start.month, equals(6));
        expect(start.day, equals(15));
        expect(start.hour, equals(0));
        expect(start.minute, equals(0));
        expect(start.second, equals(0));
      });

      test('should not change if already at start of day', () {
        final date = DateTime(2024, 6, 15, 0, 0, 0);

        final start = date.startOfDay;

        expect(start, equals(date));
      });
    });

    group('endOfDay', () {
      test('should return last second of the date', () {
        final date = DateTime(2024, 6, 15, 10, 30, 45);

        final end = date.endOfDay;

        expect(end.year, equals(2024));
        expect(end.month, equals(6));
        expect(end.day, equals(15));
        expect(end.hour, equals(23));
        expect(end.minute, equals(59));
        expect(end.second, equals(59));
      });

      test('should change time even if already at end of day', () {
        final date = DateTime(2024, 6, 15, 23, 59, 59);

        final end = date.endOfDay;

        expect(end, equals(date));
      });
    });
  });
}

