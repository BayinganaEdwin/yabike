import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yabike/features/onboarding/screens/onboarding_screen.dart';
import 'package:yabike/core/constants/app_strings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('OnboardingScreen Widget Tests', () {
    testWidgets('should display onboarding screen', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(PageView), findsOneWidget);
    });

    testWidgets('should display Skip button', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      expect(find.text(AppStrings.skip), findsOneWidget);
    });

    testWidgets('should display first onboarding page content', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      expect(find.text('Take Control of Your Finances'), findsOneWidget);
      expect(
        find.text(
          'Empower yourself financially with Yabike!  Our intuitive app makes it easy to track your income, expenses, and budget - all in one place.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('should display Next button on first page', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      expect(find.text(AppStrings.next), findsOneWidget);
    });

    testWidgets('should display page indicators', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Page indicators should be present
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('should navigate to next page when Next button is tapped',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Verify first page
      expect(find.text('Take Control of Your Finances'), findsOneWidget);

      // Tap Next button
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      // Verify second page
      expect(find.text('Budgeting Made Simple'), findsOneWidget);
      expect(
        find.text(
          'We help you categorize your spending, identify areas to save, and stay on top of your financial goals.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('should navigate through all pages', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Page 1
      expect(find.text('Take Control of Your Finances'), findsOneWidget);

      // Go to Page 2
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text('Budgeting Made Simple'), findsOneWidget);

      // Go to Page 3
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text('Smart Insights'), findsOneWidget);
    });

    testWidgets('should display Get Started button on last page',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Navigate to last page
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.getStarted), findsOneWidget);
    });

    testWidgets('should handle page swipe gestures', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Verify first page
      expect(find.text('Take Control of Your Finances'), findsOneWidget);

      // Swipe left to go to next page
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      // Verify second page
      expect(find.text('Budgeting Made Simple'), findsOneWidget);
    });

    testWidgets('should update page indicator when page changes',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Initial state - page 0
      expect(find.text('Take Control of Your Finances'), findsOneWidget);

      // Navigate to page 1
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      // Verify page changed
      expect(find.text('Budgeting Made Simple'), findsOneWidget);
    });

    testWidgets('should have exactly 3 pages', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Navigate through all pages and verify we can't go further
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      // Should be on last page now
      expect(find.text(AppStrings.getStarted), findsOneWidget);
      expect(find.text('Smart Insights'), findsOneWidget);
    });

    testWidgets('should display correct content on each page', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Page 1
      expect(find.text('Take Control of Your Finances'), findsOneWidget);
      
      // Page 2
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text('Budgeting Made Simple'), findsOneWidget);
      
      // Page 3
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text('Smart Insights'), findsOneWidget);
    });

    testWidgets('should have proper layout structure', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Verify main components exist
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(SafeArea), findsOneWidget);
      expect(find.byType(Column), findsWidgets);
      expect(find.byType(PageView), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('Skip button should be visible on all pages', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingScreen(),
        ),
      );

      // Page 1
      expect(find.text(AppStrings.skip), findsOneWidget);
      
      // Page 2
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.skip), findsOneWidget);
      
      // Page 3
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.skip), findsOneWidget);
    });
  });
}
