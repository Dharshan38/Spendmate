import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import 'spendmate_store.dart';

class UpiPaymentAppInfo {
  final String id;
  final String name;
  final String packageName;
  final Color brandColor;
  final IconData icon;

  const UpiPaymentAppInfo({
    required this.id,
    required this.name,
    required this.packageName,
    required this.brandColor,
    required this.icon,
  });
}

class UpiPaymentRequest {
  final String payeeVpa;
  final String payeeName;
  final double amount;
  final String note;
  final String category;

  UpiPaymentRequest({
    required this.payeeVpa,
    required this.payeeName,
    required this.amount,
    this.note = 'SpendMate Expense',
    this.category = 'Shopping',
  });

  /// Build standard NPCI-compliant UPI Intent URI
  Uri toUri({String? specificPackage}) {
    final queryParameters = <String, String>{
      'pa': payeeVpa.trim(),
      'pn': payeeName.trim(),
      'am': amount.toStringAsFixed(2),
      'cu': 'INR',
      'tn': note.trim().isEmpty ? 'SpendMate Expense' : note.trim(),
    };

    return Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: queryParameters,
    );
  }
}

class UpiPaymentService {
  static final List<UpiPaymentAppInfo> popularApps = [
    const UpiPaymentAppInfo(
      id: 'any',
      name: 'Any UPI App',
      packageName: '',
      brandColor: Color(0xFF0D9488),
      icon: Icons.account_balance_wallet_outlined,
    ),
    const UpiPaymentAppInfo(
      id: 'gpay',
      name: 'Google Pay',
      packageName: 'com.google.android.apps.nbu.paisa.user',
      brandColor: Color(0xFF4285F4),
      icon: Icons.g_mobiledata,
    ),
    const UpiPaymentAppInfo(
      id: 'phonepe',
      name: 'PhonePe',
      packageName: 'com.phonepe.app',
      brandColor: Color(0xFF5F259F),
      icon: Icons.phone_android,
    ),
    const UpiPaymentAppInfo(
      id: 'paytm',
      name: 'Paytm UPI',
      packageName: 'net.one97.paytm',
      brandColor: Color(0xFF00BAF2),
      icon: Icons.payment,
    ),
    const UpiPaymentAppInfo(
      id: 'bhim',
      name: 'BHIM UPI',
      packageName: 'in.org.npci.upiapp',
      brandColor: Color(0xFF00796B),
      icon: Icons.verified_user_outlined,
    ),
  ];

  /// Initiates payment by invoking the UPI Intent URI across installed payment apps
  static Future<bool> initiatePayment(
    UpiPaymentRequest request, {
    UpiPaymentAppInfo? selectedApp,
  }) async {
    final uri = request.toUri();
    debugPrint('[UpiPaymentService] Launching UPI URI: $uri');

    try {
      final canLaunch = await canLaunchUrl(uri);
      if (!canLaunch) {
        debugPrint('[UpiPaymentService] canLaunchUrl returned false, attempting launchUrl directly...');
      }

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      return launched;
    } catch (e) {
      debugPrint('[UpiPaymentService] Failed to launch UPI: $e');
      return false;
    }
  }

  /// Automatically creates and saves the corresponding Expense in SpendMate
  static Expense recordUpiExpense(UpiPaymentRequest request, {String? appName}) {
    String icon = 'receipt';
    if (request.category.contains('Food')) {
      icon = 'restaurant';
    } else if (request.category.contains('Transit')) {
      icon = 'directions_bus';
    } else if (request.category.contains('College')) {
      icon = 'menu_book';
    } else if (request.category.contains('Shopping')) {
      icon = 'shopping_bag';
    } else if (request.category.contains('Bills')) {
      icon = 'bolt';
    }

    final bankName = appName != null ? '$appName UPI' : 'UPI Payment';

    final expense = Expense(
      id: 'SM-${DateTime.now().millisecondsSinceEpoch % 100000}',
      title: request.payeeName.isEmpty ? 'UPI Transfer' : request.payeeName,
      amount: request.amount,
      category: request.category,
      date: 'Today, Just now',
      group: 'TODAY',
      method: 'UPI',
      bank: bankName,
      icon: icon,
    );

    SpendMateStore.instance.addExpense(expense);
    return expense;
  }
}
