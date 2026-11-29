/**
 * Real-time Transaction Processor for SpendMate
 * Extracts amount, merchant, method, bank, and categorizes via AI/NLP rules.
 */

class TransactionProcessor {
  /**
   * Process raw SMS or transaction payload
   */
  static processRawText(rawText) {
    if (!rawText || typeof rawText !== 'string') {
      throw new Error('Invalid raw transaction text');
    }

    const text = rawText.trim();
    const lower = text.toLowerCase();

    // 1. Amount Extraction (e.g., Rs. 250, INR 450.50, Rs 1,200.00)
    const amountRegex = /(?:rs\.?|inr)\s*([\d,]+(?:\.\d{1,2})?)/i;
    const amountMatch = text.match(amountRegex);
    if (!amountMatch) {
      throw new Error('No monetary transaction amount detected in the text');
    }

    const amountStr = amountMatch[1].replace(/,/g, '');
    const amount = parseFloat(amountStr);
    if (isNaN(amount) || amount <= 0) {
      throw new Error('Parsed amount is invalid');
    }

    // 2. Debit vs Credit
    const isDebit = lower.includes('debited') ||
      lower.includes('sent') ||
      lower.includes('paid') ||
      lower.includes('spent') ||
      lower.includes('txn') ||
      !lower.includes('credited');

    // 3. Bank / Source Detection
    let bank = 'Primary Account';
    if (lower.includes('sbi') || lower.includes('state bank')) {
      bank = 'State Bank of India';
    } else if (lower.includes('hdfc')) {
      bank = 'HDFC Bank';
    } else if (lower.includes('icici')) {
      bank = 'ICICI Bank';
    } else if (lower.includes('axis')) {
      bank = 'Axis Bank';
    } else if (lower.includes('kotak')) {
      bank = 'Kotak Bank';
    } else if (lower.includes('paytm')) {
      bank = 'Paytm Payments Bank';
    } else if (lower.includes('gpay') || lower.includes('google pay')) {
      bank = 'Google Pay UPI';
    } else if (lower.includes('phonepe')) {
      bank = 'PhonePe UPI';
    }

    // 4. Payment Method
    let method = 'UPI';
    if (lower.includes('upi') || lower.includes('vpa') || lower.includes('gpay') || lower.includes('phonepe')) {
      method = 'UPI';
    } else if (lower.includes('card') || lower.includes('visa') || lower.includes('mastercard')) {
      method = 'Card';
    } else if (lower.includes('atm') || lower.includes('cash')) {
      method = 'Cash';
    } else if (lower.includes('neft') || lower.includes('rtgs') || lower.includes('imps')) {
      method = 'Net Banking';
    }

    // 5. Merchant Extraction
    let merchant = 'Store Purchase';
    const knownMerchants = [
      'Swiggy', 'Zomato', 'Starbucks', "McDonald's", 'Dominos', 'KFC', 'Burger King',
      'Uber', 'Ola', 'Rapido', 'Namma Metro', 'Blinkit', 'Zepto', 'Instamart',
      'Amazon', 'Flipkart', 'Myntra', 'Nykaa', 'BookMyShow', 'Airtel', 'Jio', 'Bescom',
      'Chai Point', 'Canteen', 'Campus Store', 'Cafeteria', 'DMart'
    ];
    for (const km of knownMerchants) {
      if (lower.includes(km.toLowerCase())) {
        merchant = km;
        break;
      }
    }

    if (merchant === 'Store Purchase') {
      const toRegex = /(?:paid to|spent on|transferred to|to|at|vpa|info)\s+([A-Za-z0-9\s._&]+?)(?:\s+via|\s+using|\s+on|\s+ref|\s+avail|\s+bal|\.|$)/i;
      const toMatch = text.match(toRegex);
      if (toMatch && toMatch[1]) {
        const candidate = toMatch[1].trim();
        if (candidate.length > 2 && candidate.length < 35 && !candidate.toLowerCase().startsWith('rs')) {
          merchant = candidate;
        }
      }
    }

    // 6. Category Mapping
    let category = 'Shopping';
    let icon = 'shopping_bag';
    const merchantLower = merchant.toLowerCase() + ' ' + lower;

    if (
      merchantLower.includes('swiggy') ||
      merchantLower.includes('zomato') ||
      merchantLower.includes('canteen') ||
      merchantLower.includes('restaurant') ||
      merchantLower.includes('cafe') ||
      merchantLower.includes('starbucks') ||
      merchantLower.includes('food') ||
      merchantLower.includes('mcdonald') ||
      merchantLower.includes('dominos') ||
      merchantLower.includes('chai') ||
      merchantLower.includes('dining')
    ) {
      category = 'Food & Canteen';
      icon = 'restaurant';
    } else if (
      merchantLower.includes('uber') ||
      merchantLower.includes('ola') ||
      merchantLower.includes('metro') ||
      merchantLower.includes('bus') ||
      merchantLower.includes('rapido') ||
      merchantLower.includes('fuel') ||
      merchantLower.includes('petrol') ||
      merchantLower.includes('transit')
    ) {
      category = 'Transit & Metro';
      icon = 'directions_bus';
    } else if (
      merchantLower.includes('books') ||
      merchantLower.includes('stationery') ||
      merchantLower.includes('print') ||
      merchantLower.includes('xerox') ||
      merchantLower.includes('college') ||
      merchantLower.includes('tuition') ||
      merchantLower.includes('course')
    ) {
      category = 'College & Prints';
      icon = 'menu_book';
    } else if (
      merchantLower.includes('recharge') ||
      merchantLower.includes('jio') ||
      merchantLower.includes('airtel') ||
      merchantLower.includes('electricity') ||
      merchantLower.includes('bescom') ||
      merchantLower.includes('wifi') ||
      merchantLower.includes('broadband') ||
      merchantLower.includes('bill')
    ) {
      category = 'Bills & Utility';
      icon = 'bolt';
    } else if (
      merchantLower.includes('amazon') ||
      merchantLower.includes('flipkart') ||
      merchantLower.includes('myntra') ||
      merchantLower.includes('mart') ||
      merchantLower.includes('supermarket') ||
      merchantLower.includes('blinkit') ||
      merchantLower.includes('zepto') ||
      merchantLower.includes('instamart')
    ) {
      category = 'Shopping';
      icon = 'shopping_bag';
    }

    // 7. Calculate Round-up Micro-Savings (e.g. ₹187 -> ₹200 -> saves ₹13)
    const nextTen = Math.ceil(amount / 10) * 10;
    const roundUpAmount = nextTen > amount ? nextTen - amount : 10;

    const transactionId = `SM-${Date.now().toString().slice(-6)}`;

    return {
      id: transactionId,
      title: merchant,
      amount: amount,
      category: category,
      date: 'Just now (Real-time)',
      group: 'TODAY',
      method: method,
      bank: bank,
      icon: icon,
      isDebit: isDebit,
      roundUpAmount: roundUpAmount,
      processedAt: new Date().toISOString(),
      rawText: text,
    };
  }
}

module.exports = TransactionProcessor;
