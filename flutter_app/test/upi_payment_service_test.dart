import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spendmate/services/spendmate_store.dart';
import 'package:spendmate/services/upi_payment_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('UpiPaymentService Tests', () {
    test('Builds valid NPCI compliant UPI Intent URI', () {
      final req = UpiPaymentRequest(
        payeeVpa: 'canteen@upi',
        payeeName: 'Campus Canteen',
        amount: 250.0,
        note: 'Lunch with Friends',
        category: 'Food & Canteen',
      );

      final uri = req.toUri();

      expect(uri.scheme, 'upi');
      expect(uri.host, 'pay');
      expect(uri.queryParameters['pa'], 'canteen@upi');
      expect(uri.queryParameters['pn'], 'Campus Canteen');
      expect(uri.queryParameters['am'], '250.00');
      expect(uri.queryParameters['cu'], 'INR');
      expect(uri.queryParameters['tn'], 'Lunch with Friends');
    });

    test('Records UPI expense and updates SpendMateStore balance', () {
      final initialCount = SpendMateStore.instance.expenses.length;

      final req = UpiPaymentRequest(
        payeeVpa: 'swiggy@icici',
        payeeName: 'Swiggy',
        amount: 320.0,
        note: 'Dinner Delivery',
        category: 'Food & Canteen',
      );

      final exp = UpiPaymentService.recordUpiExpense(req, appName: 'Google Pay');

      expect(exp.title, 'Swiggy');
      expect(exp.amount, 320.0);
      expect(exp.method, 'UPI');
      expect(exp.bank, 'Google Pay UPI');
      expect(exp.category, 'Food & Canteen');
      expect(SpendMateStore.instance.expenses.length, initialCount + 1);
    });

    test('Auto-connects saved UPI ID and updates preferences', () async {
      final store = SpendMateStore.instance;

      await store.updateSavedUpiId('rahul.sharma@okaxis');
      expect(store.savedUpiId, 'rahul.sharma@okaxis');

      await store.rememberUpiId('flatmate@upi');
      expect(store.recentUpiIds.contains('flatmate@upi'), true);
    });
  });
}
