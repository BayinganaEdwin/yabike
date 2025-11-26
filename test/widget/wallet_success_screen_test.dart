import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:yabike/features/wallet/screens/wallet_success_screen.dart';
import 'package:yabike/features/wallet/viewmodels/create_wallet_viewmodel.dart';
import 'package:yabike/data/models/currency_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CreateWalletViewModel mockViewModel;

  setUp(() {
    mockViewModel = CreateWalletViewModel();
    // Set up test data
    mockViewModel.setWalletName('Test Wallet');
    mockViewModel.setSelectedCurrency(Currencies.rwf);
    mockViewModel.setInitialBalance(50000.0);
  });

  Widget createTestWidget() {
    return MaterialApp(
      home: ChangeNotifierProvider<CreateWalletViewModel>.value(
        value: mockViewModel,
        child: const WalletSuccessScreen(),
      ),
    );
  }

  group('WalletSuccessScreen Widget Tests', () {
    testWidgets('should display success screen', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump(); // Trigger animation

      expect(find.byType(WalletSuccessScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('should display success icon', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('should display success title', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Wallet Created!'), findsOneWidget);
    });

    testWidgets('should display wallet name', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Wallet Name'), findsOneWidget);
      expect(find.text('Test Wallet'), findsOneWidget);
    });

    testWidgets('should display currency information', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Currency'), findsOneWidget);
      expect(find.text('RWF (FRw)'), findsOneWidget);
    });

    testWidgets('should display initial balance', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Initial Balance'), findsOneWidget);
      expect(find.text('FRw 50000.00'), findsOneWidget);
    });

    testWidgets('should display Go to Dashboard button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Go to Dashboard'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should display wallet details in a container', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Find the container with wallet details
      expect(find.byType(Container), findsWidgets);
      
      // All three detail rows should be present
      expect(find.text('Wallet Name'), findsOneWidget);
      expect(find.text('Currency'), findsOneWidget);
      expect(find.text('Initial Balance'), findsOneWidget);
    });

    testWidgets('should animate success icon', (tester) async {
      await tester.pumpWidget(createTestWidget());
      
      // Initial frame
      await tester.pump();
      
      // Animation frames
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 300));
      
      // Icon should still be visible after animation
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('should display different currency symbols correctly',
        (tester) async {
      // Test with USD
      mockViewModel.setSelectedCurrency(Currencies.usd);
      mockViewModel.setInitialBalance(100.0);

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('USD (\$)'), findsOneWidget);
      expect(find.text('\$ 100.00'), findsOneWidget);
    });

    testWidgets('should display EUR currency correctly', (tester) async {
      mockViewModel.setSelectedCurrency(Currencies.eur);
      mockViewModel.setInitialBalance(200.0);

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('EUR (€)'), findsOneWidget);
      expect(find.text('€ 200.00'), findsOneWidget);
    });

    testWidgets('should format large balance correctly', (tester) async {
      mockViewModel.setInitialBalance(1000000.0);

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('FRw 1000000.00'), findsOneWidget);
    });

    testWidgets('should format zero balance correctly', (tester) async {
      mockViewModel.setInitialBalance(0.0);

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('FRw 0.00'), findsOneWidget);
    });

    testWidgets('should have success icon with correct size', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      final icon = tester.widget<Icon>(find.byIcon(Icons.check_circle));
      expect(icon.size, equals(80.0));
    });

    testWidgets('should have spacer widgets for layout', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(Spacer), findsNWidgets(2));
    });

    testWidgets('button should be full width', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      final sizedBox = tester.widget<SizedBox>(
        find.ancestor(
          of: find.byType(ElevatedButton),
          matching: find.byType(SizedBox),
        ).first,
      );

      expect(sizedBox.width, equals(double.infinity));
    });

    testWidgets('should handle decimal balance values', (tester) async {
      mockViewModel.setInitialBalance(1234.56);

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('FRw 1234.56'), findsOneWidget);
    });

    testWidgets('should display all wallet detail labels', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify all labels are present
      expect(find.text('Wallet Name'), findsOneWidget);
      expect(find.text('Currency'), findsOneWidget);
      expect(find.text('Initial Balance'), findsOneWidget);
    });

    testWidgets('animation should complete within expected duration',
        (tester) async {
      await tester.pumpWidget(createTestWidget());
      
      // Start animation
      await tester.pump();
      
      // Animation duration is 600ms
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      
      // Icon should be fully visible
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });
  });
}
