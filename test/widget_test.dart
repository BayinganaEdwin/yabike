import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yabike/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame
    await tester.runAsync(() async {
      await tester.pumpWidget(const YaBikeApp());
    });
    
    // Wait for any async operations to complete
    await tester.pump(const Duration(milliseconds: 100));
    
    // Verify the app builds without crashing
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
