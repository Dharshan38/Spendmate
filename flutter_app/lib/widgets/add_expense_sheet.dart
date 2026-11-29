import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/backend_service.dart';
import '../services/spendmate_store.dart';
import '../services/transaction_parser.dart';
import '../theme/app_theme.dart';
import 'upi_pay_sheet.dart';

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({Key? key}) : super(key: key);

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AddExpenseSheet(),
    );
  }

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _smsPasteController = TextEditingController();

  String _selectedCategory = 'Food & Canteen';
  String _selectedMethod = 'UPI';
  String _selectedBank = 'State Bank of India';
  bool _showSmsImport = false;

  final List<String> _categories = [
    'Food & Canteen',
    'Transit & Metro',
    'College & Prints',
    'Shopping',
    'Bills & Utility',
    'General',
  ];

  final List<String> _methods = ['UPI', 'Card', 'Cash', 'Net Banking'];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _smsPasteController.dispose();
    super.dispose();
  }

  Future<void> _parseSmsText() async {
    final text = _smsPasteController.text.trim();
    if (text.isEmpty) return;

    // 1. Try Backend Processing Pipeline first
    Expense? backendExpense;
    try {
      backendExpense = await BackendService.instance.processRawTransaction(text);
    } catch (_) {}

    if (backendExpense != null) {
      setState(() {
        _titleController.text = backendExpense!.title;
        _amountController.text = backendExpense.amount.toStringAsFixed(0);
        _selectedCategory = backendExpense.category;
        _selectedMethod = backendExpense.method;
        _selectedBank = backendExpense.bank;
        _showSmsImport = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Detected: ₹${backendExpense.amount.toStringAsFixed(0)} to ${backendExpense.title} (${backendExpense.category})'),
            backgroundColor: AppColors.primaryTeal,
          ),
        );
      }
      return;
    }

    // 2. Fallback to Local AI / NLP Parser
    final parsed = TransactionParser.parseSms(text);
    if (parsed != null) {
      setState(() {
        _titleController.text = parsed.title;
        _amountController.text = parsed.amount.toStringAsFixed(0);
        _selectedCategory = parsed.category;
        _selectedMethod = parsed.method;
        _selectedBank = parsed.bank;
        _showSmsImport = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Detected: ₹${parsed.amount.toStringAsFixed(0)} to ${parsed.title} (${parsed.category})'),
            backgroundColor: AppColors.primaryTeal,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not auto-detect transaction. Please enter details manually.'),
            backgroundColor: AppColors.errorRose,
          ),
        );
      }
    }
  }

  void _saveExpense() {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;

    if (title.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid title and amount!'),
          backgroundColor: AppColors.errorRose,
        ),
      );
      return;
    }

    String icon = 'receipt';
    if (_selectedCategory.contains('Food')) {
      icon = 'restaurant';
    } else if (_selectedCategory.contains('Transit')) {
      icon = 'directions_bus';
    } else if (_selectedCategory.contains('College')) {
      icon = 'menu_book';
    } else if (_selectedCategory.contains('Shopping')) {
      icon = 'shopping_bag';
    } else if (_selectedCategory.contains('Bills')) {
      icon = 'bolt';
    }

    final newExpense = Expense(
      id: 'SM-${DateTime.now().millisecondsSinceEpoch % 100000}',
      title: title,
      amount: amount,
      category: _selectedCategory,
      date: 'Today, ${TimeOfDay.now().format(context)}',
      group: 'TODAY',
      method: _selectedMethod,
      bank: _selectedBank,
      icon: icon,
    );

    SpendMateStore.instance.addExpense(newExpense);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ Added expense: ₹${amount.toStringAsFixed(0)} for $title'),
        backgroundColor: AppColors.primaryTeal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.borderDark, width: 1.5)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Add New Expense',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            UpiPaySheet.show(
                              context,
                              initialAmount: double.tryParse(_amountController.text.trim()),
                              initialPayee: _titleController.text.trim(),
                              initialCategory: _selectedCategory,
                            );
                          },
                          icon: const Icon(Icons.bolt, size: 15, color: Colors.amber),
                          label: Text(
                            'Pay UPI',
                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.amber),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.amber.withValues(alpha: 0.15),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        TextButton.icon(
                          onPressed: () => setState(() => _showSmsImport = !_showSmsImport),
                          icon: const Icon(Icons.auto_awesome, size: 15, color: AppColors.primaryLight),
                          label: Text(
                            _showSmsImport ? 'Manual' : 'Auto-Detect',
                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryLight),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.12),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Auto-Detect SMS Import Card
            if (_showSmsImport) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryTeal.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.sms_outlined, size: 18, color: AppColors.primaryLight),
                        const SizedBox(width: 8),
                        Text(
                          'Paste Bank / UPI SMS Notification',
                          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _smsPasteController,
                      maxLines: 2,
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'e.g. Sent Rs 350 via UPI to Swiggy on 21-Oct-24...',
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: TextButton(
                            onPressed: () {
                              _smsPasteController.text = 'Sent Rs 280.00 via UPI to Swiggy UPI: swiggy@icici on 21-Oct-24';
                              _parseSmsText();
                            },
                            child: Text(
                              'Paste Example SMS',
                              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _parseSmsText,
                          icon: const Icon(Icons.bolt, size: 16),
                          label: Text('Parse & Fill', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Amount Field
            Text(
              'Amount (₹)',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryLight,
              ),
              decoration: const InputDecoration(
                prefixText: '₹ ',
                prefixStyle: TextStyle(fontSize: 20, color: AppColors.primaryLight, fontWeight: FontWeight.w700),
                hintText: '0.00',
              ),
            ),
            const SizedBox(height: 14),

            // Expense Title / Merchant
            Text(
              'Merchant or Description',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'e.g. Swiggy Lunch, Metro Card, Book Store',
                prefixIcon: Icon(Icons.storefront_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 14),

            // Category Dropdown
            Text(
              'Category',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.darkInput,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderDark),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  dropdownColor: AppColors.darkCard,
                  icon: Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
                  items: _categories.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text(c, style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedCategory = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Payment Method & Bank
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Method', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.darkInput,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderDark),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedMethod,
                            isExpanded: true,
                            dropdownColor: AppColors.darkCard,
                            items: _methods.map((m) {
                              return DropdownMenuItem(
                                value: m,
                                child: Text(m, style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 12)),
                              );
                            }).toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedMethod = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Account / Bank', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.darkInput,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderDark),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedBank,
                            isExpanded: true,
                            dropdownColor: AppColors.darkCard,
                            items: const [
                              DropdownMenuItem(value: 'State Bank of India', child: Text('SBI Account', style: TextStyle(fontSize: 12))),
                              DropdownMenuItem(value: 'HDFC Bank', child: Text('HDFC Bank', style: TextStyle(fontSize: 12))),
                              DropdownMenuItem(value: 'ICICI Bank', child: Text('ICICI Bank', style: TextStyle(fontSize: 12))),
                              DropdownMenuItem(value: 'Cash in Hand', child: Text('Cash in Hand', style: TextStyle(fontSize: 12))),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedBank = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Save Expense Button
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _saveExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  'Save Transaction',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
            ),
            if (_selectedMethod == 'UPI') ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    UpiPaySheet.show(
                      context,
                      initialAmount: double.tryParse(_amountController.text.trim()),
                      initialPayee: _titleController.text.trim(),
                      initialCategory: _selectedCategory,
                    );
                  },
                  icon: const Icon(Icons.bolt, size: 18, color: AppColors.primaryLight),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Pay via GPay / PhonePe / Paytm',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.primaryLight),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
