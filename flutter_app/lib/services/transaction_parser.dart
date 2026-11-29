import '../models/models.dart';

class ParsedTransaction {
  final double amount;
  final String title;
  final String category;
  final String method;
  final String bank;
  final bool isDebit;
  final String originalText;

  ParsedTransaction({
    required this.amount,
    required this.title,
    required this.category,
    required this.method,
    required this.bank,
    required this.isDebit,
    required this.originalText,
  });
}

class TransactionParser {
  /// Parses standard Indian bank and UPI SMS notifications (HDFC, SBI, ICICI, Axis, GPay, PhonePe, Paytm, etc.)
  static ParsedTransaction? parseSms(String text) {
    if (text.trim().isEmpty) return null;

    final lower = text.toLowerCase();

    // 1. Detect Amount (e.g., Rs. 250, INR 450.50, Rs 1,200)
    final amountRegex = RegExp(r'(?:rs\.?|inr)\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false);
    final amountMatch = amountRegex.firstMatch(text);
    if (amountMatch == null) return null;

    final amountStr = amountMatch.group(1)?.replaceAll(',', '') ?? '0';
    final amount = double.tryParse(amountStr) ?? 0.0;
    if (amount <= 0) return null;

    // 2. Detect Debit vs Credit
    final isDebit = lower.contains('debited') ||
        lower.contains('sent') ||
        lower.contains('paid') ||
        lower.contains('spent') ||
        lower.contains('txn') ||
        !lower.contains('credited');

    // 3. Detect Bank / Source
    String bank = 'Primary Account';
    if (lower.contains('sbi') || lower.contains('state bank')) {
      bank = 'State Bank of India';
    } else if (lower.contains('hdfc')) {
      bank = 'HDFC Bank';
    } else if (lower.contains('icici')) {
      bank = 'ICICI Bank';
    } else if (lower.contains('axis')) {
      bank = 'Axis Bank';
    } else if (lower.contains('kotak')) {
      bank = 'Kotak Bank';
    } else if (lower.contains('paytm')) {
      bank = 'Paytm Payments Bank';
    } else if (lower.contains('gpay') || lower.contains('google pay')) {
      bank = 'Google Pay UPI';
    } else if (lower.contains('phonepe')) {
      bank = 'PhonePe UPI';
    }

    // 4. Detect Payment Method
    String method = 'UPI';
    if (lower.contains('upi') || lower.contains('vpa') || lower.contains('gpay') || lower.contains('phonepe')) {
      method = 'UPI';
    } else if (lower.contains('card') || lower.contains('visa') || lower.contains('mastercard')) {
      method = 'Card';
    } else if (lower.contains('atm') || lower.contains('cash')) {
      method = 'Cash';
    } else if (lower.contains('neft') || lower.contains('rtgs') || lower.contains('imps')) {
      method = 'Net Banking';
    }

    // 5. Detect Payee / Merchant
    String merchant = 'Store Purchase';
    final toRegex = RegExp(r'(?:to|at|vpa|info)\s+([A-Za-z0-9\s._&]+?)(?:\s+on|\s+ref|\s+avail|\s+bal|\.|$)', caseSensitive: false);
    final toMatch = toRegex.firstMatch(text);
    if (toMatch != null) {
      final rawName = toMatch.group(1)?.trim() ?? '';
      if (rawName.length > 2 && rawName.length < 35 && !rawName.toLowerCase().startsWith('rs')) {
        merchant = rawName;
      }
    }

    // 6. Intelligent Category Mapping based on Merchant keywords
    String category = 'Shopping';
    final merchantLower = merchant.toLowerCase() + ' ' + lower;

    if (merchantLower.contains('swiggy') ||
        merchantLower.contains('zomato') ||
        merchantLower.contains('canteen') ||
        merchantLower.contains('restaurant') ||
        merchantLower.contains('cafe') ||
        merchantLower.contains('starbucks') ||
        merchantLower.contains('food') ||
        merchantLower.contains('mcdonald') ||
        merchantLower.contains('dominos') ||
        merchantLower.contains('chai') ||
        merchantLower.contains('dining')) {
      category = 'Food & Canteen';
    } else if (merchantLower.contains('uber') ||
        merchantLower.contains('ola') ||
        merchantLower.contains('metro') ||
        merchantLower.contains('bus') ||
        merchantLower.contains('rapido') ||
        merchantLower.contains('fuel') ||
        merchantLower.contains('petrol') ||
        merchantLower.contains('transit')) {
      category = 'Transit & Metro';
    } else if (merchantLower.contains('books') ||
        merchantLower.contains('stationery') ||
        merchantLower.contains('print') ||
        merchantLower.contains('xerox') ||
        merchantLower.contains('college') ||
        merchantLower.contains('tuition') ||
        merchantLower.contains('course')) {
      category = 'College & Prints';
    } else if (merchantLower.contains('recharge') ||
        merchantLower.contains('jio') ||
        merchantLower.contains('airtel') ||
        merchantLower.contains('electricity') ||
        merchantLower.contains('bescom') ||
        merchantLower.contains('wifi') ||
        merchantLower.contains('broadband') ||
        merchantLower.contains('bill')) {
      category = 'Bills & Utility';
    } else if (merchantLower.contains('amazon') ||
        merchantLower.contains('flipkart') ||
        merchantLower.contains('myntra') ||
        merchantLower.contains('mart') ||
        merchantLower.contains('supermarket') ||
        merchantLower.contains('blinkit') ||
        merchantLower.contains('zepto') ||
        merchantLower.contains('instamart')) {
      category = 'Shopping';
    }

    return ParsedTransaction(
      amount: amount,
      title: merchant,
      category: category,
      method: method,
      bank: bank,
      isDebit: isDebit,
      originalText: text,
    );
  }

  /// Converts a parsed transaction into an Expense model
  static Expense toExpense(ParsedTransaction parsed) {
    String icon = 'receipt';
    if (parsed.category.contains('Food')) {
      icon = 'restaurant';
    } else if (parsed.category.contains('Transit')) {
      icon = 'directions_bus';
    } else if (parsed.category.contains('College')) {
      icon = 'menu_book';
    } else if (parsed.category.contains('Shopping')) {
      icon = 'shopping_bag';
    } else if (parsed.category.contains('Bills')) {
      icon = 'bolt';
    }

    return Expense(
      id: 'SM-${DateTime.now().millisecondsSinceEpoch % 100000}',
      title: parsed.title,
      amount: parsed.amount,
      category: parsed.category,
      date: 'Just now (Auto-detected)',
      group: 'TODAY',
      method: parsed.method,
      bank: parsed.bank,
      icon: icon,
    );
  }
}
