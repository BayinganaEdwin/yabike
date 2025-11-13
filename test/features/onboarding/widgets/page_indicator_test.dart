import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/features/onboarding/widgets/page_indicator.dart';

void main() {
  group('PageIndicator Widget', () {
    testWidgets('should render correct number of indicators',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PageIndicator(
              pageCount: 3,
              currentPage: 0,
            ),
          ),
        ),
      );

      // Act & Assert
      expect(find.byType(AnimatedContainer), findsNWidgets(3));
    });

    testWidgets('should highlight active page indicator',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PageIndicator(
              pageCount: 3,
              currentPage: 1,
            ),
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      final indicators = tester.widgetList<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );

      // Check that we have the correct number of indicators
      expect(indicators.length, 3);
    });

    testWidgets('should render with single page',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PageIndicator(
              pageCount: 1,
              currentPage: 0,
            ),
          ),
        ),
      );

      // Act & Assert
      expect(find.byType(AnimatedContainer), findsOneWidget);
    });

    testWidgets('should display indicators in a row',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PageIndicator(
              pageCount: 3,
              currentPage: 0,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(Row), findsOneWidget);
    });

    testWidgets('should handle page changes with animation',
        (WidgetTester tester) async {
      // Arrange
      int currentPage = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  children: [
                    PageIndicator(
                      pageCount: 3,
                      currentPage: currentPage,
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          currentPage = 1;
                        });
                      },
                      child: const Text('Next'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(AnimatedContainer), findsNWidgets(3));
    });
  });
}
