import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spendmate/main.dart';
import 'package:spendmate/screens/goals_screen.dart';
import 'package:spendmate/screens/home_screen.dart';
import 'package:spendmate/widgets/scan_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('SpendMate smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SpendMateApp());
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.byType(SpendMateApp), findsOneWidget);
  });

  testWidgets('HomeScreen has Scan button and removes Ledger and Budget buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Scan button is present
    expect(find.text('Scan'), findsOneWidget);
    expect(find.byIcon(Icons.qr_code_scanner), findsOneWidget);

    // Verify Ledger and Budget buttons in the quick actions are removed
    expect(find.text('Ledger'), findsNothing);

    // Tap Scan button to open ScanSheet
    await tester.tap(find.text('Scan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify ScanSheet opened
    expect(find.byType(ScanSheet), findsOneWidget);
    expect(find.text('SpendMate Scanner'), findsOneWidget);
    expect(find.text('Scan any UPI QR code with Camera'), findsOneWidget);
    expect(find.text('Scan Bill / Receipt'), findsNothing);
  });

  testWidgets('GoalsScreen Active Pots has Remove and Remove Money options', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: GoalsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Active Pots header
    expect(find.text('Active Pots'), findsOneWidget);

    // Verify Remove Pot and Remove Money buttons are present on active pots
    expect(find.text('Remove'), findsWidgets);
    expect(find.text('Remove Money'), findsWidgets);

    // Tap Remove Money on first pot
    await tester.tap(find.text('Remove Money').first);
    await tester.pumpAndSettle();

    // Verify Remove Money modal is shown
    expect(find.text('Remove Money from Pot'), findsOneWidget);
    expect(find.text('Amount to Remove (₹)'), findsOneWidget);

    // Close modal
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    // Tap Remove Pot on first pot
    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();

    // Verify confirmation dialog
    expect(find.text('Remove Pot?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Verify tapping 'Limits' tab switches to Limits view
    await tester.tap(find.text('Limits'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly Budget Ceiling'), findsOneWidget);
    expect(find.text('Category Spending Limits'), findsOneWidget);

    // Verify tapping 'Bills' tab switches to Bills view
    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.text('Pending Bills This Month'), findsOneWidget);
    expect(find.text('Airtel Xstream Fiber WiFi'), findsOneWidget);

    // Tap Mark Paid on the first bill and verify it is removed from the view
    await tester.tap(find.text('Mark Paid').first);
    await tester.pumpAndSettle();

    // Verify the bill is removed and SnackBar confirms removal
    expect(find.text('Airtel Xstream Fiber WiFi'), findsNothing);
    expect(find.textContaining('Paid & removed'), findsOneWidget);
    expect(find.text('UNDO'), findsOneWidget);

    // Tap UNDO and verify the bill is restored
    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.text('Airtel Xstream Fiber WiFi'), findsOneWidget);

    // Verify tapping 'Savings Goals' tab switches back
    await tester.tap(find.text('Savings Goals'));
    await tester.pumpAndSettle();
    expect(find.text('Active Pots'), findsOneWidget);
  });
}

